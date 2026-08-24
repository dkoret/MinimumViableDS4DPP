#!/bin/bash

#
#  Copyright (c) 2024 Metaform Systems, Inc.
#
#  This program and the accompanying materials are made available under the
#  terms of the Apache License, Version 2.0 which is available at
#  https://www.apache.org/licenses/LICENSE-2.0
#
#  SPDX-License-Identifier: Apache-2.0
#
#  Contributors:
#       Metaform Systems, Inc. - initial API and implementation
#
#

## This script must be executed when running the dataspace from IntelliJ. Neglecting to do that will render the connectors
## inoperable!

## Seed application DATA to both connectors
echo
echo
echo "Seed DPP assets to provider-qna only (Provider hostet, andere sind Kaeufer)"
newman run \
  --folder "Seed" \
  --env-var "HOST=http://127.0.0.1/provider-qna/cp" \
  ./deployment/postman/MVD.postman_collection.json

## Seed management DATA to identityhubsl
API_KEY="c3VwZXItdXNlcg==.c3VwZXItc2VjcmV0LWtleQo="

# add consumer participant
echo
echo
echo "Create consumer participant context in IdentityHub"
CONSUMER_CONTROLPLANE_SERVICE_URL="http://consumer-controlplane:8082"
CONSUMER_IDENTITYHUB_URL="http://consumer-identityhub:7082"
DATA_CONSUMER=$(jq -n --arg url "$CONSUMER_CONTROLPLANE_SERVICE_URL" --arg ihurl "$CONSUMER_IDENTITYHUB_URL" '{
           "roles":[],
           "serviceEndpoints":[
             {
                "type": "CredentialService",
                "serviceEndpoint": "\($ihurl)/api/credentials/v1/participants/ZGlkOndlYjpjb25zdW1lci1pZGVudGl0eWh1YiUzQTcwODM6Y29uc3VtZXI=",
                "id": "consumer-credentialservice-1"
             },
             {
                "type": "ProtocolEndpoint",
                "serviceEndpoint": "\($url)/api/dsp",
                "id": "consumer-dsp"
             }
           ],
           "active": true,
           "participantId": "did:web:consumer-identityhub%3A7083:consumer",
           "did": "did:web:consumer-identityhub%3A7083:consumer",
           "key":{
               "keyId": "did:web:consumer-identityhub%3A7083:consumer#key-1",
               "privateKeyAlias": "did:web:consumer-identityhub%3A7083:consumer#key-1",
               "keyGeneratorParams":{
                  "algorithm": "EC"
               }
           }
       }')

curl --location "http://127.0.0.1/consumer/cs/api/identity/v1alpha/participants/" \
--header 'Content-Type: application/json' \
--header "x-api-key: $API_KEY" \
--data "$DATA_CONSUMER"


# add provider participant
echo
echo
echo "Create provider participant context in IdentityHub"

PROVIDER_CONTROLPLANE_SERVICE_URL="http://provider-qna-controlplane:8082"
PROVIDER_IDENTITYHUB_URL="http://provider-identityhub:7082"

DATA_PROVIDER=$(jq -n --arg url "$PROVIDER_CONTROLPLANE_SERVICE_URL" --arg ihurl "$PROVIDER_IDENTITYHUB_URL" '{
           "roles":[],
           "serviceEndpoints":[
             {
                "type": "CredentialService",
                "serviceEndpoint": "\($ihurl)/api/credentials/v1/participants/ZGlkOndlYjpwcm92aWRlci1pZGVudGl0eWh1YiUzQTcwODM6cHJvdmlkZXI=",
                "id": "provider-credentialservice-1"
             },
             {
                "type": "ProtocolEndpoint",
                "serviceEndpoint": "\($url)/api/dsp",
                "id": "provider-dsp"
             }
           ],
           "active": true,
           "participantId": "did:web:provider-identityhub%3A7083:provider",
           "did": "did:web:provider-identityhub%3A7083:provider",
           "key":{
               "keyId": "did:web:provider-identityhub%3A7083:provider#key-1",
               "privateKeyAlias": "did:web:provider-identityhub%3A7083:provider#key-1",
               "keyGeneratorParams":{
                  "algorithm": "EC"
               }
           }
       }')

curl --location "http://127.0.0.1/provider/cs/api/identity/v1alpha/participants/" \
--header 'Content-Type: application/json' \
--header "x-api-key: $API_KEY" \
--data "$DATA_PROVIDER"

