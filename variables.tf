variable "name" {
  type        = string
  description = "Name of service"
}

variable "container_name" {
  type        = string
  default     = "app"
  description = "Name of the container within the task definition (set if multiple containers)"
}

variable "repository" {
  type        = string
  default     = null
  description = "Custom docker repository. Defaults to Dockerhub"
}

variable "image" {
  type        = string
  description = "Name of docker image (do not include nexus or tags)"
}

variable "image_tag" {
  type        = string
  default     = null
  description = "Image tag to use (default is environment or latest)"
}

variable "pin_digest" {
  type        = bool
  default     = true
  nullable    = false
  description = "Pin the image to the tag's current digest (looked up with the AWS provider for an ECR repository, the Docker provider otherwise). Set false to reference the tag itself, so a moved tag is picked up by the next deployment"
}

variable "command" {
  type        = list(string)
  default     = null
  description = "Optional command for running Docker image"
}

variable "entrypoint" {
  type        = list(string)
  default     = null
  description = "Optional entrypoint override"
}

variable "cpu" {
  type        = number
  default     = 0.25
  description = "Number of vCPUs for the container"
}

variable "memory_required" {
  type        = number
  default     = 128
  description = "Memory (MB) that should be reserved per container. This will affect host allocation and scaling."
}

variable "max_memory" {
  type    = number
  default = null
}

variable "stop_timeout" {
  type        = number
  default     = null
  description = "Seconds ECS waits after stopping the container (SIGTERM) before killing it, 2 to 120. Defaults to ECS's 30 seconds"
  validation {
    condition     = var.stop_timeout == null || try(var.stop_timeout >= 2 && var.stop_timeout <= 120 && floor(var.stop_timeout) == var.stop_timeout, false)
    error_message = "stop_timeout must be a whole number of seconds from 2 to 120"
  }
}

variable "service_type" {
  type        = string
  default     = "http"
  description = "Must be http or udp"
  validation {
    condition     = contains(["http", "udp"], var.service_type)
    error_message = "Invalid service type"
  }
}

variable "port" {
  type        = number
  default     = null
  description = "Service port if the container exposes an API"
}

variable "ports" {
  type = list(object({
    port        = number
    host_port   = optional(number)
    public_port = optional(number)
    protocol    = optional(string)
    health_check = optional(object({
      enabled      = optional(bool)
      path         = optional(string)
      status_codes = optional(string)
      threshold    = optional(number)
      interval     = optional(number)
      timeout      = optional(number)
    }))
  }))
  default     = null
  description = "Advanced port definitions. Mutually exclusive with 'port'"
}

variable "environment" {
  type        = map(string)
  default     = {}
  description = "Provide custom environment variables"
}

variable "shared_data" {
  type = object({
    efs_id          = string
    access_point_id = string
    mount_path      = string
  })
  default     = null
  description = "Mount an EFS folder in the container. Default EFS path is /shared-data/<name>."
}

variable "aws_logging" {
  type = object({
    group  = string
    region = optional(string)
  })
  default     = null
  description = "Set config to use AWS CloudWatch logging instead of the default Fluent aggregation"
}

variable "secrets" {
  type = object({
    arn  = string
    vars = map(string)
  })
  default     = null
  description = "Secrets Manager JSON secret to expose as environment variables: arn of the secret, and vars mapping each environment variable name to its key in the secret"
}

variable "parameters" {
  type        = map(string)
  default     = {}
  description = "SSM parameters to expose as environment variables: each environment variable name mapped to its parameter's ARN, or its name (/path/name) in the provider's region and account"
}
