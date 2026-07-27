package org.eclipse.edc.issuerservice.seed.attestation.marketsurveillance;

import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationDefinitionValidatorRegistry;
import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationSourceFactoryRegistry;
import org.eclipse.edc.runtime.metamodel.annotation.Extension;
import org.eclipse.edc.runtime.metamodel.annotation.Inject;
import org.eclipse.edc.spi.system.ServiceExtension;
import org.eclipse.edc.spi.system.ServiceExtensionContext;

import static org.eclipse.edc.issuerservice.seed.attestation.marketsurveillance.MarketSurveillanceAttestationExtension.NAME;

@Extension(NAME)
public class MarketSurveillanceAttestationExtension implements ServiceExtension {
    public static final String NAME = "Market Surveillance Attestations Extension";

    @Inject
    private AttestationSourceFactoryRegistry registry;

    @Inject
    private AttestationDefinitionValidatorRegistry validatorRegistry;

    @Override
    public String name() {
        return NAME;
    }

    @Override
    public void initialize(ServiceExtensionContext context) {
        registry.registerFactory("marketsurveillance", new MarketSurveillanceAttestationSourceFactory());
        validatorRegistry.registerValidator("marketsurveillance", new MarketSurveillanceAttestationSourceValidator());
    }
}