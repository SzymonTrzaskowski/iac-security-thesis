variable "region" {
  description = "Region AWS"
  type        = string
  default     = "eu-central-1"
}

variable "project" {
  description = "Prefiks nazw zasobow"
  type        = string
  default     = "iac-thesis"
}

variable "ami_id" {
  description = "Identyfikator obrazu AMI serwerow (przykladowy)"
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "db_username" {
  description = "Nazwa uzytkownika administratora bazy danych"
  type        = string
  default     = "appadmin"
}

variable "db_allowed_cidr" {
  description = "Zakres adresow z dostepem do bazy danych"
  type        = string
  # B07 (K2): domyslnie dostep do bazy z dowolnego adresu
  default = "0.0.0.0/0"
}

variable "certificate_arn" {
  description = "Certyfikat TLS load balancera (przykladowy ARN)"
  type        = string
  default     = "arn:aws:acm:eu-central-1:123456789012:certificate/00000000-0000-0000-0000-000000000000"
}
