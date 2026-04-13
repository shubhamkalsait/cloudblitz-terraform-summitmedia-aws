# SummitMedia Terraform — Setup

## 1. Install Terraform

https://developer.hashicorp.com/terraform/install

## 2. AWS credentials

```bash
export AWS_PROFILE=your-profile
# or AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY
```

## 3. Configure variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set `allowed_ssh_cidr` to your **public IP /32** (example discovery: `curl -s ifconfig.me`).

## 4. Init and apply

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## 5. Outputs

```bash
terraform output ec2_public_ip
```

SSH (after instance boot & user-data):

```bash
ssh -i ~/.ssh/your-key.pem ec2-user@<ec2_public_ip>
```

Note: This stack does **not** create an SSH key pair; for class demos attach an existing key via module extension or use EC2 Instance Connect.

## 6. Remote state (recommended for teams)

Add a `backend "s3" {}` block in `versions.tf` with a dedicated bucket and DynamoDB lock table — see Terraform AWS backend docs.