# add manufacturer participant
echo
echo
echo "Create manufacturer participant context in IdentityHub"
MANUFACTURER_CONTROLPLANE_SERVICE_URL="http://manufacturer-controlplane:8082"
MANUFACTURER_IDENTITYHUB_URL="http://manufacturer-identityhub:7082"
DATA_MANUFACTURER=$(jq -n --arg url "$MANUFACTURER_CONTROLPLANE_SERVICE_URL" --arg ihurl "$MANUFACTURER_IDENTITYHUB_URL" '{
           "roles":[],
           "serviceEndpoints":[
             {
                "type": "CredentialService",
                "serviceEndpoint": "\($ihurl)/api/credentials/v1/participants/ZGlkOndlYjptYW51ZmFjdHVyZXItaWRlbnRpdHlodWIlM0E3MDgzOm1hbnVmYWN0dXJlcg==",
                "id": "manufacturer-credentialservice-1"
             },
             {
                "type": "ProtocolEndpoint",
                "serviceEndpoint": "\($url)/api/dsp",
                "id": "manufacturer-dsp"
             }
           ],
           "active": true,
           "participantId": "did:web:manufacturer-identityhub%3A7083:manufacturer",
           "did": "did:web:manufacturer-identityhub%3A7083:manufacturer",
           "key":{
               "keyId": "did:web:manufacturer-identityhub%3A7083:manufacturer#key-1",
               "privateKeyAlias": "did:web:manufacturer-identityhub%3A7083:manufacturer#key-1",
               "keyGeneratorParams":{
                  "algorithm": "EC"
               }
           }
       }')

curl --location "http://127.0.0.1/manufacturer/cs/api/identity/v1alpha/participants/" \
--header 'Content-Type: application/json' \
--header "x-api-key: $API_KEY" \
--data "$DATA_MANUFACTURER"

# add refurbisher participant
echo
echo
echo "Create refurbisher participant context in IdentityHub"
REFURBISHER_CONTROLPLANE_SERVICE_URL="http://refurbisher-controlplane:8082"
REFURBISHER_IDENTITYHUB_URL="http://refurbisher-identityhub:7082"
DATA_REFURBISHER=$(jq -n --arg url "$REFURBISHER_CONTROLPLANE_SERVICE_URL" --arg ihurl "$REFURBISHER_IDENTITYHUB_URL" '{
           "roles":[],
           "serviceEndpoints":[
             {
                "type": "CredentialService",
                "serviceEndpoint": "\($ihurl)/api/credentials/v1/participants/ZGlkOndlYjpyZWZ1cmJpc2hlci1pZGVudGl0eWh1YiUzQTcwODM6cmVmdXJiaXNoZXI=",
                "id": "refurbisher-credentialservice-1"
             },
             {
                "type": "ProtocolEndpoint",
                "serviceEndpoint": "\($url)/api/dsp",
                "id": "refurbisher-dsp"
             }
           ],
           "active": true,
           "participantId": "did:web:refurbisher-identityhub%3A7083:refurbisher",
           "did": "did:web:refurbisher-identityhub%3A7083:refurbisher",
           "key":{
               "keyId": "did:web:refurbisher-identityhub%3A7083:refurbisher#key-1",
               "privateKeyAlias": "did:web:refurbisher-identityhub%3A7083:refurbisher#key-1",
               "keyGeneratorParams":{
                  "algorithm": "EC"
               }
           }
       }')

curl --location "http://127.0.0.1/refurbisher/cs/api/identity/v1alpha/participants/" \
--header 'Content-Type: application/json' \
--header "x-api-key: $API_KEY" \
--data "$DATA_REFURBISHER"

###############################################
# SEED ISSUER SERVICE
###############################################

echo
echo
echo "Create dataspace issuer"
DATA_ISSUER=$(jq -n --arg pem "$PEM_ISSUER" '{
            "roles":["admin"],
            "serviceEndpoints":[
              {
                 "type": "IssuerService",
                 "serviceEndpoint": "http://dataspace-issuer-service:10012/api/issuance/v1alpha/participants/ZGlkOndlYjpkYXRhc3BhY2UtaXNzdWVyLXNlcnZpY2UlM0ExMDAxNjppc3N1ZXI=",
                 "id": "issuer-service-1"
              }
            ],
            "active": true,
            "participantId": "did:web:dataspace-issuer-service%3A10016:issuer",
            "did": "did:web:dataspace-issuer-service%3A10016:issuer",
            "key":{
                "keyId": "did:web:dataspace-issuer-service%3A10016:issuer#key-1",
                "privateKeyAlias": "key-1",
                "keyGeneratorParams":{
                  "algorithm": "EdDSA"
                }
            }
      }')

curl -s --location 'http://127.0.0.1/issuer/cs/api/identity/v1alpha/participants/' \
--header 'Content-Type: application/json' \
--data "$DATA_ISSUER"

## Seed participant data to the issuer service
newman run \
  --folder "Seed Issuer SQL" \
  --env-var "ISSUER_ADMIN_URL=http://127.0.0.1/issuer/ad" \
  --env-var "CONSUMER_ID=did:web:consumer-identityhub%3A7083:consumer" \
  --env-var "CONSUMER_NAME=MVD Consumer Participant" \
  --env-var "PROVIDER_ID=did:web:provider-identityhub%3A7083:provider" \
  --env-var "PROVIDER_NAME=MVD Provider Participant" \
  --env-var "MANUFACTURER_ID=did:web:manufacturer-identityhub%3A7083:manufacturer" \
  --env-var "MANUFACTURER_NAME=MVD Manufacturer Participant" \
  --env-var "REFURBISHER_ID=did:web:refurbisher-identityhub%3A7083:refurbisher" \
  --env-var "REFURBISHER_NAME=MVD Refurbisher Participant" \
  ./deployment/postman/MVD.postman_collection.json