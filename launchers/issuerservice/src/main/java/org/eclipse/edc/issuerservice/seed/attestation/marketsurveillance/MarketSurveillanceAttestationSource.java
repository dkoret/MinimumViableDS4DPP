package org.eclipse.edc.issuerservice.seed.attestation.marketsurveillance;

import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationContext;
import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationSource;
import org.eclipse.edc.spi.result.Result;

import java.time.Instant;
import java.util.Map;

public class MarketSurveillanceAttestationSource implements AttestationSource {
    @Override
    public Result<Map<String, Object>> execute(AttestationContext context) {
        return Result.success(Map.of(
                "authorityRole", "notified_body",
                "grantedSince", Instant.now().toString(),
                "id", context.participantContextId()));
    }
}