variable "cpu_cores" {
  type        = number
  default     = 1
  nullable    = false
  description = "The number of CPU cores to allocate to the QEMU guest."
  validation {
    condition     = var.cpu_cores >= 1
    error_message = "cpu_cores must be greater than or equal to 1."
  }
}

variable "cpu_limit" {
  type        = number
  default     = 0
  nullable    = false
  description = "The CPU limit for the QEMU guest. 0 means unlimited."
  validation {
    condition     = var.cpu_limit >= 0
    error_message = "cpu_limit must be greater than or equal to 0."
  }
}

variable "cpu_numa" {
  type        = bool
  default     = false
  nullable    = false
  description = "Whether to enable Non-Uniform Memory Access in the QEMU guest."
}

variable "cpu_sockets" {
  type        = number
  default     = 1
  nullable    = false
  description = "The number of CPU sockets to allocate to the QEMU guest."
  validation {
    condition     = var.cpu_sockets >= 1
    error_message = "cpu_sockets must be greater than or equal to 1."
  }
}

variable "cpu_type" {
  type        = string
  default     = "x86-64-v2"
  nullable    = false
  description = "The CPU model to emulate."
  validation {
    condition = contains([
      "athlon", "EPYC", "EPYC-Genoa", "EPYC-Genoa-v2", "EPYC-IBPB", "EPYC-Milan", "EPYC-Milan-v2", "EPYC-Rome", "EPYC-Rome-v2", "EPYC-Turin", "EPYC-v3",
      "Opteron_G1", "Opteron_G2", "Opteron_G3", "Opteron_G4", "Opteron_G5", "phenom", "486", "Broadwell", "Broadwell-IBRS", "Broadwell-noTSX", "Broadwell-noTSX-IBRS",
      "Cascadelake-Server", "Cascadelake-Server-noTSX", "Cascadelake-Server-v2", "Cascadelake-Server-v4", "Cascadelake-Server-v5", "Conroe", "Cooperlake", "Cooperlake-v2",
      "core2duo", "coreduo", "cortex-a57", "cortex-a72", "Haswell", "Haswell-IBRS", "Haswell-noTSX", "Haswell-noTSX-IBRS", "Icelake-Client", "Icelake-Client-noTSX",
      "Icelake-Server", "Icelake-Server-noTSX", "Icelake-Server-v3", "Icelake-Server-v4", "Icelake-Server-v5", "Icelake-Server-v6", "IvyBridge",
      "KnightsMill", "Nehalem", "Nehalem-IBRS", "penrym", "pentium", "pentium2", "pentium3", "SandyBridge", "SandyBridge-IBRS", "SapphireRapids",
      "Skylake-Client", "Skylake-Client-IBRS", "Skylake-Client-noTSX-IBRS", "Skylake-Client-v4", "Skylake-Server", "Skylake-Server-IBRS", "Skylake-Server-noTSX-IBRS",
      "Skylake-Server-v4", "Skylake-Server-v5", "Westmere", "Westmere-IBRS", "kvm32", "kvm64", "max", "qemu32", "qemu64", "x86-64-v2", "x86-64-v2-AES", "x86-64-v3", "x86-64-v4", "host"
    ], var.cpu_type)
    error_message = "Invalid cpu_type. Must be a supported Proxmox VE CPU model."
  }
}

variable "cpu_units" {
  type        = number
  default     = 0
  nullable    = false
  description = "Relative CPU weight for the QEMU guest (0-262144). 0 uses the Proxmox VE default."
  validation {
    condition     = var.cpu_units >= 0 && var.cpu_units <= 262144
    error_message = "cpu_units must be between 0 and 262144."
  }
}

variable "cpu_vcores" {
  type        = number
  default     = 0
  nullable    = false
  description = "Number of virtual cores exposed to the QEMU guest. 0 sets this automatically to sockets * cores."
  validation {
    condition     = var.cpu_vcores >= 0
    error_message = "cpu_vcores must be greater than or equal to 0."
  }
}
