output "vms" {
  description = "Created VM IDs and names keyed by module instance."
  value = {
    for k, m in module.proxmox_vms : k => {
      id          = m.id
      vmid        = m.vmid
      target_node = m.target_node
    }
  }
}
