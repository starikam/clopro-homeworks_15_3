variable "group_service_account" {
  description = "Имя сервисного аккаунта с ролями compute.editor и load-balancer.editor"
  type        = string
  default     = "netology-sa"
}

data "yandex_iam_service_account" "group" {
  name      = var.group_service_account
  folder_id = var.folder_id
}

resource "yandex_vpc_security_group" "lamp" {
  name       = "lamp-http"
  network_id = yandex_vpc_network.lab.id

  ingress {
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_instance_group" "lamp" {
  name               = "netology-lamp"
  service_account_id = data.yandex_iam_service_account.group.id

  instance_template {
    platform_id = "standard-v3"
    resources {
      cores         = 2
      core_fraction = 20
      memory        = 2
    }

    boot_disk {
      initialize_params {
        image_id = "fd827b91d99psvq5fjit"
        type     = "network-hdd"
        size     = 3
      }
    }

    network_interface {
      network_id         = yandex_vpc_network.lab.id
      subnet_ids         = [yandex_vpc_subnet.public_d.id]
      security_group_ids = [yandex_vpc_security_group.lamp.id]
      nat                = false
    }

    metadata = {
      user-data = templatefile("${path.module}/lamp-init.sh.tftpl", {
        image_url = local.image_url
      })
    }
  }

  scale_policy {
    fixed_scale {
      size = 3
    }
  }

  allocation_policy {
    zones = [yandex_vpc_subnet.public_d.zone]
  }

  deploy_policy {
    max_creating    = 3
    max_deleting    = 1
    max_unavailable = 1
    max_expansion   = 0
  }

  health_check {
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 3
    http_options {
      port = 80
      path = "/"
    }
  }

  load_balancer {
    target_group_name = "netology-lamp-targets"
  }
}
