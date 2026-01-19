data "yandex_compute_image" "ubuntu_db" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_disk" "db_primary" {
  name = "crud-db-primary-disk"
  zone = var.zones[0]
  type = "network-ssd"
  size = var.db_disk_size_gb
}

resource "yandex_compute_disk" "db_replica" {
  name = "crud-db-replica-disk"
  zone = var.zones[1]
  type = "network-ssd"
  size = var.db_disk_size_gb
}

resource "yandex_compute_instance" "db_primary" {
  name     = "crud-db-primary"
  zone     = var.zones[0]
  hostname = "crud-db-primary"

  resources {
    cores  = var.db_vm_cores
    memory = var.db_vm_memory_gb
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_db.id
      size     = 15
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.db_primary.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnets[var.zones[0]].id
    security_group_ids = [yandex_vpc_security_group.db.id]
    nat                = true
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = templatefile("${path.module}/scripts/db_primary.sh", {
      DB_NAME     = var.db_name
      DB_USER     = var.db_user
      DB_PASSWORD = var.db_password
    })
  }
}

resource "yandex_compute_instance" "db_replica" {
  name     = "crud-db-replica"
  zone     = var.zones[1]
  hostname = "crud-db-replica"

  resources {
    cores  = var.db_vm_cores
    memory = var.db_vm_memory_gb
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_db.id
      size     = 15
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.db_replica.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnets[var.zones[1]].id
    security_group_ids = [yandex_vpc_security_group.db.id]
    nat                = true
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = templatefile("${path.module}/scripts/db_replica.sh", {
      DB_USER      = var.db_user
      DB_PASSWORD  = var.db_password
    })
  }

  depends_on = [yandex_compute_instance.db_primary]
}
