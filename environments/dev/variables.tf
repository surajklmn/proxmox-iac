variable "pve_username" {
  description = "Proxmox username"
  type        = string
}

variable "pve_password" {
  description = "Password"
  type        = string
  sensitive   = true
}

variable "pve_endpoint"{
  description = "End point of proxmox"
  type = string
}
variable "pve_node_name" {
  description = "Node name"
  type        = string
}

variable "pve_ssh_username" {
  description = "Linux SSH username for Proxmox host"
  type = string
}
# We could use the pve_endpoint instead of this, if you don't want to repeat same address twice.

variable "pve_ssh_address" {
  description = "Reachable IP(tailscale) for SSH access to the Proxmox node"
  type = string
}

