package org.eclipse.edc.issuerservice.seed.attestation.legitimateinterest;

import org.eclipse.edc.issuerservice.spi.issuance.model.AttestationDefinition;
import org.eclipse.edc.validator.spi.ValidationResult;
import org.eclipse.edc.validator.spi.Validator;

public class LegitimateInterestAttestationSourceValidator implements Validator<AttestationDefinition> {
    @Override
    public ValidationResult validate(AttestationDefinition input) {
        return ValidationResult.success();
    }
}