resource "yandex_iam_service_account" "app" {
  name = "sa-app"
}

resource "yandex_iam_service_account" "function" {
  name = "sa-function"
}

resource "yandex_iam_service_account" "mq_admin" {
  name = "sa-mq-admin"
}

resource "yandex_iam_service_account_static_access_key" "mq_admin" {
  service_account_id = yandex_iam_service_account.mq_admin.id
  description        = "Static access key for Terraform to manage YMQ (SQS API)"
}

resource "yandex_iam_service_account_static_access_key" "app_s3" {
  service_account_id = yandex_iam_service_account.app.id
  description        = "Static access key for app to use Object Storage via S3"
}

resource "yandex_iam_service_account_static_access_key" "function_s3" {
  service_account_id = yandex_iam_service_account.function.id
  description        = "Static access key for function to use Object Storage via S3"
}

resource "yandex_resourcemanager_folder_iam_member" "app_logs" {
  folder_id = var.folder_id
  role      = "logging.writer"
  member    = "serviceAccount:${yandex_iam_service_account.app.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "function_logs" {
  folder_id = var.folder_id
  role      = "logging.writer"
  member    = "serviceAccount:${yandex_iam_service_account.function.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "app_storage" {
  folder_id = var.folder_id
  role      = "storage.editor"
  member    = "serviceAccount:${yandex_iam_service_account.app.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "function_storage" {
  folder_id = var.folder_id
  role      = "storage.editor"
  member    = "serviceAccount:${yandex_iam_service_account.function.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "app_mq" {
  folder_id = var.folder_id
  role      = "ymq.writer"
  member    = "serviceAccount:${yandex_iam_service_account.app.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "function_mq" {
  folder_id = var.folder_id
  role      = "ymq.reader"
  member    = "serviceAccount:${yandex_iam_service_account.function.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "function_editor" {
  folder_id = var.folder_id
  role      = "editor"
  member    = "serviceAccount:${yandex_iam_service_account.function.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "function_invoker" {
  folder_id = var.folder_id
  role      = "functions.functionInvoker"
  member    = "serviceAccount:${yandex_iam_service_account.function.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "mq_admin" {
  folder_id = var.folder_id
  role      = "ymq.admin"
  member    = "serviceAccount:${yandex_iam_service_account.mq_admin.id}"
}
