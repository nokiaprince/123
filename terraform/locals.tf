locals {
  db_primary_host = yandex_compute_instance.db_primary.network_interface[0].ip_address
  db_url          = "postgresql://${var.db_user}:${var.db_password}@${local.db_primary_host}:5432/${var.db_name}"
}
