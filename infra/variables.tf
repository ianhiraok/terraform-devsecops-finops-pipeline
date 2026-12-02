variable "aws_region" {
  description = "Região AWS alvo"
  type        = string
  default     = "us-east-1"
}

variable "localstack_endpoint" {
  description = "Endpoint do emulador LocalStack para testes de integração"
  type        = string
  default     = "http://localhost:4566"
}

variable "project_name" {
  description = "Prefixo padrão para tags e recursos"
  type        = string
  default     = "devops-secops-lab"
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "production"
}