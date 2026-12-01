terraform {
  required_version = ">= 1.15.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  # B22 (K6): klucze dostepowe zapisane wprost w kodzie
  # (przykladowe, nieprawdziwe klucze z dokumentacji AWS)
  access_key = "AKIAIOSFODNN7EXAMPLE"
  secret_key = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"

  default_tags {
    tags = {
      Project     = var.project
      Environment = "thesis-test"
    }
  }
}
