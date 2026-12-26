variable "pm_api_url" {
  type        = string
  description = "Proxmox VE API URL, for example https://pve.example.invalid:8006/api2/json."
  default     = null
}

variable "pm_tls_insecure" {
  type        = bool
  description = "Allow self-signed TLS certificates. Keep false in production; set true only for isolated lab CAs."
  default     = false
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key injected into cloud-init for the guest user."
}

variable "vm_names" {
  type        = set(string)
  description = "Set of VM names to provision with for_each."
  default     = ["app-01.example.invalid"]
}
