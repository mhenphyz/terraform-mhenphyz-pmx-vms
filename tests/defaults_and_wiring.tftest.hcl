mock_provider "proxmox" {}

variables {
  name         = "test-vm-01"
  target_nodes = ["pve01"]
  clone        = "Template-Ubuntu"
}

run "minimal_defaults" {
  command = plan

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.name == "test-vm-01"
    error_message = "Unexpected VM name"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.ipconfig0 == "ip=dhcp"
    error_message = "Default ipconfig0 must be ip=dhcp"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.hotplug == "0"
    error_message = "Default hotplug must be string '0'"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.power_state == "running"
    error_message = "Default power_state must be 'running'"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.skip_ipv6 == true && proxmox_vm_qemu.kvm_proxmox.skip_ipv4 == null
    error_message = "Default skip_ipv6 must be true and skip_ipv4 null"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.startup_shutdown[0].order == -1 && proxmox_vm_qemu.kvm_proxmox.startup_shutdown[0].shutdown_timeout == -1 && proxmox_vm_qemu.kvm_proxmox.startup_shutdown[0].startup_delay == -1
    error_message = "Default startup_shutdown must use -1"
  }

  assert {
    condition     = length(proxmox_pool.pools) == 0
    error_message = "Default pool_setup must create 0 pools"
  }
}

run "full_wiring_static_ip_and_sshkeys" {
  command = plan

  variables {
    boot                        = "order=scsi0;net0"
    bootdisk                    = "scsi0"
    force_recreate_on_change_of = "v2"
    hotplug                     = "network,disk,usb"
    ipconfig0                   = "ip=192.0.2.10/24,gw=192.0.2.1"
    ciuser                      = "ubuntu"
    sshkeys                     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID8tumGJ3vv7B12u0YJhY+IamxPf3MDj9nDYNfmw4+Bo test@example.invalid"
    skip_ipv4                   = true
    skip_ipv6                   = false
    startup_shutdown = {
      order            = 2
      shutdown_timeout = 30
      startup_delay    = 10
    }
    pool_setup = [{
      poolid  = "test-pool"
      comment = "Test pool"
    }]
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.boot == "order=scsi0;net0"
    error_message = "var.boot was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.bootdisk == "scsi0"
    error_message = "var.bootdisk was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.force_recreate_on_change_of == "v2"
    error_message = "var.force_recreate_on_change_of was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.hotplug == "network,disk,usb"
    error_message = "var.hotplug was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.ipconfig0 == "ip=192.0.2.10/24,gw=192.0.2.1"
    error_message = "var.ipconfig0 was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.ciuser == "ubuntu"
    error_message = "var.ciuser was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.sshkeys == "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID8tumGJ3vv7B12u0YJhY+IamxPf3MDj9nDYNfmw4+Bo test@example.invalid"
    error_message = "var.sshkeys was not wired"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.skip_ipv4 == true && proxmox_vm_qemu.kvm_proxmox.skip_ipv6 == null
    error_message = "var.skip_ipv4 / skip_ipv6 wiring failed"
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.startup_shutdown[0].order == 2 && proxmox_vm_qemu.kvm_proxmox.startup_shutdown[0].shutdown_timeout == 30 && proxmox_vm_qemu.kvm_proxmox.startup_shutdown[0].startup_delay == 10
    error_message = "var.startup_shutdown was not wired"
  }

  assert {
    condition     = length(proxmox_pool.pools) == 1 && proxmox_pool.pools[0].poolid == "test-pool"
    error_message = "var.pool_setup was not wired"
  }
}

run "cipassword_is_sensitive" {
  command = plan

  variables {
    cipassword = "temporary-test-value"
  }

  assert {
    condition     = issensitive(var.cipassword)
    error_message = "var.cipassword must be marked sensitive = true"
  }
}

run "boundary_valid_values" {
  command = plan

  variables {
    hotplug = ""
    vm_network_setup = [
      { bridge = "vmbr0", tag = 0, mtu = 1 },
      { bridge = "vmbr1", tag = 4095, mtu = 65520 },
    ]
    vm_cdrom = [{
      slot_name_id = "ide2"
      iso          = "local:iso/debian.iso"
    }]
    vm_cloud_init = [{
      slot_name_id = "ide3"
      storage      = "local"
    }]
  }

  assert {
    condition     = length(proxmox_vm_qemu.kvm_proxmox.network) == 2
    error_message = "Expected 2 network interfaces"
  }
}

run "nullable_defaults_fallback" {
  command = plan

  variables {
    cpu_cores        = null
    hotplug          = null
    skip_ipv4        = null
    startup_shutdown = null
    vm_disk_setup    = null
    vm_network_setup = null
    vm_cdrom         = null
    vm_cloud_init    = null
  }

  assert {
    condition     = proxmox_vm_qemu.kvm_proxmox.hotplug == "0" && proxmox_vm_qemu.kvm_proxmox.cpu[0].cores == 1
    error_message = "Passing null to defaulted variables should fall back to defaults"
  }
}

run "apply_outputs_safe_when_current_node_empty" {
  command = apply

  override_resource {
    target = proxmox_vm_qemu.kvm_proxmox
    values = {
      id           = "pve01/qemu/100"
      vmid         = 100
      current_node = ""
    }
  }

  assert {
    condition     = output.vmid == 100 && output.target_node == "" && length(output.network_mac_addresses) == 1
    error_message = "Outputs failed during apply with empty current_node"
  }
}
