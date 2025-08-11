terraform {
  required_version = "= 1.12.2"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~>0.149.0"
    }
  }

  backend "s3" {
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    bucket     = "tf-stat-bucket-mentor"
    region     = "ru-central1"
    key        = "issue1/lemp.tfstate"
    access_key = "YCAJEDlKrPugIMv7DONkhqUT2"

    skip_requesting_account_id  = true # обязательно для >=1.6.1
    skip_s3_checksum            = true # обязательно для >=1.6.3
    skip_region_validation      = true
    skip_credentials_validation = true
  }

}

provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = "ru-central1-a"
}

resource "yandex_vpc_network" "network" {
  name = "network1"
}

resource "yandex_vpc_subnet" "subnet-1" {
  name           = "subnet1"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}


resource "yandex_vpc_subnet" "subnet-2" {
  name           = "subnet2"
  zone           = "ru-central1-b"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.20.0/24"]
}

data "yandex_compute_image" "lemp1" {
  family = "lemp" # Убедись, что нужный family есть в маркете
}

data "yandex_compute_image" "lemp2" {
  family = "lemp" # Убедись, что нужный family есть в маркете
}


module "lemp_vm1" {
  source        = "./mod1"
  instance_name = "lemp-vm1"
  platform_id   = "standard-v3"
  zone          = "ru-central1-a"
  providers     = { yandex = yandex }
  cores         = 2
  memory        = 2
  image_id      = data.yandex_compute_image.lemp1.id
  subnet_id     = yandex_vpc_subnet.subnet-1.id
  ssh_keys      = "ubuntu:${file("~/.ssh/id_rsa.pub")}"
}

# Для второго VM:

module "lemp_vm2" {
  source        = "./mod1"
  instance_name = "lemp-vm2"
  platform_id   = "standard-v3"
  zone          = "ru-central1-b"
  providers     = { yandex = yandex }
  cores         = 2
  memory        = 2
  image_id      = data.yandex_compute_image.lemp2.id
  subnet_id     = yandex_vpc_subnet.subnet-2.id
  ssh_keys      = "ubuntu:${file("~/.ssh/id_rsa.pub")}"
}

