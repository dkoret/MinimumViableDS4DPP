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

package org.eclipse.edc.demo.dcp.core;

import org.eclipse.edc.iam.identitytrust.spi.scope.ScopeExtractor;
import org.eclipse.edc.policy.context.request.spi.RequestPolicyContext;
import org.eclipse.edc.policy.model.Operator;

import java.util.Set;

class DppCredentialScopeExtractor implements ScopeExtractor {
    private static final String CREDENTIAL_TYPE_NAMESPACE = "org.eclipse.edc.vc.type";
    private static final String MARKET_SURVEILLANCE = "MarketSurveillanceCredential";
    private static final String LEGITIMATE_INTEREST = "LegitimateInterestCredential";

    @Override
    public Set<String> extractScopes(Object leftValue, Operator operator, Object rightValue, RequestPolicyContext context) {
        if (!(leftValue instanceof String leftOperand)) {
            return Set.of();
        }
        if (leftOperand.equals(MARKET_SURVEILLANCE) || leftOperand.endsWith(MARKET_SURVEILLANCE)) {
            return Set.of("%s:%s:read".formatted(CREDENTIAL_TYPE_NAMESPACE, MARKET_SURVEILLANCE));
        }
        if (leftOperand.equals(LEGITIMATE_INTEREST) || leftOperand.endsWith(LEGITIMATE_INTEREST)) {
            return Set.of("%s:%s:read".formatted(CREDENTIAL_TYPE_NAMESPACE, LEGITIMATE_INTEREST));
        }
        return Set.of();
    }
}