package org.eclipse.edc.issuerservice.seed.attestation.marketsurveillance;

import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationSource;
import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationSourceFactory;
import org.eclipse.edc.issuerservice.spi.issuance.model.AttestationDefinition;

public class MarketSurveillanceAttestationSourceFactory implements AttestationSourceFactory {
    @Override
    public AttestationSource createSource(AttestationDefinition definition) {
        return new MarketSurveillanceAttestationSource();
    }
}