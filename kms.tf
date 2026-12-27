resource "yandex_kms_symmetric_key" "pictures" {
  name              = "netology-pictures"
  description       = "Шифрование объектов учебного бакета"
  folder_id         = var.folder_id
  default_algorithm = "AES_256"
}

output "kms_key_id" {
  value = yandex_kms_symmetric_key.pictures.id
}
