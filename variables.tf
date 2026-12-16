variable "active_directory_domain_service_trusts" {
  description = <<EOT
Map of active_directory_domain_service_trusts, attributes below
Required:
    - domain_service_id
    - name
    - password (or both of the two fields below)
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
    - trusted_domain_dns_ips
    - trusted_domain_fqdn
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    domain_service_id              = string
    name                           = string
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    trusted_domain_dns_ips         = list(string)
    trusted_domain_fqdn            = string
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.active_directory_domain_service_trusts : (
        v.password != null || (v.password_key_vault_id != null && v.password_key_vault_secret_name != null)
      )
    ])
    error_message = "must set password, or both password_key_vault_id and password_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.active_directory_domain_service_trusts : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.active_directory_domain_service_trusts : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.active_directory_domain_service_trusts : (
        length(v.trusted_domain_fqdn) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.active_directory_domain_service_trusts : (
        v.password == null || (length(v.password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

