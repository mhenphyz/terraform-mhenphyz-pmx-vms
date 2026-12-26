variable "name" {
  type        = string
  description = "The name of the VM within Proxmox."
}

variable "target_nodes" {
  type        = set(string)
  description = "A set of Proxmox VE node names eligible to host the VM."
}

variable "description" {
  type        = string
  nullable    = false
  default     = ""
  description = "The description of the VM shown in the Notes field of the Proxmox web UI."
}

variable "define_connection_info" {
  type        = bool
  nullable    = false
  default     = true
  description = "Whether Terraform defines SSH connection parameters for provisioners."
}

variable "bios" {
  type        = string
  nullable    = false
  default     = "seabios"
  description = "The BIOS firmware to use: 'seabios' or 'ovmf' (UEFI)."
  validation {
    condition     = contains(["seabios", "ovmf"], var.bios)
    error_message = "Invalid value for bios. Valid options are 'seabios' or 'ovmf'."
  }
}

variable "start_at_node_boot" {
  type        = bool
  nullable    = false
  default     = false
  description = "Whether the guest should start automatically when the Proxmox node boots."
}

variable "startup_shutdown" {
  type = object({
    order            = optional(number, -1)
    shutdown_timeout = optional(number, -1)
    startup_delay    = optional(number, -1)
  })
  nullable = false
  default = {
    order            = -1
    shutdown_timeout = -1
    startup_delay    = -1
  }
  description = "Startup and shutdown configuration for the guest (-1 uses Proxmox defaults)."
  validation {
    condition = (
      var.startup_shutdown.order >= -1 &&
      var.startup_shutdown.shutdown_timeout >= -1 &&
      var.startup_shutdown.startup_delay >= -1
    )
    error_message = "startup_shutdown order, shutdown_timeout, and startup_delay must each be greater than or equal to -1."
  }
}

variable "vm_state" {
  type        = string
  nullable    = false
  default     = "running"
  description = "Desired VM power state ('running' or 'stopped')."
  validation {
    condition     = contains(["running", "stopped"], var.vm_state)
    error_message = "Invalid value for vm_state. Valid options are 'running' or 'stopped'."
  }
}

variable "protection" {
  type        = bool
  nullable    = false
  default     = false
  description = "Whether to protect the VM from accidental removal."
}

variable "tablet" {
  type        = bool
  nullable    = false
  default     = true
  description = "Whether to enable the USB tablet device for absolute mouse positioning in VNC."
}

variable "boot" {
  type        = string
  nullable    = false
  default     = ""
  description = "The boot order for the VM, for example 'order=scsi0;ide2;net0'."
}

variable "bootdisk" {
  type        = string
  nullable    = false
  default     = ""
  description = "Disk device to boot from when overriding the default boot disk."
}

variable "agent" {
  type        = number
  nullable    = false
  default     = 1
  description = "Set to 1 to enable the QEMU Guest Agent, or 0 to disable it."
  validation {
    condition     = contains([0, 1], var.agent)
    error_message = "agent must be 0 or 1."
  }
}

variable "clone" {
  type        = string
  description = "The source template or VM name to clone."
}

variable "full_clone" {
  type        = bool
  nullable    = false
  default     = true
  description = "Set to true to create a full clone, or false to create a linked clone."
}

variable "hastate" {
  type        = string
  nullable    = false
  default     = "started"
  description = "Requested High Availability state for the VM."
  validation {
    condition     = contains(["started", "stopped", "enabled", "disabled", "ignored"], var.hastate)
    error_message = "Invalid value for hastate. Valid options are 'started', 'stopped', 'enabled', 'disabled', or 'ignored'."
  }
}

variable "qemu_os" {
  type        = string
  nullable    = false
  default     = "l26"
  description = "Guest OS type used by Proxmox to apply OS-specific optimizations."
  validation {
    condition     = contains(["other", "wxp", "w2k", "w2k3", "w2k8", "wvista", "win7", "win8", "win10", "win11", "l24", "l26", "solaris"], var.qemu_os)
    error_message = "Invalid value for qemu_os. Must be a supported Proxmox VE guest OS type."
  }
}

variable "memory" {
  type        = number
  nullable    = false
  default     = 512
  description = "The amount of memory to allocate to the VM in megabytes."
  validation {
    condition     = var.memory >= 16
    error_message = "memory must be greater than or equal to 16 MB."
  }
}

variable "balloon" {
  type        = number
  nullable    = false
  default     = 0
  description = "Minimum memory in megabytes for dynamic ballooning. Set to 0 to disable ballooning."
  validation {
    condition     = var.balloon >= 0
    error_message = "balloon must be greater than or equal to 0."
  }
}

