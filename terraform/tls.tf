resource "tls_private_key" "alb" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "alb" {
  private_key_pem = tls_private_key.alb.private_key_pem

  subject {
    common_name  = "crud-alb"
    organization = "CRUD"
  }

  validity_period_hours = 87600

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth",
  ]
}

resource "yandex_cm_certificate" "selfsigned" {
  name = "crud-selfsigned"

  self_managed {
    certificate = tls_self_signed_cert.alb.cert_pem
    private_key = tls_private_key.alb.private_key_pem
  }
}
