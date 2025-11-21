resource "kubernetes_secret" "mariadb_secret" {
  metadata {
    name      = "mariadb-secret"
    namespace = "default"
  }

  data = {
    mariadb-password = "siskamariadb"
  }

  type = "Opaque"
}
