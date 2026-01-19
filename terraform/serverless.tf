resource "yandex_message_queue" "file_events" {
  name = "file-events"

  access_key = yandex_iam_service_account_static_access_key.mq_admin.access_key
  secret_key = yandex_iam_service_account_static_access_key.mq_admin.secret_key
}

resource "yandex_function" "worker" {
  name               = "file-worker"
  runtime            = "python311"
  entrypoint         = "handler.handler"
  memory             = 128
  execution_timeout  = 10
  service_account_id = yandex_iam_service_account.function.id

  user_hash = filesha256("${path.module}/../function/function.zip")

  content {
    zip_filename = "${path.module}/../function/function.zip"
  }

  environment = {
    BUCKET      = var.bucket_name
    S3_ENDPOINT = "https://storage.yandexcloud.net"
    AWS_ACCESS_KEY_ID     = yandex_iam_service_account_static_access_key.function_s3.access_key
    AWS_SECRET_ACCESS_KEY = yandex_iam_service_account_static_access_key.function_s3.secret_key
  }
}

resource "yandex_function_trigger" "mq_trigger" {
  name = "mq-to-function"

  message_queue {
    queue_id           = yandex_message_queue.file_events.id
    service_account_id = yandex_iam_service_account.function.id
    batch_size         = 1
    batch_cutoff       = "0"
  }

  function {
    id = yandex_function.worker.id
    service_account_id = yandex_iam_service_account.function.id
  }
}
