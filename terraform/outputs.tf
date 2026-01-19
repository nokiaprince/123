output "alb_public_ip" {
  value = try(yandex_alb_load_balancer.alb.listener[0].endpoint[0].address[0].external_ipv4_address[0].address, null)
}

output "alb_https_url" {
  value = try("https://${yandex_alb_load_balancer.alb.listener[0].endpoint[0].address[0].external_ipv4_address[0].address}", null)
}

output "bucket_name" {
  value = yandex_storage_bucket.uploads.bucket
}

output "db_primary_private_ip" {
  value = yandex_compute_instance.db_primary.network_interface[0].ip_address
}
