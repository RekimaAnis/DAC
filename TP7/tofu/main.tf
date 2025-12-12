terraform{
    required_version = ">= 0.14.0"
    required_providers {
        openstack = {
            source  = "terraform-provider-openstack/openstack"
            version = "~> 1.53.0"
        }
    }
}

provider "openstack" {
    user_name   = var.username
    tenant_name = var.username
    password    = var.password
    auth_url    = "http://cloud.univ-lille.fr:5000/v3/"
    region      = "RegionOne"
}

# ==========
# Variables
# ==========
variable "username" { 
    type = string 
}

variable "password" {
  type      = string
  sensitive = true
}

variable "ssh_key_name" {
    type = string
}

# Nom du cluster (utile pour les tags / noms)
variable "cluster_name" {
    type    = string
    default = "anis-k8s"
}

# Image Debian (ADAPTE le nom à ce qu’il y a dans Horizon)
variable "debian_image_name" {
    type    = string
    default = "debian13"  # si c'est bien le nom dans Horizon
}

# Flavor du plan de contrôle (au moins 2 vCPU)
variable "control_flavor_name" {
    type    = string
    default = "puissante"
}

# Flavor des workers
variable "worker_flavor_name" {
    type    = string
    default = "puissante"
}

# 🔹 Réseau à utiliser (NOUVEAU)
# Mets ici le nom du réseau sur lequel tu branches déjà tes VMs en TP5
variable "network_name" {
    type    = string
    default = "prive"   # A ADAPTER: le nom réel de ton réseau (ex: "reseau-prive", "m1cc-net", etc.)
}

# ============================
#   VM PLAN DE CONTROLE
# ============================
resource "openstack_compute_instance_v2" "control_plane" {
    provider    = openstack
    name        = "${var.cluster_name}-control"
    flavor_name = var.control_flavor_name
    image_name  = var.debian_image_name
    key_pair    = var.ssh_key_name

    # Tags pour marquer l’appartenance au cluster + rôle
    tags = [
        "cluster=${var.cluster_name}",
        "role=control-plane"
    ]

    # 🔹 Réseau (NOUVEAU)
    network {
        name = var.network_name
    }
}

# ============================
#   VM WORKER 1
# ============================
resource "openstack_compute_instance_v2" "worker1" {
    provider    = openstack
    name        = "${var.cluster_name}-worker1"
    flavor_name = var.worker_flavor_name
    image_name  = var.debian_image_name
    key_pair    = var.ssh_key_name

    tags = [
        "cluster=${var.cluster_name}",
        "role=worker"
    ]

    # 🔹 Réseau (NOUVEAU)
    network {
        name = var.network_name
    }
}

# ============================
#   VM WORKER 2
# ============================
resource "openstack_compute_instance_v2" "worker2" {
    provider    = openstack
    name        = "${var.cluster_name}-worker2"
    flavor_name = var.worker_flavor_name
    image_name  = var.debian_image_name
    key_pair    = var.ssh_key_name

    tags = [
        "cluster=${var.cluster_name}",
        "role=worker"
    ]

    # 🔹 Réseau (NOUVEAU)
    network {
        name = var.network_name
    }
}

# ==========
# Outputs
# ==========
output "control_plane_ip" {
    value       = openstack_compute_instance_v2.control_plane.access_ip_v4
    description = "Adresse IP du noeud de contrôle"
}

output "worker1_ip" {
    value       = openstack_compute_instance_v2.worker1.access_ip_v4
    description = "Adresse IP du worker1"
}

output "worker2_ip" {
    value       = openstack_compute_instance_v2.worker2.access_ip_v4
    description = "Adresse IP des workers"
}

output "workers_ips" {
    value       = [
        openstack_compute_instance_v2.worker1.access_ip_v4,
        openstack_compute_instance_v2.worker2.access_ip_v4,
    ]
    description = "Adresses IP des workers"
}
