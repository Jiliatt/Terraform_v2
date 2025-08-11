terraform {
  required_version = "= 1.12.2"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~>0.148.0"
    }
  }
}


provider "yandex" {
  token     = "y0__xDvxZXvBRjB3RMgt_L9gRTXi62RsdI1gEJKnlopHpUqOQuuvg"
  cloud_id  = "b1guojda8duf7o3gpi6m"
  folder_id = "b1g2dh5hul1tiuhpl1bk"
  zone      = "ru-central1-a"
}

resource "yandex_iam_service_account" "sa" {
  folder_id = var.folder_id
  name      = "skill"
}

resource "yandex_iam_service_account_static_access_key" "sa-static-key" {
  service_account_id = yandex_iam_service_account.sa.id
  description        = "Static Access Key for object storage"
}

resource "yandex_resourcemanager_folder_iam_member" "sa-editor" {
  folder_id = var.folder_id
  role      = "storage.editor"
  member    = "serviceAccount:${yandex_iam_service_account.sa.id}"
}

resource "yandex_storage_bucket" "state" {
  bucket     = "tf-stat-bucket-mentor"
  access_key = yandex_iam_service_account_static_access_key.sa-static-key.access_key
  secret_key = yandex_iam_service_account_static_access_key.sa-static-key.secret_key
}
