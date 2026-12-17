terraform{
required_providers{
proxmox={
source = "bpg/proxmox"
version = ">=0.125.1"
}
}
}

provider "proxmox"{
endpoint = var.pve_endpoint
username = var.pve_username
password = var.pve_password
insecure = true
}

module "dev_env"{
source = "../../modules/proxmox-env/"
pve_node_name = var.pve_node_name
}
