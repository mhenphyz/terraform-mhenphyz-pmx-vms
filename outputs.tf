output "id" {
  description = "Terraform resource ID of the QEMU VM."
  value       = proxmox_vm_qemu.kvm_proxmox.id
}

output "vmid" {
  description = "Numeric Proxmox VE VMID assigned to the VM."
  value       = proxmox_vm_qemu.kvm_proxmox.vmid
}

output "name" {
  description = "Name of the QEMU VM."
  value       = proxmox_vm_qemu.kvm_proxmox.name
}

output "target_node" {
  description = "Proxmox VE node where the VM is currently placed."
  value       = proxmox_vm_qemu.kvm_proxmox.current_node
}

output "default_ipv4_address" {
  description = "Default IPv4 address reported by the QEMU guest agent, if available."
  value       = proxmox_vm_qemu.kvm_proxmox.default_ipv4_address
}

output "default_ipv6_address" {
  description = "Default IPv6 address reported by the QEMU guest agent, if available."
  value       = proxmox_vm_qemu.kvm_proxmox.default_ipv6_address
}

output "ssh_host" {
  description = "SSH host address reported by the provider."
  value       = proxmox_vm_qemu.kvm_proxmox.ssh_host
}

output "ssh_port" {
  description = "SSH port reported by the provider."
  value       = proxmox_vm_qemu.kvm_proxmox.ssh_port
}

output "network_mac_addresses" {
  description = "MAC addresses assigned to the VM's network interfaces."
  value       = [for nic in proxmox_vm_qemu.kvm_proxmox.network : nic.macaddr]
}

output "pool_ids" {
  description = "IDs of any Proxmox resource pools created by this module."
  value       = [for pool in proxmox_pool.pools : pool.poolid]
}
