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

  # B22 (K6) - poprawione: brak kluczy w kodzie; poswiadczenia pobierane
  # ze zmiennych srodowiskowych lub profilu AWS CLI (w potoku - OIDC)

  default_tags {
    tags = {
      Project     = var.project
      Environment = "thesis-test"
    }
  }
}
