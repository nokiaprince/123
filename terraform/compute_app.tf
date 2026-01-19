data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_instance_group" "app" {
  name = "crud-app-ig"

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores  = 2
      memory = 2
    }

    boot_disk {
      initialize_params {
        image_id = data.yandex_compute_image.ubuntu.id
        size     = 15
      }
    }

    network_interface {
      subnet_ids = [for z in var.zones : yandex_vpc_subnet.subnets[z].id]
      security_group_ids = [
        yandex_vpc_security_group.app.id,
      ]
      nat = true
    }

    metadata = {
      ssh-keys = "ubuntu:${var.ssh_public_key}"
      user-data = templatefile("${path.module}/scripts/app_startup.sh", {
        APP_IMAGE = var.app_image
        APP_PORT  = var.app_port
        DATABASE_URL = local.db_url
      })
    }

    service_account_id = yandex_iam_service_account.app.id
  }

  scale_policy {
    fixed_scale {
      size = 2
    }
  }

  allocation_policy {
    zones = var.zones
  }

  deploy_policy {
    max_unavailable = 1
    max_expansion   = 0
  }
}
