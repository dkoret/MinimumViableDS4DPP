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

# Serves fictional Battery DPP JSON files for HttpData assets.

resource "kubernetes_config_map" "dpp-static-files" {
  metadata {
    name      = "dpp-static-files"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }

  data = {
    "battery-passport-public.json"          = file("${path.module}/assets/dpp/battery-passport-public.json")
    "battery-passport-full.json"            = file("${path.module}/assets/dpp/battery-passport-full.json")
    "battery-passport-full-refurbished.json" = file("${path.module}/assets/dpp/battery-passport-full-refurbished.json")
  }
}

resource "kubernetes_deployment" "dpp-static" {
  metadata {
    name      = "dpp-static"
    namespace = kubernetes_namespace.ns.metadata.0.name
    labels = {
      App = "dpp-static"
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        App = "dpp-static"
      }
    }
    template {
      metadata {
        labels = {
          App = "dpp-static"
        }
      }
      spec {
        container {
          name  = "nginx"
          image = "nginx:1.27-alpine"
          port {
            container_port = 80
          }
          volume_mount {
            name       = "dpp-files"
            mount_path = "/usr/share/nginx/html"
            read_only  = true
          }
        }
        volume {
          name = "dpp-files"
          config_map {
            name = kubernetes_config_map.dpp-static-files.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "dpp-static" {
  metadata {
    name      = "dpp-static"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }
  spec {
    selector = {
      App = kubernetes_deployment.dpp-static.spec.0.template.0.metadata.0.labels.App
    }
    port {
      port        = 80
      target_port = 80
    }
  }
}
