# terraform-mhenphyz-pmx-vms

Terraform module that wraps `Telmate/proxmox` `proxmox_vm_qemu` and `proxmox_pool` with typed inputs, input validation, and cloud-init defaults.

## Requirements

- Terraform `>= 1.7.0`
- Provider `Telmate/proxmox` `3.0.2-rc10`

In v2.0.0, this module no longer declares a `provider "proxmox"` block. Configure `provider "proxmox"` in your root module so `for_each`, `count`, `depends_on`, and provider aliases work on the module call.

## Usage

Configure the provider in your root module, export credentials via environment variables, and call the module:

```sh
export PM_API_URL="https://pve.example.invalid:8006/api2/json"
export PM_API_TOKEN_ID="terraform@pve!automation"
export PM_API_TOKEN_SECRET="replace-with-token-secret"
```

```hcl
terraform {
  required_version = ">= 1.7.0"

  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "3.0.2-rc10"
    }
  }
}

provider "proxmox" {
  pm_tls_insecure = false
}

module "proxmox_vms" {
  for_each = toset(["app-01.example.invalid", "app-02.example.invalid"])

  source  = "mhenphyz/pmx-vms/mhenphyz"
  version = "2.0.0"

  clone        = "Template-Rocky10"
  name         = each.value
  target_nodes = ["pve01"]
  ciuser       = "rocky"
  sshkeys      = file("~/.ssh/id_ed25519.pub")
}
```

Prefer `sshkeys` over `cipassword`. Keep `pm_tls_insecure = false` in production; set `pm_tls_insecure = true` only in lab environments with self-signed certificates.

Run `terraform init`, `terraform plan`, and `terraform apply` to review and provision the VMs.

See the runnable [basic example](https://github.com/mhenphyz/terraform-mhenphyz-pmx-vms/tree/main/examples/basic) for dual-disk, static IP, and `startup_shutdown` usage.

## Migration from v1.x to v2.0.0

- **Move provider configuration out of the module call.** Remove `telmate_pmx` from `module "proxmox_vms"` and configure `provider "proxmox"` in your root module instead.
- **Update `hotplug` if passed as a number.** `var.hotplug` now defaults to `"0"` (string). Pass `"0"`, `""`, or a comma-separated list from `network`, `disk`, `cpu`, `memory`, `usb`.
- **Check VLAN tags.** `vm_network_setup[*].tag` now enforces `0` to `4095` per IEEE 802.1Q (`0` disables tagging).
- **Check `skip_ipv4` and `skip_ipv6`.** `Telmate/proxmox` `3.0.2-rc10` treats `skip_ipv4` and `skip_ipv6` as mutually exclusive. Set `skip_ipv6 = false` when setting `skip_ipv4 = true`.
- **Removed unused variables.** Removed `disk_cdrom` and `disk_cloud_init_storage`. Use `vm_cdrom` and `vm_cloud_init` instead.

## Key inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | VM name in Proxmox VE. |
| `target_nodes` | `set(string)` | required | Proxmox VE node names eligible for the VM. |
| `clone` | `string` | required | Source template or VM name to clone. |
| `ipconfig0` | `string` | `"ip=dhcp"` | Cloud-init IP configuration for `net0`. |
| `ciuser` | `string` | `""` | Cloud-init user name. |
| `cipassword` | `string` | `""` | Cloud-init password (sensitive; prefer `sshkeys`). |
| `sshkeys` | `string` | `""` | Newline-delimited SSH public keys for cloud-init. |
| `hotplug` | `string` | `"0"` | Hotplug devices (`network,disk,cpu,memory,usb`) or `"0"`. |
| `startup_shutdown` | `object` | `{ order = -1, shutdown_timeout = -1, startup_delay = -1 }` | Boot order, shutdown timeout, and startup delay. |
| `vm_disk_setup` | `list(object)` | 10G `scsi0` on `local` | Disks attached to the VM. |
| `vm_network_setup` | `list(object)` | `virtio` on `vmbr0` | Network interfaces attached to the VM. |
| `vm_cloud_init` | `list(object)` | `scsi30` on `local` | Cloud-init drives attached to the VM. |
| `vm_cdrom` | `list(object)` | `scsi29` empty | CD-ROM drives attached to the VM. |
| `pool_setup` | `list(object)` | `[]` | Proxmox resource pools created before the VM. |

## Outputs

| Name | Description |
| --- | --- |
| `id` | Terraform resource ID of the QEMU VM. |
| `vmid` | Numeric Proxmox VE VMID. |
| `name` | Name of the QEMU VM. |
| `target_node` | Proxmox VE node where the VM was scheduled. |
| `default_ipv4_address` | Default IPv4 address from the QEMU guest agent. |
| `default_ipv6_address` | Default IPv6 address from the QEMU guest agent. |
| `ssh_host` | SSH host reported by the provider. |
| `ssh_port` | SSH port reported by the provider. |
| `network_mac_addresses` | MAC addresses assigned to the VM network interfaces. |
| `pool_ids` | IDs of resource pools created by the module. |
