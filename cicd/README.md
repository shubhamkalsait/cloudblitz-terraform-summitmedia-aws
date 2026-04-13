# CI/CD

This module is **infrastructure-only** (Terraform). There is no application pipeline in-repo.

**Extensions:**

- Add **CodePipeline** to run `terraform plan/apply` from a VCS with OIDC
- Add **Terraform Cloud** / **Spacelift** for remote state and policy checks
