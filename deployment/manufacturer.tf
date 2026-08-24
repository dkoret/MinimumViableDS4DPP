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

# manufacturer connector
module "manufacturer-connector" {
  source            = "./modules/connector"
  humanReadableName = "manufacturer"
  participantId     = var.manufacturer-did
  database = {
    user     = "manufacturer"
    password = "manufacturer"
    url      = "jdbc:postgresql://${module.manufacturer-postgres.database-url}/manufacturer"
  }
  vault-url     = "http://manufacturer-vault:8200"
  namespace     = kubernetes_namespace.ns.metadata.0.name
  sts-token-url = "${module.manufacturer-identityhub.sts-token-url}/token"
  useSVE        = var.useSVE
}

# manufacturer identity hub
module "manufacturer-identityhub" {
  depends_on        = [module.manufacturer-vault]
  source            = "./modules/identity-hub"
  credentials-dir   = dirname("./assets/credentials/k8s/manufacturer/")
  humanReadableName = "manufacturer-identityhub"
  participantId     = var.manufacturer-did
  vault-url         = "http://manufacturer-vault:8200"
  service-name      = "manufacturer"
  database = {
    user     = "manufacturer"
    password = "manufacturer"
    url      = "jdbc:postgresql://${module.manufacturer-postgres.database-url}/manufacturer"
  }
  namespace = kubernetes_namespace.ns.metadata.0.name
  useSVE    = var.useSVE
}

# manufacturer vault
module "manufacturer-vault" {
  source            = "./modules/vault"
  humanReadableName = "manufacturer-vault"
  namespace         = kubernetes_namespace.ns.metadata.0.name
}

# Postgres database for the manufacturer
module "manufacturer-postgres" {
  depends_on       = [kubernetes_config_map.postgres-initdb-config-manufacturer]
  source           = "./modules/postgres"
  instance-name    = "manufacturer"
  init-sql-configs = ["manufacturer-initdb-config"]
  namespace        = kubernetes_namespace.ns.metadata.0.name
}

resource "kubernetes_config_map" "postgres-initdb-config-manufacturer" {
  metadata {
    name      = "manufacturer-initdb-config"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }
  data = {
    "manufacturer-initdb-config.sql" = <<-EOT
        CREATE USER manufacturer WITH ENCRYPTED PASSWORD 'manufacturer' SUPERUSER;
        CREATE DATABASE manufacturer;
        \c manufacturer manufacturer


      EOT
  }
}