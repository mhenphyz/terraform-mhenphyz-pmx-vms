mock_provider "proxmox" {}

variables {
  name         = "test-vm-01"
  target_nodes = ["pve01"]
  clone        = "Template-Ubuntu"
}

run "vlan_tag_4096_rejected" {
  command = plan

  variables {
    vm_network_setup = [{
      bridge = "vmbr0"
      tag    = 4096
    }]
  }

  expect_failures = [var.vm_network_setup]
}

run "vlan_tag_negative_rejected" {
  command = plan

  variables {
    vm_network_setup = [{
      bridge = "vmbr0"
      tag    = -1
    }]
  }

  expect_failures = [var.vm_network_setup]
}

run "network_mtu_too_small_rejected" {
  command = plan

  variables {
    vm_network_setup = [{
      bridge = "vmbr0"
      mtu    = 100
    }]
  }

  expect_failures = [var.vm_network_setup]
}

run "network_mtu_too_large_rejected" {
  command = plan

  variables {
    vm_network_setup = [{
      bridge = "vmbr0"
      mtu    = 70000
    }]
  }

  expect_failures = [var.vm_network_setup]
}

run "network_model_invalid_rejected" {
  command = plan

  variables {
    vm_network_setup = [{
      bridge = "vmbr0"
      model  = "invalid-nic"
    }]
  }

  expect_failures = [var.vm_network_setup]
}

run "hotplug_invalid_rejected" {
  command = plan

  variables {
    hotplug = "invalid_feature"
  }

  expect_failures = [var.hotplug]
}

run "hotplug_trailing_comma_rejected" {
  command = plan

  variables {
    hotplug = "network,"
  }

  expect_failures = [var.hotplug]
}

run "disk_ide0_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "10G"
      storage      = "local"
      slot_name_id = "ide0"
      type         = "disk"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "cdrom_invalid_iso_rejected" {
  command = plan

  variables {
    vm_cdrom = [{
      slot_name_id = "ide2"
      iso          = "debian.iso"
    }]
  }

  expect_failures = [var.vm_cdrom]
}

run "cloud_init_invalid_slot_rejected" {
  command = plan

  variables {
    vm_cloud_init = [{
      slot_name_id = "scsi0"
      storage      = "local"
    }]
  }

  expect_failures = [var.vm_cloud_init]
}

run "cpu_cores_zero_rejected" {
  command = plan

  variables {
    cpu_cores = 0
  }

  expect_failures = [var.cpu_cores]
}

run "cpu_type_invalid_rejected" {
  command = plan

  variables {
    cpu_type = "invalid-cpu"
  }

  expect_failures = [var.cpu_type]
}

run "startup_shutdown_invalid_rejected" {
  command = plan

  variables {
    startup_shutdown = {
      order = -2
    }
  }

  expect_failures = [var.startup_shutdown]
}

run "skip_ipv4_and_skip_ipv6_both_true_rejected" {
  command = plan

  variables {
    skip_ipv4 = true
    skip_ipv6 = true
  }

  expect_failures = [proxmox_vm_qemu.kvm_proxmox]
}

run "vm_state_started_rejected" {
  command = plan

  variables {
    vm_state = "started"
  }

  expect_failures = [var.vm_state]
}

run "agent_timeout_zero_rejected" {
  command = plan

  variables {
    agent_timeout = 0
  }

  expect_failures = [var.agent_timeout]
}

run "cpu_units_above_max_rejected" {
  command = plan

  variables {
    cpu_units = 262145
  }

  expect_failures = [var.cpu_units]
}

run "disk_size_zero_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "0G"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "disk"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "duplicate_disk_slot_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "10G"
      storage      = "local"
      slot_name_id = "scsi30"
      type         = "disk"
    }]
  }

  expect_failures = [proxmox_vm_qemu.kvm_proxmox]
}

run "agent_invalid_rejected" {
  command = plan

  variables {
    agent = 2
  }

  expect_failures = [var.agent]
}

run "automatic_reboot_severity_invalid_rejected" {
  command = plan

  variables {
    automatic_reboot_severity = "critical"
  }

  expect_failures = [var.automatic_reboot_severity]
}

run "balloon_negative_rejected" {
  command = plan

  variables {
    balloon = -1
  }

  expect_failures = [var.balloon]
}

run "bios_invalid_rejected" {
  command = plan

  variables {
    bios = "legacy"
  }

  expect_failures = [var.bios]
}

run "ci_wait_negative_rejected" {
  command = plan

  variables {
    ci_wait = -1
  }

  expect_failures = [var.ci_wait]
}

run "cpu_limit_negative_rejected" {
  command = plan

  variables {
    cpu_limit = -1
  }

  expect_failures = [var.cpu_limit]
}

run "cpu_sockets_zero_rejected" {
  command = plan

  variables {
    cpu_sockets = 0
  }

  expect_failures = [var.cpu_sockets]
}

run "cpu_vcores_negative_rejected" {
  command = plan

  variables {
    cpu_vcores = -1
  }

  expect_failures = [var.cpu_vcores]
}

run "hastate_invalid_rejected" {
  command = plan

  variables {
    hastate = "unknown"
  }

  expect_failures = [var.hastate]
}

run "memory_below_minimum_rejected" {
  command = plan

  variables {
    memory = 8
  }

  expect_failures = [var.memory]
}

run "qemu_os_invalid_rejected" {
  command = plan

  variables {
    qemu_os = "freebsd"
  }

  expect_failures = [var.qemu_os]
}

run "scsihw_invalid_rejected" {
  command = plan

  variables {
    scsihw = "nvme"
  }

  expect_failures = [var.scsihw]
}

run "hotplug_duplicate_rejected" {
  command = plan

  variables {
    hotplug = "disk,disk"
  }

  expect_failures = [var.hotplug]
}

run "startup_shutdown_timeout_invalid_rejected" {
  command = plan

  variables {
    startup_shutdown = {
      shutdown_timeout = -2
    }
  }

  expect_failures = [var.startup_shutdown]
}

run "startup_shutdown_delay_invalid_rejected" {
  command = plan

  variables {
    startup_shutdown = {
      startup_delay = -2
    }
  }

  expect_failures = [var.startup_shutdown]
}

run "disk_asyncio_invalid_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "10G"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "disk"
      asyncio      = "invalid"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "disk_cache_invalid_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "10G"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "disk"
      cache        = "invalid"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "disk_format_invalid_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "10G"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "disk"
      format       = "iso"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "disk_type_invalid_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "10G"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "invalid"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "disk_size_non_numeric_rejected" {
  command = plan

  variables {
    vm_disk_setup = [{
      size         = "abc"
      storage      = "local"
      slot_name_id = "scsi0"
      type         = "disk"
    }]
  }

  expect_failures = [var.vm_disk_setup]
}

run "cdrom_invalid_slot_rejected" {
  command = plan

  variables {
    vm_cdrom = [{
      slot_name_id = "scsi0"
      iso          = ""
    }]
  }

  expect_failures = [var.vm_cdrom]
}
