terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.149"
    }
  }
}

resource "yandex_compute_instance" "instance" {
  name        = var.instance_name
  platform_id = var.platform_id
  zone        = var.zone
  resources {
    cores  = var.cores
    memory = var.memory
  }


  boot_disk {
    initialize_params {
      image_id = var.image_id
    }
  }


  network_interface {
    subnet_id = var.subnet_id
    nat       = true
  }


  metadata = {
    ssh-keys = var.ssh_keys
  }
}

