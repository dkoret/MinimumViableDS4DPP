package org.eclipse.edc.issuerservice.seed.attestation.legitimateinterest;

import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationContext;
import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationSource;
import org.eclipse.edc.spi.result.Result;

import java.time.Instant;
import java.util.Map;

public class LegitimateInterestAttestationSource implements AttestationSource {
    @Override
    public Result<Map<String, Object>> execute(AttestationContext context) {
        return Result.success(Map.of(
                "interestBasis", "product_lifecycle",
                "grantedSince", Instant.now().toString(),
                "id", context.participantContextId()));
    }
}