variable "vm_network_setup" {
  description = "List of network interfaces to attach to the virtual machine."
  type = list(
    object(
      {
        model     = optional(string, "virtio")
        bridge    = optional(string, "vmbr0")
        tag       = optional(number, 0)
        firewall  = optional(bool, true)
        mtu       = optional(number, 1500)
        rate      = optional(number, 0)
        queues    = optional(number, 0)
        link_down = optional(bool, false)
      }
    )
  )

  validation {
    condition = alltrue([
      for item in var.vm_network_setup : contains([
        "e1000", "e1000-82540em", "e1000-82544gc", "e1000-82545em", "i82551", "i82557b", "i82559er", "ne2k_isa", "ne2k_pci", "pcnet", "rtl8139", "virtio", "vmxnet3"
      ], item.model)
    ])
    error_message = "Invalid value for model. Options: e1000, e1000-82540em, e1000-82544gc, e1000-82545em, i82551, i82557b, i82559er, ne2k_isa, ne2k_pci, pcnet, rtl8139, virtio, vmxnet3."
  }

  validation {
    condition = alltrue([
      for item in var.vm_network_setup : item.tag >= 0 && item.tag <= 4095
    ])
    error_message = "VLAN tag must be between 0 and 4095 (0 disables VLAN tagging)."
  }

  validation {
    condition = alltrue([
      for item in var.vm_network_setup : item.mtu == 0 || item.mtu == 1 || (item.mtu >= 576 && item.mtu <= 65520)
    ])
    error_message = "MTU must be 0, 1 (inherit bridge MTU), or between 576 and 65520."
  }

  nullable = false
  default = [{
    bridge = "vmbr0"
  }]
}
