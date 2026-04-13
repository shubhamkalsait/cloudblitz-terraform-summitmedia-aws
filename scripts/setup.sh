#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f terraform.tfvars ]]; then
  echo "Creating terraform.tfvars from example — EDIT allowed_ssh_cidr before apply."
  cp terraform.tfvars.example terraform.tfvars
fi

terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
echo "Review tfplan, then: terraform apply tfplan"
