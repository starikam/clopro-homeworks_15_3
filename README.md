# Домашнее задание к занятию «Безопасность в облачных провайдерах - Викторов Михаил»

## Задание

### Задание 1. Yandex Cloud   

1. С помощью ключа в KMS необходимо зашифровать содержимое бакета:

 - создать ключ в KMS;
 - с помощью ключа зашифровать содержимое бакета, созданного ранее.
2. (Выполняется не в Terraform)* Создать статический сайт в Object Storage c собственным публичным адресом и сделать доступным по HTTPS:

 - создать сертификат;
 - создать статическую страницу в Object Storage и применить сертификат HTTPS;
 - в качестве результата предоставить скриншот на страницу с сертификатом в заголовке (замочек).

Полезные документы:

- [Настройка HTTPS статичного сайта](https://cloud.yandex.ru/docs/storage/operations/hosting/certificate).
- [Object Storage bucket](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/storage_bucket).
- [KMS key](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/kms_symmetric_key).

--- 

## Задание 1. Yandex Cloud

### 1. С помощью ключа в KMS необходимо зашифровать содержимое бакета

Взял за основу [конфигурацию второго задания](load-balancer.md). В бакете `netology-viktorov-136b67e7` уже находился файл `network.png` со схемой стенда.

В [kms.tf](kms.tf) создал симметричный ключ `netology-pictures` с алгоритмом `AES_256`. В [storage.tf](storage.tf) добавил в существующий бакет блок `server_side_encryption_configuration`. В нём указал `aws:kms` и ссылку на ID ключа.

![Активный ключ KMS и настройки шифрования существующего бакета](shots/11-kms.png)

Настройка бакета действует только на новые записи. Чтобы зашифровать уже загруженный файл, включил в `source_hash` объекта контрольную сумму исходного PNG и ID ключа. При первом применении Terraform обновил настройки бакета и повторно загрузил `network.png` под прежним именем. При смене ключа файл загрузится снова.

### Проверка

Скачал объект от имени сервисного аккаунта `netology-sa`. В ответе Object Storage получил HTTP 200 и два заголовка.

- `X-Amz-Server-Side-Encryption` - `aws:kms`.
- `X-Amz-Server-Side-Encryption-Aws-Kms-Key-Id` - `abjkposa01i002gbhggn`. Это ID ключа из `terraform output -raw kms_key_id`.

Сравнил SHA-256 скачанного файла и [исходного PNG](assets/network.png). Суммы совпали. При повторном `terraform plan` изменений нет.

![Заголовки ответа для network.png, контрольные суммы и результат анонимного запроса](shots/12-encrypted-object.png)

После включения шифрования анонимный запрос к `network.png` вернул HTTP 403. Страница LAMP из второго задания открывается, но браузер не может загрузить картинку по прежней ссылке. Для чтения зашифрованного объекта нужны права на расшифровку ключом KMS.

### Команды Terraform

Использовал тот же каталог и состояние Terraform, что и в предыдущих заданиях.

```bash
export TF_CLI_CONFIG_FILE="$PWD/.terraformrc"
export YC_SERVICE_ACCOUNT_KEY_FILE="$HOME/.authorized_key.json"
terraform init
terraform validate
terraform plan
terraform apply
terraform output -raw kms_key_id
terraform plan
```
