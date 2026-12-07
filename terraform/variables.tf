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

variable "ssh_user" {
  description = "Linux username for SSH access (used by Ansible)"
  type        = string
  default     = "raimbekq75"
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key injected into tf-newvm metadata for Ansible"
  type        = string
  default     = "~/.ssh/dressing_automation_bot.pub"
}
