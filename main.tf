terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.149"
    }
  }
}

provider "yandex" {
  token     = "y0__xDvxZXvBRjB3RMgt_L9gRTXi62RsdI1gEJKnlopHpUqOQuuvg"
  cloud_id  = "b1guojda8duf7o3gpi6m"
  folder_id = "b1g2dh5hul1tiuhpl1bk"
  zone      = "ru-central1-a"

}

variable "vm1_ip" {
  description = "External or internal IP of VM1 to be balanced"
  type        = string
}

variable "vm2_ip" {
  description = "External or internal IP of VM2 to be balanced"
  type        = string
}

variable "subnet_id_vm1" {
  description = "Subnet ID where VM1 resides"
  type        = string
}

variable "subnet_id_vm2" {
  description = "Subnet ID where VM2 resides"
  type        = string
}

resource "yandex_lb_target_group" "tg_a" {
  name      = "tg-a"
  region_id = "ru-central1"
  
  target {
    subnet_id = var.subnet_id_vm1
    address   = var.vm1_ip
  }
}

resource "yandex_lb_target_group" "tg_b" {
  name      = "tg-b"
  region_id = "ru-central1"

  target {
    subnet_id = var.subnet_id_vm2
    address   = var.vm2_ip
  }
}


resource "yandex_lb_network_load_balancer" "nlb" {
  name = "web-nlb"

  listener {
    name     = "http"
    port     = 80
    protocol = "tcp"
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.tg_a.id
    healthcheck {
      name = "http-a"
      http_options {
        port = 80
        path = "/"
      }
    }
  }


  attached_target_group {
    target_group_id = yandex_lb_target_group.tg_b.id
    healthcheck {
      name = "http-b"
      http_options {
        port = 80
        path = "/"
      }
    }
  }

}

output "nlb_public_ip" {
  value = tolist(flatten([
    for l in yandex_lb_network_load_balancer.nlb.listener :
    [for ea in l.external_address_spec : ea.address]
  ]))
}
