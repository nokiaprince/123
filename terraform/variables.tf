variable "cloud_id" {
  type = string
}

variable "folder_id" {
  type = string
}

variable "region" {
  type    = string
  default = "ru-central1"
}

variable "zones" {
  type    = list(string)
  default = ["ru-central1-a", "ru-central1-b", "ru-central1-c"]
}

variable "network_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "subnet_cidrs" {
  type = map(string)
  default = {
    "ru-central1-a" = "10.10.1.0/24"
    "ru-central1-b" = "10.10.2.0/24"
    "ru-central1-c" = "10.10.3.0/24"
  }
}

variable "app_port" {
  type    = number
  default = 8000
}

variable "app_image" {
  type        = string
  description = "Container image for the app (e.g. cr.yandex/<registry>/<repo>:tag)"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key to place into instance metadata"
}

variable "bucket_name" {
  type        = string
  description = "Unique Object Storage bucket name"
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_user" {
  type    = string
  default = "app"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_disk_size_gb" {
  type    = number
  default = 30
}

variable "db_vm_cores" {
  type    = number
  default = 2
}

variable "db_vm_memory_gb" {
  type    = number
  default = 4
}
