# promox-iac

Terraform Infrastructure-as-Code for Proxmox VE. It provisions a simple SDN network (zone, virtual network, and subnet with DHCP) and boots an Ubuntu cloud VM using cloud-init.

## Structure

```
.
├── environments/       # Deployable environments (e.g. dev)
│   └── dev/            # Provider config + calls the module
└── modules/
    └── proxmox-env/    # Reusable module: SDN network + VM
```

## Requirements

- [Terraform](https://developer.hashicorp.com/terraform/install)
- A reachable Proxmox VE host
- An SSH key at `~/.ssh/id_ed25519.pub` (used to access the VM)

## Usage

1. Configure your connection values:

   ```sh
   cd environments/dev
   cp terraform.tfvars.example terraform.tfvars
   # edit terraform.tfvars with your endpoint, credentials, node name, etc.
   ```

2. Apply the configuration:

   ```sh
   terraform init
   terraform plan
   terraform apply
   ```

3. Tear everything down when done:

   ```sh
   terraform destroy
   ```

## Notes

- Secrets live in `*.tfvars` and are gitignored; never commit them.
- Terraform state (`*.tfstate`) and provider binaries (`.terraform/`) are gitignored.
- The VM is created on the `local-lvm` datastore with DHCP networking and a default `ubuntu` user.