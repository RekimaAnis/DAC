terraform{
    required_version = ">= 0.14.0"
    required_providers {
        openstack = {
            source = "terraform-provider-openstack/openstack"
            version = "~> 1.53.0"
        }
    }
}

provider "openstack" {
    user_name = var.username
    tenant_name = var.username
    password = var.password
    auth_url = "http://cloud.univ-lille.fr:5000/v3/"
    region = "RegionOne"
}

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


resource "openstack_compute_instance_v2" "db1" {
    provider = openstack
    name = "db1"
    flavor_name = "moyenne"
    image_name = "ubuntu24.04"
    key_pair = var.ssh_key_name
}

resource "openstack_compute_instance_v2" "db2" {
    provider = openstack
    name = "db2"
    flavor_name = "moyenne"
    image_name = "ubuntu24.04"
    key_pair = var.ssh_key_name
}


output "db1_ip" {
    value = openstack_compute_instance_v2.db1.access_ip_v4
}

output "db2_ip" {
    value = openstack_compute_instance_v2.db2.access_ip_v4
}

