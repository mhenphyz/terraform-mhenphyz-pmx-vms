# Basic example

This example configures the `Telmate/proxmox` provider in the root module and calls `terraform-mhenphyz-pmx-vms` with `for_each`.

## Usage

Export your Proxmox VE credentials as environment variables so secrets stay out of `.tf` and `.tfvars` files:

```sh
export PM_API_URL="https://pve.example.invalid:8006/api2/json"
export PM_API_TOKEN_ID="terraform@pve!automation"
export PM_API_TOKEN_SECRET="replace-with-token-secret"
```

Initialize and preview the plan:

```sh
terraform init
terraform plan -var="ssh_public_key=$(cat ~/.ssh/id_ed25519.pub)"
```

Keep `pm_tls_insecure = false` when your Proxmox VE node has a trusted certificate. Set `pm_tls_insecure = true` only in isolated lab environments with self-signed certificates.
