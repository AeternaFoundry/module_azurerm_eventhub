variable "eventhubs" {
  description = <<EOT
Map of eventhubs, attributes below
Required:
    - name
    - namespace_id
    - partition_count
Optional:
    - message_retention
    - status
    - capture_description (block):
        - destination (required, block):
            - archive_name_format (required)
            - blob_container_name (required)
            - name (required)
            - storage_account_id (required)
            - storage_authentication_id (optional)
            - storage_authentication_type (optional)
        - enabled (required)
        - encoding (required)
        - interval_in_seconds (optional)
        - size_limit_in_bytes (optional)
        - skip_empty_archives (optional)
    - retention_description (block):
        - cleanup_policy (required)
        - retention_time_in_hours (optional)
        - tombstone_retention_time_in_hours (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name              = string
    namespace_id      = string
    partition_count   = number
    message_retention = optional(number)
    status            = optional(string)
    capture_description = optional(object({
      destination = object({
        archive_name_format         = string
        blob_container_name         = string
        name                        = string
        storage_account_id          = string
        storage_authentication_id   = optional(string)
        storage_authentication_type = optional(string)
      })
      enabled             = bool
      encoding            = string
      interval_in_seconds = optional(number)
      size_limit_in_bytes = optional(number)
      skip_empty_archives = optional(bool)
    }))
    retention_description = optional(object({
      cleanup_policy                    = string
      retention_time_in_hours           = optional(number)
      tombstone_retention_time_in_hours = optional(number)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        can(regex("^[a-zA-Z0-9]([-._a-zA-Z0-9]{0,254}[a-zA-Z0-9])?$", v.name))
      )
    ])
    error_message = "The event hub name can contain only letters, numbers, periods (.), hyphens (-),and underscores (_), up to 256 characters, and it must begin and end with a letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        can(regex("^(/[^/]+/[^/]+)+$", v.namespace_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.retention_description == null || (contains(["Compact", "Delete"], v.retention_description.cleanup_policy))
      )
    ])
    error_message = "must be one of: \"Compact\", \"Delete\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (contains(["Avro", "AvroDeflate"], v.capture_description.encoding))
      )
    ])
    error_message = "must be one of: \"Avro\", \"AvroDeflate\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (v.capture_description.interval_in_seconds == null || (v.capture_description.interval_in_seconds >= 60 && v.capture_description.interval_in_seconds <= 900))
      )
    ])
    error_message = "must be between 60 and 900"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (v.capture_description.size_limit_in_bytes == null || (v.capture_description.size_limit_in_bytes >= 10485760 && v.capture_description.size_limit_in_bytes <= 524288000))
      )
    ])
    error_message = "must be between 10485760 and 524288000"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (contains(["EventHubArchive.AzureBlockBlob"], v.capture_description.destination.name))
      )
    ])
    error_message = "must be one of: \"EventHubArchive.AzureBlockBlob\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (can(regex("^(/[^/]+/[^/]+)+$", v.capture_description.destination.storage_account_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (v.capture_description.destination.storage_authentication_type == null || (contains(["StorageSAS", "SystemAssigned", "UserAssigned"], v.capture_description.destination.storage_authentication_type)))
      )
    ])
    error_message = "must be one of: \"StorageSAS\", \"SystemAssigned\", \"UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.capture_description == null || (v.capture_description.destination.storage_authentication_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.capture_description.destination.storage_authentication_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhubs : (
        v.status == null || (contains(["Active", "Disabled", "SendDisabled"], v.status))
      )
    ])
    error_message = "must be one of: \"Active\", \"Disabled\", \"SendDisabled\""
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

