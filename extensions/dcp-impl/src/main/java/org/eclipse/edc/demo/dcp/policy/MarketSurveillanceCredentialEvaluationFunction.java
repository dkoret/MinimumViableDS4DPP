/*
 *  Copyright (c) 2023 Bayerische Motoren Werke Aktiengesellschaft (BMW AG)
 *
 *  This program and the accompanying materials are made available under the
 *  terms of the Apache License, Version 2.0 which is available at
 *  https://www.apache.org/licenses/LICENSE-2.0
 *
 *  SPDX-License-Identifier: Apache-2.0
 *
 *  Contributors:
 *       Bayerische Motoren Werke Aktiengesellschaft (BMW AG) - initial API and implementation
 *
 */

package org.eclipse.edc.demo.dcp.policy;

import org.eclipse.edc.participant.spi.ParticipantAgentPolicyContext;
import org.eclipse.edc.policy.engine.spi.AtomicConstraintRuleFunction;
import org.eclipse.edc.policy.model.Operator;
import org.eclipse.edc.policy.model.Permission;

import java.time.Instant;

public class MarketSurveillanceCredentialEvaluationFunction<C extends ParticipantAgentPolicyContext> extends AbstractCredentialEvaluationFunction implements AtomicConstraintRuleFunction<Permission, C> {
    public static final String MARKET_SURVEILLANCE_CONSTRAINT_KEY = "MarketSurveillanceCredential";

    private static final String GRANTED_SINCE_CLAIM = "grantedSince";
    private static final String ACTIVE = "active";

    private MarketSurveillanceCredentialEvaluationFunction() {
    }

    public static <C extends ParticipantAgentPolicyContext> MarketSurveillanceCredentialEvaluationFunction<C> create() {
        return new MarketSurveillanceCredentialEvaluationFunction<>() {
        };
    }

    @Override
    public boolean evaluate(Operator operator, Object rightOperand, Permission permission, C policyContext) {
        if (!operator.equals(Operator.EQ)) {
            policyContext.reportProblem("Invalid operator '%s', only accepts '%s'".formatted(operator, Operator.EQ));
            return false;
        }
        if (!ACTIVE.equals(rightOperand)) {
            policyContext.reportProblem("Right-operand must be equal to '%s', but was '%s'".formatted(ACTIVE, rightOperand));
            return false;
        }

        var pa = policyContext.participantAgent();
        if (pa == null) {
            policyContext.reportProblem("No ParticipantAgent found on context.");
            return false;
        }
        var credentialResult = getCredentialList(pa);
        if (credentialResult.failed()) {
            policyContext.reportProblem(credentialResult.getFailureDetail());
            return false;
        }

        return credentialResult.getContent()
                .stream()
                .filter(vc -> vc.getType().stream().anyMatch(t -> t.endsWith(MARKET_SURVEILLANCE_CONSTRAINT_KEY)))
                .flatMap(vc -> vc.getCredentialSubject().stream())
                .anyMatch(credential -> {
                    var grantedSince = credential.getClaim(MVD_NAMESPACE, GRANTED_SINCE_CLAIM);
                    if (grantedSince == null) {
                        return false;
                    }
                    return Instant.parse(grantedSince.toString()).isBefore(Instant.now());
                });
    }
}