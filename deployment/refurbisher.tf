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

# refurbisher connector
module "refurbisher-connector" {
  source            = "./modules/connector"
  humanReadableName = "refurbisher"
  participantId     = var.refurbisher-did
  database = {
    user     = "refurbisher"
    password = "refurbisher"
    url      = "jdbc:postgresql://${module.refurbisher-postgres.database-url}/refurbisher"
  }
  vault-url     = "http://refurbisher-vault:8200"
  namespace     = kubernetes_namespace.ns.metadata.0.name
  sts-token-url = "${module.refurbisher-identityhub.sts-token-url}/token"
  useSVE        = var.useSVE
}

# refurbisher identity hub
module "refurbisher-identityhub" {
  depends_on        = [module.refurbisher-vault]
  source            = "./modules/identity-hub"
  credentials-dir   = dirname("./assets/credentials/k8s/refurbisher/")
  humanReadableName = "refurbisher-identityhub"
  participantId     = var.refurbisher-did
  vault-url         = "http://refurbisher-vault:8200"
  service-name      = "refurbisher"
  database = {
    user     = "refurbisher"
    password = "refurbisher"
    url      = "jdbc:postgresql://${module.refurbisher-postgres.database-url}/refurbisher"
  }
  namespace = kubernetes_namespace.ns.metadata.0.name
  useSVE    = var.useSVE
}

# refurbisher vault
module "refurbisher-vault" {
  source            = "./modules/vault"
  humanReadableName = "refurbisher-vault"
  namespace         = kubernetes_namespace.ns.metadata.0.name
}

# Postgres database for the refurbisher
module "refurbisher-postgres" {
  depends_on       = [kubernetes_config_map.postgres-initdb-config-refurbisher]
  source           = "./modules/postgres"
  instance-name    = "refurbisher"
  init-sql-configs = ["refurbisher-initdb-config"]
  namespace        = kubernetes_namespace.ns.metadata.0.name
}

resource "kubernetes_config_map" "postgres-initdb-config-refurbisher" {
  metadata {
    name      = "refurbisher-initdb-config"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }
  data = {
    "refurbisher-initdb-config.sql" = <<-EOT
        CREATE USER refurbisher WITH ENCRYPTED PASSWORD 'refurbisher' SUPERUSER;
        CREATE DATABASE refurbisher;
        \c refurbisher refurbisher


      EOT
  }
}