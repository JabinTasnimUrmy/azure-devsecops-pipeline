variable "location" {
  type = string
  default = "West Europe"
}

variable "prefix" {
  type = string
  default = "devsecops"
}

variable "aks_node_count" {
  type = number
  default = 2
}
