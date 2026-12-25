variable "location" {
  type    = string
  default = "West Europe"
}

variable "prefix" {
  type    = string
  default = "devsecops"
}

variable "aks_node_count" {
  type    = number
  default = 1
}

variable "aks_vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "acr_name" {
  type    = string
  default = "acrjabindevsecops"
}

variable "authorized_ip_ranges" {
  type = list(string)

  validation {
    condition     = length(var.authorized_ip_ranges) > 0 && !contains(var.authorized_ip_ranges, "0.0.0.0/0")
    error_message = "Provide at least one trusted IP range and never 0.0.0.0/0."
  }
}
