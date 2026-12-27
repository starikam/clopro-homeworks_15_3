variable "bucket_name" {
  description = "Глобально уникальное имя бакета Object Storage"
  type        = string
}

resource "yandex_storage_bucket" "pictures" {
  bucket    = var.bucket_name
  folder_id = var.folder_id

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm     = "aws:kms"
        kms_master_key_id = yandex_kms_symmetric_key.pictures.id
      }
    }
  }
}

resource "yandex_storage_object" "network" {
  acl    = "public-read"
  bucket = yandex_storage_bucket.pictures.bucket
  key    = "network.png"
  source = local.network_file
  # Повторно загружаем файл при изменении ключа, даже если его содержимое прежнее.
  source_hash  = sha256("${filesha256(local.network_file)}:${yandex_kms_symmetric_key.pictures.id}")
  content_type = "image/png"
}

locals {
  network_file = "${path.module}/assets/network.png"
  image_url    = "https://storage.yandexcloud.net/${yandex_storage_object.network.bucket}/${yandex_storage_object.network.key}"
}

output "image_url" {
  value = local.image_url
}
