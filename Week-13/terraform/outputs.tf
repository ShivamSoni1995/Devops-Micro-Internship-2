output "vm_name" {
  description = "Compute Engine VM name."
  value       = google_compute_instance.main.name
}

output "public_ip_address" {
  description = "Public IP address for SSH and agent verification."
  value       = google_compute_instance.main.network_interface[0].access_config[0].nat_ip
}

output "ssh_username" {
  description = "SSH username injected into metadata."
  value       = var.ssh_username
}

output "ssh_command" {
  description = "Convenience SSH command for the VM."
  value       = "ssh ${var.ssh_username}@${google_compute_instance.main.network_interface[0].access_config[0].nat_ip}"
}