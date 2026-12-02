terraform {
  required_version = ">= 1.12.0"

  required_providers {
    meshstack = {
      source = "meshcloud/meshstack"
    }
  }
}

provider "meshstack" {
  profile   = "likvid-bank-demo"
  workspace = "devops-platform"
}
