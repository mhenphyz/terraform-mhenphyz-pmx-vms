variable "vm_disk_setup" {
  description = "List of disks to attach to the virtual machine."
  type = list(
    object(
      {
        size                 = string
        storage              = string
        slot_name_id         = string
        type                 = string
        asyncio              = optional(string, "io_uring")
        backup               = optional(bool, true)
        cache                = optional(string, "writeback")
        discard              = optional(bool, false)
        emulatessd           = optional(bool, true)
        format               = optional(string, "qcow2")
        iops_r_burst         = optional(number, 0)
        iops_r_burst_length  = optional(number, 0)
        iops_r_concurrent    = optional(number, 0)
        iops_wr_burst        = optional(number, 0)
        iops_wr_burst_length = optional(number, 0)
        iops_wr_concurrent   = optional(number, 0)
        mbps_r_burst         = optional(number, 0.0)
        mbps_r_concurrent    = optional(number, 0.0)
        mbps_wr_burst        = optional(number, 0.0)
        mbps_wr_concurrent   = optional(number, 0.0)
        readonly             = optional(bool, false)
        replicate            = optional(bool, false)
      }
    )
  )

  validation {
    condition = alltrue([
      for item in var.vm_disk_setup : contains(["io_uring", "native", "threads"], item.asyncio)
    ])
    error_message = "Invalid value for asyncio. Options: io_uring, native, threads."
  }

  validation {
    condition = alltrue([
      for item in var.vm_disk_setup : contains(["directsync", "none", "unsafe", "writeback", "writethrough"], item.cache)
    ])
    error_message = "Invalid value for cache. Options: directsync, none, unsafe, writeback, writethrough."
  }

  validation {
    condition = alltrue([
      for item in var.vm_disk_setup : contains(["raw", "qcow2", "vmdk"], item.format)
    ])
    error_message = "Invalid value for format. Options: raw, qcow2, vmdk."
  }

  validation {
    condition = alltrue([
      for item in var.vm_disk_setup : contains([
        "sata0", "sata1", "sata2", "sata3", "sata4", "sata5",
        "scsi0", "scsi1", "scsi2", "scsi3", "scsi4", "scsi5", "scsi6", "scsi7", "scsi8", "scsi9", "scsi10", "scsi11", "scsi12", "scsi13", "scsi14", "scsi15", "scsi16", "scsi17", "scsi18", "scsi19", "scsi20", "scsi21", "scsi22", "scsi23", "scsi24", "scsi25", "scsi26", "scsi27", "scsi28", "scsi29", "scsi30",
        "virtio0", "virtio1", "virtio2", "virtio3", "virtio4", "virtio5", "virtio6", "virtio7", "virtio8", "virtio9", "virtio10", "virtio11", "virtio12", "virtio13", "virtio14", "virtio15"
      ], item.slot_name_id)
    ])
    error_message = "slot_name_id must be one of sata0-sata5, scsi0-scsi30, or virtio0-virtio15."
  }

  validation {
    condition = alltrue([
      for item in var.vm_disk_setup : contains(["cdrom", "cloudinit", "disk", "ignore"], item.type)
    ])
    error_message = "Invalid disk type. Options: cdrom, cloudinit, disk, ignore."
  }

  validation {
    condition = alltrue([
      for item in var.vm_disk_setup : can(regex("^[1-9][0-9]*[KMGT]?$", item.size))
    ])
    error_message = "Disk size must match ^[1-9][0-9]*[KMGT]?$ (for example, '10G')."
  }

  nullable = false
  default = [{
    format       = "qcow2"
    size         = "10G"
    storage      = "local"
    slot_name_id = "scsi0"
    type         = "disk"
  }]
}

variable "vm_cloud_init" {
  description = "List of cloud-init drives to attach to the virtual machine."
  type = list(
    object(
      {
        slot_name_id = optional(string, "scsi30")
        storage      = string
      }
    )
  )

  validation {
    condition = alltrue([
      for item in var.vm_cloud_init : contains(["ide0", "ide1", "ide2", "ide3", "scsi29", "scsi30"], item.slot_name_id)
    ])
    error_message = "The slot_name_id for cloud-init must be one of 'ide0', 'ide1', 'ide2', 'ide3', 'scsi29', or 'scsi30'."
  }

  nullable = false
  default = [{
    slot_name_id = "scsi30"
    storage      = "local"
  }]
}

variable "vm_cdrom" {
  description = "List of CD-ROM drives to attach to the virtual machine."
  type = list(
    object(
      {
        slot_name_id = optional(string, "scsi29")
        iso          = optional(string, "")
      }
    )
  )

  validation {
    condition = alltrue([
      for item in var.vm_cdrom : contains(["ide0", "ide1", "ide2", "ide3", "scsi29", "scsi30"], item.slot_name_id)
    ])
    error_message = "The slot_name_id for cdrom must be one of 'ide0', 'ide1', 'ide2', 'ide3', 'scsi29', or 'scsi30'."
  }

  validation {
    condition = alltrue([
      for item in var.vm_cdrom : item.iso == "" || can(regex("^[^:]+:iso\\/.+\\.iso$", item.iso))
    ])
    error_message = "ISO path must follow the format '<storage>:iso/<file>.iso' (for example, 'local:iso/debian.iso')."
  }

  nullable = false
  default = [{
    slot_name_id = "scsi29"
  }]
}
