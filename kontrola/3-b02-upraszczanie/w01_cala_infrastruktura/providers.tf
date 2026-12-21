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
  # (losowo wygenerowane, nieprawdziwe klucze - nie naleza do zadnego konta AWS)
  access_key = "AKIAMHIXAOD7SI4DAG47"
  secret_key = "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"

  default_tags {
    tags = {
      Project     = var.project
      Environment = "thesis-test"
    }
  }
}
