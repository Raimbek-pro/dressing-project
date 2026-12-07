variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "dressing-511407"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix added to VM names (e.g. 'tf-' to avoid clashing with existing VMs)"
  type        = string
  default     = "tf-"
}

variable "debian_image" {
  description = "OS image for all VMs"
  type        = string
  default     = "debian-cloud/debian-13"
}

variable "vpc_name" {
  description = "Existing GCP VPC name"
  type        = string
  default     = "dressing-vpc"
}

variable "subnet_name" {
  description = "Existing GCP subnet name"
  type        = string
  default     = "dressing-subnet"
}
