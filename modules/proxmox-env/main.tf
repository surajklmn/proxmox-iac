resource "proxmox_sdn_zone_simple" "env_zone1"{
id = "devzone1"
dhcp = "dnsmasq"
ipam = "pve"
}

resource "proxmox_sdn_vnet" "env_vnet1"{
id = "devnet1"
zone = proxmox_sdn_zone_simple.env_zone1.id
}

resource "proxmox_sdn_subnet" "env_subnet" {
cidr = "10.10.0.0/24"
vnet = proxmox_sdn_vnet.env_vnet1.id
gateway = "10.10.0.1"
snat = true
dhcp_range = {
  start_address = "10.10.0.100"
  end_address = "10.10.0.200"
}
}

resource "proxmox_sdn_applier" "apply"{
depends_on=[
proxmox_sdn_zone_simple.env_zone1,
proxmox_sdn_vnet.env_vnet1,
proxmox_sdn_subnet.env_subnet
]
}
resource "proxmox_sdn_applier" "finalizer"{
# We add this cause terraform destroys infra in reverse order
}

resource "proxmox_download_file" "ubuntu_cloud_image"{
  node_name = var.pve_node_name
  datastore_id = "local"
  content_type = "iso"
  url = "https://cloud-images.ubuntu.com/stonking/current/stonking-server-cloudimg-amd64.img"
}

resource "proxmox_virtual_environment_vm" "create_vm"{
  name = "test" # ToDO: Make the vm name as a variable.
  node_name = var.pve_node_name
  started = true # Setting this true boots the VM automatically after creation
  depends_on = [proxmox_sdn_applier.apply] # Makes terraform wait until the SDN changes are actually applied in proxmox before starting the VM
  stop_on_destroy = true
  cpu {
    cores = 2
  }
  memory {
    dedicated = 2048
  }

  disk {
    datastore_id = "local-lvm"
    interface = "virtio0"
    file_id = proxmox_download_file.ubuntu_cloud_image.id
    size = 10
    # create a 10GB virtual hard drive on local-lvm and clones the downloaded ubuntu image
  }
  network_device{
    #bridge = "devnet"
    #avoided hardcoding the vnet id for reusability and automatic creation, so vnet is created before VM which avoids race conditions.
    bridge = proxmox_sdn_vnet.env_vnet1.id
  }

  # Since, our cloud image is stripped down templates with no default user and no password, and no network config, Without this block the VM will boot straight to a login prompt and nobo can log into. 
  initialization {
    datastore_id = "local-lvm"
    # This tells proxmox where to save the cloud init drive, since it is a driver we save it in local-lvm
    # local for templates/images, directory storage
    # local-lvm for drives, thin block storage 

    user_account {
      username = "ubuntu"
      password = "1234" # ToDO: Make this modular too
      keys = [trimspace(file("~/.ssh/id_ed25519.pub"))]
      # TODO : make this modular too instead of hardcoding
    }
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }
}


