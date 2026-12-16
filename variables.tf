variable "source_control_tokens" {
  description = <<EOT
Map of source_control_tokens, attributes below
Required:
    - token (or both of the two fields below)
    - token_key_vault_id (with token_key_vault_secret_name, reads token from Key Vault instead)
    - token_key_vault_secret_name (with token_key_vault_id, reads token from Key Vault instead)
    - type
Optional:
    - token_secret
    - token_secret_key_vault_id (with token_secret_key_vault_secret_name, reads token_secret from Key Vault instead)
    - token_secret_key_vault_secret_name (with token_secret_key_vault_id, reads token_secret from Key Vault instead)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    token                              = optional(string)
    token_key_vault_id                 = optional(string)
    token_key_vault_secret_name        = optional(string)
    type                               = string
    token_secret                       = optional(string)
    token_secret_key_vault_id          = optional(string)
    token_secret_key_vault_secret_name = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.source_control_tokens : (
        v.token != null || (v.token_key_vault_id != null && v.token_key_vault_secret_name != null)
      )
    ])
    error_message = "must set token, or both token_key_vault_id and token_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.source_control_tokens : (
        (v.token_key_vault_id == null) == (v.token_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both token_key_vault_id and token_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.source_control_tokens : (
        (v.token_secret_key_vault_id == null) == (v.token_secret_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both token_secret_key_vault_id and token_secret_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.source_control_tokens : (
        contains(["Bitbucket", "Dropbox", "GitHub", "OneDrive"], v.type)
      )
    ])
    error_message = "must be one of: \"Bitbucket\", \"Dropbox\", \"GitHub\", \"OneDrive\""
  }
  validation {
    condition = alltrue([
      for k, v in var.source_control_tokens : (
        v.token == null || (length(v.token) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.source_control_tokens : (
        v.token_secret == null || (length(v.token_secret) > 0)
      )
    ])
    error_message = "must not be empty"
  }
}

