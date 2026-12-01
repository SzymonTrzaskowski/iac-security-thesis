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
  # B07 (K2) - poprawione: domyslnie dostep tylko z sieci VPC
  default = "10.0.0.0/16"
}

variable "certificate_arn" {
  description = "Certyfikat TLS load balancera (przykladowy ARN)"
  type        = string
  default     = "arn:aws:acm:eu-central-1:123456789012:certificate/00000000-0000-0000-0000-000000000000"
}

variable "admin_cidr" {
  description = "Adres sieci administratora z dostepem SSH do bastionu"
  type        = string
  default     = "203.0.113.10/32"
}

variable "app_db_password" {
  description = "Haslo aplikacji do bazy danych (przekazywane przy wdrozeniu, np. TF_VAR_app_db_password)"
  type        = string
  sensitive   = true
}

variable "backup_account_id" {
  description = "Identyfikator konta AWS przeznaczonego na kopie zapasowe"
  type        = string
  default     = "123456789012"
}
