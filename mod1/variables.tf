variable "instance_name" {}
variable "platform_id" { default = "standard-v3" }
variable "zone" {}
variable "cores" { default = 2 }
variable "memory" { default = 2 }
variable "image_id" {}
variable "subnet_id" {}
variable "ssh_keys" {}

