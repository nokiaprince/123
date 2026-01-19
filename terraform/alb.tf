resource "yandex_alb_target_group" "app" {
  name = "crud-app-tg"

  dynamic "target" {
    for_each = yandex_compute_instance_group.app.instances
    content {
      subnet_id  = target.value.network_interface[0].subnet_id
      ip_address = target.value.network_interface[0].ip_address
    }
  }

  depends_on = [yandex_compute_instance_group.app]
}

resource "yandex_alb_backend_group" "app" {
  name = "crud-app-bg"

  http_backend {
    name             = "crud-app-http"
    port             = var.app_port
    target_group_ids = [yandex_alb_target_group.app.id]

    healthcheck {
      timeout  = "1s"
      interval = "2s"

      http_healthcheck {
        path = "/health"
      }
    }
  }
}

resource "yandex_alb_http_router" "router" {
  name = "crud-router"
}

resource "yandex_alb_virtual_host" "vh" {
  name           = "crud-vhost"
  http_router_id = yandex_alb_http_router.router.id

  route {
    name = "crud-route"

    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.app.id
      }
    }
  }
}

resource "yandex_alb_load_balancer" "alb" {
  name       = "crud-alb"
  network_id = yandex_vpc_network.main.id

  security_group_ids = [yandex_vpc_security_group.alb.id]

  allocation_policy {
    location {
      zone_id   = var.zones[0]
      subnet_id = yandex_vpc_subnet.subnets[var.zones[0]].id
    }
  }

  listener {
    name = "https"

    endpoint {
      address {
        external_ipv4_address {}
      }

      ports = [443]
    }

    tls {
      default_handler {
        http_handler {
          http_router_id = yandex_alb_http_router.router.id
        }

        certificate_ids = [yandex_cm_certificate.selfsigned.id]
      }
    }
  }

  listener {
    name = "http"

    endpoint {
      address {
        external_ipv4_address {}
      }

      ports = [80]
    }

    http {
      handler {
        http_router_id = yandex_alb_http_router.router.id
      }
    }
  }
}
