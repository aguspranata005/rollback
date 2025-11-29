resource "kubernetes_deployment" "wordpress" {
  metadata {
    name      = "wordpress"
    namespace = kubernetes_namespace.wordpress_ns.metadata[0].name
  }

  spec {
    replicas = 2
    selector {
      match_labels = {
        app = "wordpress"
      }
    }

    template {
      metadata {
        labels = {
          app = "wordpress"
        }
      }

      spec {
        container {
          name  = "wordpress"
          image = "wordpress:5.7"

          port {
            container_port = 80
          }

          env {
            name  = "WORDPRESS_DB_HOST"
            value = "mariadb-service.mariadb.svc.cluster.local"
          }

          env {
            name  = "WORDPRESS_DB_USER"
            value = "root"
          }

          env {
            name  = "WORDPRESS_DB_PASSWORD"
            value_from {
              secret_key_ref {
                name = "mariadb-secret"
                key = "mariadb-password"
              }
            }
          }

          env {
            name = "WORDPRESS_DB_NAME"
            value = "wordpress"
          }

          volume_mount {
            name       = "wordpress-storage"
            mount_path = "/var/www/html"
          }
        }

        volume {
          name = "wordpress-storage"
        }
      }
    }
  
    strategy {
      type = "RollingUpdate"
      rolling_update {
        max_surge = "25%"
        max_unavailable = "25%"
      }
    }
  }
}