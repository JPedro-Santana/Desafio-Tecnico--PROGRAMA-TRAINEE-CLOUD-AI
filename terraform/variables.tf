variable "aws_region" {
  description = "AWS region where ECS resources will be created."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Base name for the ECS resources."
  type        = string
  default     = "trainee-devops-api"
}

variable "container_image" {
  description = "Container image URI to run in ECS."
  type        = string
  default     = "registry.example.com/group/project:latest"
}
