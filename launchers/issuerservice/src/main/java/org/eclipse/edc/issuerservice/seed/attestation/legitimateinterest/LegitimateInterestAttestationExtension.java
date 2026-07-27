package org.eclipse.edc.issuerservice.seed.attestation.legitimateinterest;

import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationDefinitionValidatorRegistry;
import org.eclipse.edc.issuerservice.spi.issuance.attestation.AttestationSourceFactoryRegistry;
import org.eclipse.edc.runtime.metamodel.annotation.Extension;
import org.eclipse.edc.runtime.metamodel.annotation.Inject;
import org.eclipse.edc.spi.system.ServiceExtension;
import org.eclipse.edc.spi.system.ServiceExtensionContext;

import static org.eclipse.edc.issuerservice.seed.attestation.legitimateinterest.LegitimateInterestAttestationExtension.NAME;

@Extension(NAME)
public class LegitimateInterestAttestationExtension implements ServiceExtension {
    public static final String NAME = "Legitimate Interest Attestations Extension";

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
        registry.registerFactory("legitimateinterest", new LegitimateInterestAttestationSourceFactory());
        validatorRegistry.registerValidator("legitimateinterest", new LegitimateInterestAttestationSourceValidator());
    }
}