package org.eclipse.edc.issuerservice.seed.attestation.marketsurveillance;

import org.eclipse.edc.issuerservice.spi.issuance.model.AttestationDefinition;
import org.eclipse.edc.validator.spi.ValidationResult;
import org.eclipse.edc.validator.spi.Validator;

public class MarketSurveillanceAttestationSourceValidator implements Validator<AttestationDefinition> {
    @Override
    public ValidationResult validate(AttestationDefinition input) {
        return ValidationResult.success();
    }
}