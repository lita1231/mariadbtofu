# Deployment (MariaDB)
resource "kubernetes_deployment" "mariadb" {
  wait_for_rollout = false

  metadata {
    name      = "mariadb"
    namespace = "default"
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "mariadb"
      }
    }

    template {
      metadata {
        labels = {
          app = "mariadb"
        }
      }

      spec {
        container {
          name  = "mariadb"
          image = "mariadb:latest" # bisa ganti ke tag spesifik, misal "mariadb:12.0"

          port {
            container_port = 3306
          }

          # Root password ambil dari Secret
          env {
            name = "MARIADB_ROOT_PASSWORD"

            value_from {
              secret_key_ref {
                name = "mariadb-secret"
                key  = "mariadb-password"
              }
            }
          }

          # Izinkan root login dari host mana saja
          env {
            name  = "MARIADB_ROOT_HOST"
            value = "%"
          }

          # Database awal yang dibuat
          env {
            name  = "MARIADB_DATABASE"
            value = "lita"
          }

          # User aplikasi untuk akses dari luar
          env {
            name  = "MARIADB_USER"
            value = "enjel"
          }

          env {
            name  = "MARIADB_PASSWORD"
            value = "siska123!"
          }

          volume_mount {
            name       = "mariadb-storage"
            mount_path = "/var/lib/mysql"
          }
        }

        volume {
          name = "mariadb-storage"

          persistent_volume_claim {
            claim_name = "mariadb-pvc"
          }
        }
      }
    }
  }
}

# Service (MariaDB)
resource "kubernetes_service" "mariadb" {
  metadata {
    name      = "mariadb-service"
    namespace = "default"
  }

  spec {
    selector = {
      app = "mariadb"
    }

    port {
      port        = 3306
      target_port = 3306
      node_port   = 30036 # NodePort untuk akses eksternal
    }

    type = "NodePort"
  }
}
