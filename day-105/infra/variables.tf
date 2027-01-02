variable "worker_count" {
  type        = number
  description = "Number of homogenous worker manifests created via count"
  default     = 2
}

variable "services" {
  type = map(object({
    port     = number
    protocol = string
  }))
  description = "Service map for for_each provisioning"
  default = {
    frontend = { port = 80, protocol = "HTTP" }
    api      = { port = 8080, protocol = "HTTP" }
    metrics  = { port = 9090, protocol = "TCP" }
  }
}

variable "ingress_rules" {
  type = list(object({
    name = string
    cidr = string
    port = number
  }))
  description = "Rules rendered via dynamic block"
  default = [
    { name = "web", cidr = "10.0.0.0/16", port = 80 },
    { name = "tls", cidr = "10.0.0.0/16", port = 443 },
    { name = "ssh-bastion", cidr = "10.1.0.0/24", port = 22 }
  ]
}
