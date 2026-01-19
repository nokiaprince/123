$ErrorActionPreference = "Stop"

$certPath = "terraform\tls\cert.pem"
$keyPath = "terraform\tls\key.pem"

if (!(Get-Command openssl -ErrorAction SilentlyContinue)) {
  throw "OpenSSL not found in PATH"
}

openssl req -x509 -newkey rsa:2048 -sha256 -days 3650 -nodes `
  -keyout $keyPath `
  -out $certPath `
  -subj "/CN=crud-alb"
