# 🛡️ OpenTofu DevSecOps & FinOps Pipeline (LocalStack + Checkov)

[![OpenTofu DevSecOps & FinOps CI](https://github.com/ianhiraok/terraform-devsecops-finops-pipeline/actions/workflows/iac-devsecops-ci.yml/badge.svg)](https://github.com/ianhiraok/terraform-devsecops-finops-pipeline/actions/workflows/iac-devsecops-ci.yml)

Pipeline automatizada de **Infraestrutura como Código (IaC)** aplicando controles de **Segurança Shift-Left (DevSecOps)**, governança financeira (**FinOps**) e testes de integração reais contra uma API AWS emulada (**LocalStack**), sem custos de nuvem.

## 🎯 Arquitetura & Controles Implementados

```mermaid
flowchart LR
    A[Git Push / PR] --> B[OpenTofu fmt & validate]
    B --> C[Checkov Security Scan]
    C --> D[Relatório FinOps]
    D --> E[LocalStack AWS API]
    E --> F[tofu apply + Smoke Test AWS CLI]