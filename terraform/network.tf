resource "yandex_vpc_network" "main" {
  name = "crud-net"
}

resource "yandex_vpc_subnet" "subnets" {
  for_each       = toset(var.zones)
  name           = "crud-subnet-${each.value}"
  zone           = each.value
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidrs[each.value]]
}

resource "yandex_vpc_security_group" "alb" {
  name       = "crud-sg-alb"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol       = "TCP"
    description    = "HTTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 443
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "app" {
  name       = "crud-sg-app"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol          = "TCP"
    description       = "From ALB"
    security_group_id = yandex_vpc_security_group.alb.id
    port              = var.app_port
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "db" {
  name       = "crud-sg-db"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol          = "TCP"
    description       = "Postgres from app"
    security_group_id = yandex_vpc_security_group.app.id
    port              = 5432
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
