#
#  Copyright (c) 2024 Metaform Systems, Inc.
#
#  This program and the accompanying materials are made available under the
#  terms of the Apache License, Version 2.0 which is available at
#  https://www.apache.org/licenses/LICENSE-2.0
#
#  SPDX-License-Identifier: Apache-2.0
#

resource "kubernetes_config_map" "dpp-store-nginx" {
  metadata {
    name      = "dpp-store-nginx"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }

  data = {
    "nginx.conf" = file("${path.module}/dpp-store/nginx.conf")
  }
}

resource "kubernetes_deployment" "dpp-store" {
  metadata {
    name      = "dpp-store"
    namespace = kubernetes_namespace.ns.metadata.0.name
    labels = {
      App = "dpp-store"
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        App = "dpp-store"
      }
    }
    template {
      metadata {
        labels = {
          App = "dpp-store"
        }
      }
      spec {
        container {
          name              = "nginx"
          image             = "nginx:1.27-alpine"
          image_pull_policy = "IfNotPresent"
          command = [
            "/bin/sh",
            "-c",
            "mkdir -p /data; test -f /data/battery-passport-full.json || cp /seed/battery-passport-full.json /data/; chmod -R a+rwX /data; nginx -g 'daemon off;'"
          ]
          port {
            container_port = 80
          }
          volume_mount {
            name       = "nginx-conf"
            mount_path = "/etc/nginx/nginx.conf"
            sub_path   = "nginx.conf"
            read_only  = true
          }
          volume_mount {
            name       = "seed"
            mount_path = "/seed"
            read_only  = true
          }
          volume_mount {
            name       = "data"
            mount_path = "/data"
          }
        }
        volume {
          name = "nginx-conf"
          config_map {
            name = kubernetes_config_map.dpp-store-nginx.metadata[0].name
          }
        }
        volume {
          name = "seed"
          config_map {
            name = kubernetes_config_map.dpp-static-files.metadata[0].name
          }
        }
        volume {
          name = "data"
          empty_dir {}
        }
      }
    }
  }
}

resource "kubernetes_service" "dpp-store" {
  metadata {
    name      = "dpp-store"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }
  spec {
    selector = {
      App = kubernetes_deployment.dpp-store.spec.0.template.0.metadata.0.labels.App
    }
    port {
      port        = 80
      target_port = 80
    }
  }
}