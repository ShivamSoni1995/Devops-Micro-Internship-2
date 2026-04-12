variable "project_id" {
  description = "GCP project ID used for the deployment."
  type        = string
}

variable "region" {
  description = "Region for the custom subnetwork."
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "Zone for the self-hosted agent VM."
  type        = string
  default     = "asia-south1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all GCP resources."
  type        = string
  default     = "week13-azdo-agent"
}

variable "network_name" {
  description = "Custom VPC network name."
  type        = string
  default     = "week13-azdo-agent-vpc"
}

variable "subnetwork_name" {
  description = "Custom subnetwork name."
  type        = string
  default     = "week13-azdo-agent-subnet"
}

variable "subnetwork_cidr" {
  description = "CIDR range for the agent subnet."
  type        = string
  default     = "10.13.1.0/24"
}

variable "firewall_ssh_name" {
  description = "Firewall rule name for SSH."
  type        = string
  default     = "week13-allow-ssh"
}

variable "firewall_https_name" {
  description = "Firewall rule name for HTTPS."
  type        = string
  default     = "week13-allow-https"
}

variable "firewall_http_name" {
  description = "Firewall rule name for HTTP (Nginx on port 80)."
  type        = string
  default     = "week13-allow-http"
}


variable "vm_name" {
  description = "Compute Engine VM name."
  type        = string
  default     = "week13-azdo-agent-vm"
}

variable "machine_type" {
  description = "Machine type for the demo VM."
  type        = string
  default     = "e2-micro"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GB."
  type        = number
  default     = 20
}

variable "boot_disk_type" {
  description = "Boot disk type."
  type        = string
  default     = "pd-balanced"
}

variable "ssh_username" {
  description = "Linux username created from the injected SSH key metadata."
  type        = string
  default     = "devops"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key used for the VM."
  type        = string
  default     = "../../Week-12/.ssh/id_ed25519.pub"
}