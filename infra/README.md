# Infrastructure (AWS — Terraform)

In this repository, **Terraform files live at the repository root** (not in a subfolder):

- `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`
- `modules/vpc/`, `modules/security/`, `modules/ec2/`

```bash
# Run from terraform-summitmedia-aws/ (repo root)
terraform init
terraform apply
```

This `infra/` directory exists to match the **standard curriculum layout**; treat the **parent directory** as the Terraform root.
