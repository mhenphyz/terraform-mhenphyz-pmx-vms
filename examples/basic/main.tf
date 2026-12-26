provider "proxmox" {
  pm_api_url      = var.pm_api_url
  pm_tls_insecure = var.pm_tls_insecure
}

module "proxmox_vms" {
  for_each = var.vm_names

  source = "../../"

  clone        = "Template-Rocky10"
  name         = each.value
  target_nodes = ["pve01"]
  memory       = 2048
  cpu_cores    = 2
  cpu_sockets  = 1
  cpu_type     = "x86-64-v3"
  ipconfig0    = "ip=dhcp"
  ciuser       = "rocky"
  sshkeys      = var.ssh_public_key

  startup_shutdown = {
    order            = 1
    shutdown_timeout = 30
    startup_delay    = 5
  }

  vm_disk_setup = [
    {
      size         = "10G"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "disk"
    },
    {
      size         = "1G"
      storage      = "local"
      slot_name_id = "scsi1"
      type         = "disk"
    }
  ]

  vm_network_setup = [{
    bridge = "vmbr0"
  }]
}
