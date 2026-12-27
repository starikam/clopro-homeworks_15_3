resource "yandex_lb_network_load_balancer" "lamp" {
  name = "netology-lamp-nlb"

  listener {
    name        = "http"
    port        = 80
    target_port = 80
    protocol    = "tcp"
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_compute_instance_group.lamp.load_balancer[0].target_group_id

    healthcheck {
      name                = "http"
      interval            = 2
      timeout             = 1
      healthy_threshold   = 2
      unhealthy_threshold = 2

      http_options {
        port = 80
        path = "/"
      }
    }
  }
}

output "balancer_url" {
  value = "http://${one(one(yandex_lb_network_load_balancer.lamp.listener).external_address_spec).address}/"
}

output "lamp_group_id" {
  value = yandex_compute_instance_group.lamp.id
}

output "lamp_target_group_id" {
  value = yandex_compute_instance_group.lamp.load_balancer[0].target_group_id
}
