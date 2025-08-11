output "internal_ip_address_vm_1" {
  value = module.lemp_vm1.internal_ip_address_vm
}

output "external_ip_address_vm_1" {
  value = module.lemp_vm1.external_ip_address_vm
}

output "internal_ip_address_vm_2" {
  value = module.lemp_vm2.internal_ip_address_vm
}

output "external_ip_address_vm_2" {
  value = module.lemp_vm2.external_ip_address_vm
}
