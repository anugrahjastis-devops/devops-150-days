terraform {
  required_version = ">= 1.5.0"

  backend "http" {
    address        = "http://127.0.0.1:18104/tfstate"
    lock_address   = "http://127.0.0.1:18104/tfstate"
    unlock_address = "http://127.0.0.1:18104/tfstate"
    lock_method    = "LOCK"
    unlock_method  = "UNLOCK"
  }

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
