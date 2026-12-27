variable "cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "ID каталога для учебного стенда"
  type        = string
}

variable "zone" {
  description = "Зона для обеих подсетей и всех ВМ"
  type        = string
  default     = "ru-central1-a"
}

variable "ssh_source_cidr" {
  description = "Внешний IPv4-адрес клиента SSH с маской /32"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_source_cidr)) && endswith(var.ssh_source_cidr, "/32")
    error_message = "Укажите один IPv4-адрес в формате x.x.x.x/32."
  }
}

variable "ssh_public_key_path" {
  description = "Путь к открытому ключу SSH для пользователя ubuntu"
  type        = string
  default     = "~/.ssh/yc_hw.pub"
}
