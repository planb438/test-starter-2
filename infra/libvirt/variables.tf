variable "pool" {
  type    = string
  default = "default"
}

variable "image_url" {
  type    = string
  default = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}

variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "gateway" {
  type    = string
  default = "192.168.122.1"
}

# VM names start with ck- and use .20-.22 so they never touch another lab on the same host.
# Sized for an 18 GB host that is also a desktop: 11 GB to the cluster, ~7 GB left.
variable "nodes" {
  type = map(object({
    ip        = string
    vcpu      = number
    memory_mb = number
    disk_gb   = number
  }))
  default = {
    "ck-cp1" = { ip = "192.168.122.20", vcpu = 2, memory_mb = 3072, disk_gb = 30 }
    "ck-w1"  = { ip = "192.168.122.21", vcpu = 2, memory_mb = 4096, disk_gb = 60 }
    "ck-w2"  = { ip = "192.168.122.22", vcpu = 2, memory_mb = 4096, disk_gb = 60 }
  }
}