variable "hotplug" {
  type        = string
  nullable    = false
  default     = "0"
  description = "Comma-delimited list of hotplug features to enable ('network', 'disk', 'cpu', 'memory', 'usb'), or '0' to disable hotplug."
  validation {
    condition = (
      var.hotplug == "" ||
      var.hotplug == "0" ||
      (
        alltrue([for part in split(",", var.hotplug) : contains(["network", "disk", "cpu", "memory", "usb"], trimspace(part))]) &&
        length(distinct([for part in split(",", var.hotplug) : trimspace(part)])) == length(split(",", var.hotplug))
      )
    )
    error_message = "hotplug must be '', '0', or a comma-delimited list of unique values from: network, disk, cpu, memory, usb."
  }
}

variable "scsihw" {
  type        = string
  nullable    = false
  default     = "virtio-scsi-single"
  description = "The SCSI controller to emulate."
  validation {
    condition     = contains(["lsi", "lsi53c810", "megasas", "pvscsi", "virtio-scsi-pci", "virtio-scsi-single"], var.scsihw)
    error_message = "Invalid value for scsihw. Options: lsi, lsi53c810, megasas, pvscsi, virtio-scsi-pci, virtio-scsi-single."
  }
}

variable "pool" {
  type        = string
  nullable    = false
  default     = ""
  description = "The resource pool to which the VM will be added."
}

variable "tags" {
  type        = string
  nullable    = false
  default     = ""
  description = "Comma-separated tags for the VM (for example, 'tag1,tag2')."
}

variable "force_create" {
  type        = bool
  nullable    = false
  default     = false
  description = "Set to true to always create a new VM instead of reconfiguring an existing VM with the same name."
}

variable "force_recreate_on_change_of" {
  type        = string
  nullable    = false
  default     = ""
  description = "Changing this string forces the VM to be recreated."
}

variable "ci_wait" {
  type        = number
  nullable    = false
  default     = 60
  description = "How long in seconds to wait for cloud-init before provisioning."
  validation {
    condition     = var.ci_wait >= 0
    error_message = "ci_wait must be greater than or equal to 0."
  }
}

variable "ciuser" {
  type        = string
  nullable    = false
  default     = ""
  description = "Override the default cloud-init user for provisioning."
}

variable "cipassword" {
  type        = string
  nullable    = false
  default     = ""
  sensitive   = true
  description = "Override the default cloud-init user's password. Prefer sshkeys over passwords where possible."
}

variable "ciupgrade" {
  type        = bool
  nullable    = false
  default     = true
  description = "Whether to upgrade packages on the guest during cloud-init provisioning."
}

variable "searchdomain" {
  type        = string
  nullable    = false
  default     = ""
  description = "Default DNS search domain suffix for the guest."
}

variable "nameserver" {
  type        = string
  nullable    = false
  default     = ""
  description = "Default DNS server for the guest."
}

variable "sshkeys" {
  type        = string
  nullable    = false
  default     = ""
  description = "Newline-delimited list of SSH public keys to add to the cloud-init user's authorized_keys."
}

variable "ipconfig0" {
  type        = string
  nullable    = false
  default     = "ip=dhcp"
  description = "Cloud-init IP configuration for net0, for example 'ip=dhcp' or 'ip=192.0.2.10/24,gw=192.0.2.1'."
}

variable "automatic_reboot" {
  type        = bool
  nullable    = false
  default     = true
  description = "Whether to reboot the VM automatically when parameter changes require a reboot."
}

variable "automatic_reboot_severity" {
  type        = string
  nullable    = false
  default     = "error"
  description = "Severity emitted when automatic_reboot is false and a reboot is required ('error' or 'warning')."
  validation {
    condition     = contains(["error", "warning"], var.automatic_reboot_severity)
    error_message = "automatic_reboot_severity must be 'error' or 'warning'."
  }
}

variable "skip_ipv4" {
  type        = bool
  nullable    = false
  default     = false
  description = "Skip waiting for an IPv4 address from the QEMU guest agent."
}

variable "skip_ipv6" {
  type        = bool
  nullable    = false
  default     = true
  description = "Skip waiting for an IPv6 address from the QEMU guest agent."
}

variable "agent_timeout" {
  type        = number
  nullable    = false
  default     = 90
  description = "Timeout in seconds to keep polling for an IP address once connected to the guest agent."
  validation {
    condition     = var.agent_timeout >= 1
    error_message = "agent_timeout must be greater than or equal to 1."
  }
}

variable "pool_setup" {
  type = list(
    object({
      poolid  = optional(string)
      comment = optional(string, "")
    })
  )
  nullable    = false
  default     = []
  description = "Optional list of Proxmox resource pools to create."
}
