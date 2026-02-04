variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "Existing VPC ID"
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-f]{8,17}$", var.vpc_id))
    error_message = "VPC ID must be a valid format (vpc-xxxxxxxx)."
  }
}

variable "oracle_server_ip" {
  description = "IP address of existing Oracle server"
  type        = string

  validation {
    condition     = can(cidrhost("${var.oracle_server_ip}/32", 0))
    error_message = "Oracle server IP must be a valid IP address."
  }
}

variable "oracle_password" {
  description = "Password for Oracle SYS and dms_user"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.oracle_password) >= 8
    error_message = "Oracle password must be at least 8 characters long."
  }
}

variable "oracle_database_name" {
  description = "Oracle database/service name"
  type        = string
  default     = "XEPDB1"
}

variable "dms_instance_class" {
  description = "DMS replication instance class"
  type        = string
  default     = "dms.c5.large"

  validation {
    condition = contains([
      "dms.c5.large", "dms.c5.xlarge", "dms.c5.2xlarge", "dms.c5.4xlarge",
      "dms.c6i.large", "dms.c6i.xlarge", "dms.c6i.2xlarge", "dms.c6i.4xlarge"
    ], var.dms_instance_class)
    error_message = "DMS instance class must be a valid DMS instance type."
  }
}