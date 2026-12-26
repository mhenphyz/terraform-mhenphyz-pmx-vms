# Changelog

## v2.0.0 (unreleased)

### Breaking changes

- Removed the embedded `provider "proxmox"` block and `var.telmate_pmx` from the module so callers can use `for_each`, `count`, `depends_on`, and provider aliases.
- Updated `required_version` to `>= 1.7.0` and `Telmate/proxmox` to `3.0.2-rc10`.
- Switched `proxmox_vm_qemu` from deprecated `vm_state` to `power_state` (valid values are now `'running'` and `'stopped'`; `'started'` was removed).
- Removed unused variables `disk_cdrom` and `disk_cloud_init_storage` (use `vm_cdrom` and `vm_cloud_init`).
- Changed `var.hotplug` default from numeric `0` to string `"0"` and added device-name validation.
- Restricted `vm_network_setup[*].tag` to `0..4095` (was `0..4096`).

### Security

- Marked `var.cipassword` as `sensitive = true`.
- Updated examples and documentation to use `pm_tls_insecure = false` by default and recommend `sshkeys` over passwords.

### Bug fixes

- Wired `var.startup_shutdown`, `var.boot`, `var.bootdisk`, `var.force_recreate_on_change_of`, and `var.skip_ipv4` to `proxmox_vm_qemu.kvm_proxmox`.
- Added mutual-exclusion guard for `skip_ipv4` and `skip_ipv6` required by `Telmate/proxmox` `3.0.2-rc10`.
- Added `depends_on = [proxmox_pool.pools]` on `proxmox_vm_qemu.kvm_proxmox`.
- Aligned `vm_network_setup[*].mtu` validation (`0`, `1`, or `576..65520`) and disk slot error messages with the actual conditions.
- Translated non-English validation messages and fixed typos across variable definitions and documentation.

### Added

- Added `var.ipconfig0` (default `"ip=dhcp"`) to support static cloud-init IP configuration.
- Added `outputs.tf` (`id`, `vmid`, `name`, `target_node`, `default_ipv4_address`, `default_ipv6_address`, `ssh_host`, `ssh_port`, `network_mac_addresses`, `pool_ids`).
- Added `.gitignore`, runnable `examples/basic`, `tests/*.tftest.hcl` mock test suite, and `.github/workflows/ci.yml`.

## v1.0.1

- Added basic resource example and updated `README.md`.

## v1.0.0

- Initial release of `terraform-mhenphyz-pmx-vms` wrapping `proxmox_vm_qemu` and `proxmox_pool`.
