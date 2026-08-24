#
# EDC Data Dashboard (dev UI for Management API v3)
# UI: http://127.0.0.1/dashboard/
#

resource "kubernetes_config_map" "data-dashboard-config" {
  metadata {
    name      = "data-dashboard-config"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }

  data = {
    "edc-connector-config.json" = file("${path.module}/assets/dashboard/edc-connector-config.json")
    "app-config.json"           = file("${path.module}/assets/dashboard/app-config.json")
    "APP_BASE_HREF.txt"         = "/dashboard"
  }
}

resource "kubernetes_deployment" "data-dashboard" {
  metadata {
    name      = "data-dashboard"
    namespace = kubernetes_namespace.ns.metadata.0.name
    labels = {
      App = "data-dashboard"
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        App = "data-dashboard"
      }
    }
    template {
      metadata {
        labels = {
          App = "data-dashboard"
        }
      }
      spec {
        container {
          name              = "data-dashboard"
          image             = "ghcr.io/eclipse-edc/data-dashboard:latest"
          image_pull_policy = "IfNotPresent"

          port {
            container_port = 8080
            name           = "http"
          }

          volume_mount {
            name       = "config"
            mount_path = "/app/config"
            read_only  = true
          }
        }

        volume {
          name = "config"
          config_map {
            name = kubernetes_config_map.data-dashboard-config.metadata.0.name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "data-dashboard" {
  metadata {
    name      = "data-dashboard"
    namespace = kubernetes_namespace.ns.metadata.0.name
  }
  spec {
    selector = {
      App = "data-dashboard"
    }
    port {
      name        = "http"
      port        = 8080
      target_port = 8080
    }
  }
}

resource "kubernetes_ingress_v1" "data-dashboard" {
  metadata {
    name      = "data-dashboard-ingress"
    namespace = kubernetes_namespace.ns.metadata.0.name
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
      "nginx.ingress.kubernetes.io/use-regex"      = "true"
    }
  }
  spec {
    ingress_class_name = "nginx"
    rule {
      http {
        path {
          path = "/dashboard(/|$)(.*)"
          backend {
            service {
              name = kubernetes_service.data-dashboard.metadata.0.name
              port {
                number = 8080
              }
            }
          }
        }
      }
    }
  }
}