# Reference existing VPC and subnet (read-only)
data "google_compute_network" "dressing_vpc" {
  name = var.vpc_name
}

data "google_compute_subnetwork" "dressing_subnet" {
  name   = var.subnet_name
  region = var.region
}

# 1. tf-newvm (e2-medium, 10 GB pd-balanced, dual NIC: default + dressing-vpc)
resource "google_compute_instance" "newvm" {
  name         = "${var.name_prefix}newvm"
  machine_type = "e2-medium"
  zone         = "us-central1-c"
  tags         = ["dressing-new"]

  boot_disk {
    initialize_params {
      image = var.debian_image
      size  = 10
      type  = "pd-balanced"
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }

  network_interface {
    network    = data.google_compute_network.dressing_vpc.id
    subnetwork = data.google_compute_subnetwork.dressing_subnet.id
    network_ip = "10.10.0.30"
    access_config {}
  }

  shielded_instance_config {
    enable_secure_boot          = false
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.ssh_public_key_path)))}"
  }
}

# 2. tf-dressing-app (e2-micro, 20 GB pd-standard, dressing-vpc)
resource "google_compute_instance" "dressing_app" {
  name         = "${var.name_prefix}dressing-app"
  machine_type = "e2-micro"
  zone         = "us-central1-a"
  tags         = ["dressing-app"]

  boot_disk {
    initialize_params {
      image = var.debian_image
      size  = 20
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = data.google_compute_network.dressing_vpc.id
    subnetwork = data.google_compute_subnetwork.dressing_subnet.id
    network_ip = "10.10.0.31"
    access_config {}
  }

  shielded_instance_config {
    enable_secure_boot          = false
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
}

# 3. tf-dressing-db (e2-micro, 20 GB pd-standard, dressing-vpc)
resource "google_compute_instance" "dressing_db" {
  name         = "${var.name_prefix}dressing-db"
  machine_type = "e2-micro"
  zone         = "us-central1-a"
  tags         = ["dressing-db"]

  boot_disk {
    initialize_params {
      image = var.debian_image
      size  = 20
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = data.google_compute_network.dressing_vpc.id
    subnetwork = data.google_compute_subnetwork.dressing_subnet.id
    network_ip = "10.10.0.32"
    access_config {}
  }

  shielded_instance_config {
    enable_secure_boot          = false
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
}
