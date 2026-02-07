variable "environment" {
  description = "Environment name"
  type        = string
}

variable "ssh_public_keys" {
  description = "Map of user names to SSH public keys"
  type        = map(string)
  default     = {}
}

variable "admin_users" {
  description = "List of admin user names with sudo access"
  type        = list(string)
  default     = ["admin"]
}

variable "allowed_ssh_sources" {
  description = "CIDR blocks allowed to SSH into bastion"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "password_policy" {
  description = "Password policy settings"
  type = object({
    min_length      = number
    require_upper   = bool
    require_lower   = bool
    require_digit   = bool
    require_special = bool
    max_age_days    = number
  })
  default = {
    min_length      = 12
    require_upper   = true
    require_lower   = true
    require_digit   = true
    require_special = true
    max_age_days    = 90
  }
}

output "security_config" {
  description = "Security configuration summary"
  value = {
    environment      = var.environment
    admin_users      = var.admin_users
    ssh_key_users    = keys(var.ssh_public_keys)
    allowed_ssh_cidr = var.allowed_ssh_sources
    password_policy  = var.password_policy
  }
}
