# Virtualization-Level VM Configuration (`dressing-511407`)

**Virtualization Platform:** Google Cloud Platform (Compute Engine, KVM-based hypervisor)  
**Project ID:** `dressing-511407`  
**Region:** `us-central1`  
**Internal DNS:** `169.254.169.254` (GCP Metadata / Internal DNS)

---

## 1. VM Specifications Summary

| Parameter | `newvm` | `dressing-app` | `dressing-db` |
|---|---|---|---|
| **Role** | All-in-one Docker Compose + Ansible target | Application / Ansible control host | Database host |
| **Zone** | `us-central1-c` | `us-central1-a` | `us-central1-a` |
| **Machine Type** | `e2-medium` | `e2-micro` | `e2-micro` |
| **vCPUs** | 2 vCPUs (shared-core) | 2 vCPUs (shared-core) | 2 vCPUs (shared-core) |
| **RAM** | 4 GB | 1 GB | 1 GB |
| **OS Image** | `debian-13-trixie-v20261109` (Debian 13 Trixie) | `debian-13-trixie-v20261006` (Debian 13 Trixie) | `debian-13-trixie-v20261006` (Debian 13 Trixie) |
| **Architecture** | `x86_64` | `x86_64` | `x86_64` |
| **Boot Disk** | 10 GB `pd-balanced` (Persistent) | 20 GB `pd-standard` (Persistent) | 20 GB `pd-standard` (Persistent) |
| **Storage Bus / Device** | `SCSI` (`newvm`) | `SCSI` (`persistent-disk-0`) | `SCSI` (`persistent-disk-0`) |
| **Network Interfaces** | `nic0`: `default` (`10.128.0.3`) + External NAT<br>`nic1`: `dressing-vpc` (`10.10.0.3`) + External NAT | `nic0`: `dressing-vpc` (`10.10.0.10`) + External NAT | `nic0`: `dressing-vpc` (`10.10.0.20`) + External NAT |
| **NIC Model** | `VIRTIO_NET` (default) | `VIRTIO_NET` (default) | `VIRTIO_NET` (default) |
| **Network Tags** | `dressing-new` | `dressing-app` | `dressing-db` |
| **Security / Devices** | Shielded VM (vTPM enabled, Integrity Monitoring enabled, Secure Boot disabled), Serial Console, no GPU | Shielded VM, Serial Console, no GPU | Shielded VM, Serial Console, no GPU |

---

## 2. VPC Networks & Subnets

| Subnet Name | VPC Network | Region | CIDR Range | Gateway |
|---|---|---|---|---|
| `default` | `default` | `us-central1` | `10.128.0.0/20` | `10.128.0.1` |
| `dressing-subnet` | `dressing-vpc` | `us-central1` | `10.10.0.0/24` | `10.10.0.1` |

---

## 3. Firewall Rules (Relevant to `dressing` VMs)

| Rule Name | VPC Network | Direction | Source | Allowed Ports | Target Tags |
|---|---|---|---|---|---|
| `allow-app-to-newvm-ssh` | `dressing-vpc` | INGRESS | `10.10.0.10/32` | `tcp:22` | `dressing-new` |
| `dressing-allow-ssh-admin` | `dressing-vpc` | INGRESS | `95.82.118.146/32` | `tcp:22` | `dressing-app` |
| `dressing-allow-ssh-iap` | `dressing-vpc` | INGRESS | `35.235.240.0/20` (IAP) | `tcp:22` | `dressing-app`, `dressing-db` |
| `dressing-allow-ssh-jump` | `dressing-vpc` | INGRESS | Tag-based (`dressing-app`) | `tcp:22` | `dressing-db` |
| `dressing-allow-web` | `dressing-vpc` | INGRESS | `0.0.0.0/0` | `tcp:80, 443` | `dressing-app` |
| `dressing-allow-pg-from-app` | `dressing-vpc` | INGRESS | Tag-based (`dressing-app`) | `tcp:5432` | `dressing-db` |
| `dressing-allow-8080-mac` | `dressing-vpc` | INGRESS | `37.99.66.162/32` | `tcp:8080` | `dressing-db` |
| `default-allow-ssh` / `allow-ssh` | `default` | INGRESS | `0.0.0.0/0` | `tcp:22` | All instances |
| `default-allow-internal` | `default` | INGRESS | `10.128.0.0/9` | `tcp/udp/icmp` | All instances |
