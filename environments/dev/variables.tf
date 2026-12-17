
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

