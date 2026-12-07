output "tf_newvm_ip" {
  description = "Internal IP of tf-newvm in dressing-subnet"
  value       = google_compute_instance.newvm.network_interface[1].network_ip
}

output "tf_newvm_external_ip" {
  description = "External IP of tf-newvm (default VPC) for SSH and Ansible"
  value       = google_compute_instance.newvm.network_interface[0].access_config[0].nat_ip
}

output "tf_dressing_app_ip" {
  description = "Internal IP of tf-dressing-app in dressing-subnet"
  value       = google_compute_instance.dressing_app.network_interface[0].network_ip
}

output "tf_dressing_db_ip" {
  description = "Internal IP of tf-dressing-db in dressing-subnet"
  value       = google_compute_instance.dressing_db.network_interface[0].network_ip
}
