# STUDENT-INSTRUCTION.md — SummitMedia AWS Infrastructure + Asset Dashboard
**Powered by CloudBlitz | Greamio Technologies Private Limited**

---

## 1. Project Overview

You are provisioning AWS infrastructure using Terraform and deploying a **Media Asset Management Dashboard** on the provisioned EC2 instance. The application is a Flask + Bootstrap 5 web app that tracks digital production assets (videos, images, documents) linked to client projects.

**Two parts to this project:**
1. **Application** — run locally via Docker Compose to develop and validate the Flask app
2. **Infrastructure** — use Terraform to provision AWS resources and deploy the app on EC2

---

## 2. Prerequisites

| Tool | Version | Purpose |
|---|---|---|
| Docker Desktop | 24.0+ | Run app locally |
| Terraform | 1.7+ | Provision AWS infrastructure |
| AWS CLI | 2.x | Configure AWS credentials |
| AWS Account | Free tier or paid | Deploy infrastructure |
| Python 3.12 (optional) | 3.12 | Local Flask development |

---

## 3. Prerequisite Setup

### Step 3.1 — Install Terraform

**Mac:**
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
terraform --version
# Terraform v1.7.x
```

**Linux:**
```bash
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
terraform --version
```

### Step 3.2 — Install and configure AWS CLI

**Mac:**
```bash
brew install awscli
aws --version
# aws-cli/2.x.x
```

**Linux:**
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip && sudo ./aws/install
aws --version
```

**Configure credentials:**
```bash
aws configure
# AWS Access Key ID: <your key>
# AWS Secret Access Key: <your secret>
# Default region: ap-south-1   (or your preferred region)
# Default output format: json

# Verify
aws sts get-caller-identity
# Returns your AWS account ID and ARN
```

---

## 4. Running the App Locally (Docker Compose)

### Step 4.1 — Navigate to the app directory

```bash
cd terraform-summitmedia-aws/app
ls
# frontend/  backend/  database/  docker/  docker-compose.yml
```

### Step 4.2 — Understand the backend

```python
# app.py key routes:
GET  /health          → service health check
GET  /api/stats       → dashboard KPIs (total assets, projects, storage)
GET  /api/assets      → list all assets (supports ?type= and ?search= filters)
POST /api/assets      → create new asset record
PUT  /api/assets/:id  → update asset metadata
DELETE /api/assets/:id → delete asset
GET  /api/projects    → list all projects
POST /api/projects    → create new project
```

The Flask app auto-initialises the SQLite database on startup using `schema.sql` and `seed.sql`. The database file lives at `/data/summitmedia.db` inside the container, persisted to a Docker named volume.

### Step 4.3 — Build and run

```bash
docker compose up -d --build

# Check containers
docker compose ps
# NAME                      STATUS
# summitmedia_api           Up
# summitmedia_frontend      Up
```

### Step 4.4 — Open the dashboard

```
http://localhost:8082
```

You should see the dark-themed Bootstrap dashboard with:
- Stat cards: Total Assets, Total Projects, Total Storage
- Asset type breakdown badges
- Navigation: Dashboard | Assets | Projects

### Step 4.5 — Test the API

```bash
# Health check
curl http://localhost:8082/health
# {"status":"ok","service":"summitmedia-api"}

# Stats
curl http://localhost:8082/api/stats
# {"totalAssets":8,"totalProjects":4,"totalStorageMB":8714.9,"byType":[...]}

# List assets
curl http://localhost:8082/api/assets | python3 -m json.tool | head -30

# Create a new asset
curl -X POST http://localhost:8082/api/assets \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Client Logo Final",
    "asset_type": "graphic",
    "file_path": "s3://summitmedia-assets/graphics/client-logo-final.svg",
    "project": "Brand Refresh 2024",
    "file_size_mb": 1.2
  }' | python3 -m json.tool
```

---

## 5. Terraform Infrastructure Deployment

### Step 5.1 — Navigate to the Terraform directory

```bash
cd terraform-summitmedia-aws/infra/terraform
ls
# main.tf  variables.tf  outputs.tf  modules/
```

### Step 5.2 — Create your variables file

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your specific values
```

Key variables to set:
```hcl
aws_region     = "ap-south-1"
project_name   = "summitmedia"
environment    = "dev"
allowed_ssh_ip = "YOUR_PUBLIC_IP/32"   # run: curl ifconfig.me
```

### Step 5.3 — Initialise Terraform

```bash
terraform init
```

Expected output:
```
Initializing the backend...
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 5.0"...
- Installing hashicorp/aws v5.x.x...

Terraform has been successfully initialized!
```

> `terraform init` downloads the AWS provider and any modules. This only needs to run once (or when you add new providers).

### Step 5.4 — Plan the deployment

```bash
terraform plan -var-file="terraform.tfvars"
```

Read the plan output carefully. You should see:
- `+ aws_vpc.main` — VPC being created
- `+ aws_subnet.public` — Public subnet
- `+ aws_instance.summitmedia_app` — EC2 instance
- `+ aws_s3_bucket.assets` — S3 bucket for assets
- `+ aws_security_group.app_sg` — Security group

No resources should be destroyed on a fresh apply.

### Step 5.5 — Apply the infrastructure

```bash
terraform apply -var-file="terraform.tfvars"
# Type "yes" when prompted

# After apply completes (2–4 minutes):
terraform output
# ec2_public_ip = "13.x.x.x"
# s3_bucket_name = "summitmedia-assets-XXXXX"
```

### Step 5.6 — Wait for EC2 to boot and deploy the app

The EC2 `user_data` script installs Docker and starts the application. This takes 3–5 minutes after the EC2 instance is created.

```bash
# Check if the app is up (replace with your EC2 IP)
EC2_IP=$(terraform output -raw ec2_public_ip)
curl http://$EC2_IP/health

# If it returns {"status":"ok"}, the app is running
# If it returns connection refused, wait 2 more minutes
```

Open `http://<EC2_PUBLIC_IP>` in your browser.

---

## 6. Exploring Terraform State

```bash
# List all resources managed by Terraform
terraform state list

# Show details of a specific resource
terraform state show aws_instance.summitmedia_app

# Show all outputs
terraform output

# See what would change if you modified a variable
terraform plan -var="environment=prod"
```

---

## 7. Making Changes with Terraform

### Add a security group rule (allow HTTPS)

1. Edit `main.tf` — find the security group resource and add port 443
2. Run `terraform plan` — verify only the SG rule is being added
3. Run `terraform apply`

> **Terraform's power:** It only changes what you've actually changed. If you modify one security group rule, it updates only that rule — not the entire infrastructure.

---

## 8. Monitoring and Validation

```bash
# SSH into the EC2 instance (use your key pair)
ssh -i ~/.ssh/your-key.pem ubuntu@$(terraform output -raw ec2_public_ip)

# On the EC2 instance:
docker compose -f /app/docker-compose.yml ps
docker logs summitmedia_api --tail 20
curl localhost:5000/health
```

---

## 9. Sample Output

### `terraform apply` summary
```
Apply complete! Resources: 12 added, 0 changed, 0 destroyed.

Outputs:
ec2_public_ip = "13.232.45.67"
s3_bucket_name = "summitmedia-assets-20240415123456"
vpc_id = "vpc-0a1b2c3d4e5f"
```

### Asset API response
```json
{
  "id": 1,
  "title": "Hero Banner v3",
  "asset_type": "image",
  "file_path": "s3://summitmedia-assets/images/hero-banner-v3.png",
  "project": "Brand Refresh 2024",
  "file_size_mb": 4.2,
  "status": "active",
  "created_at": "2024-04-15 08:30:00"
}
```

---

## 10. Common Errors and Fixes

### Error 1: `Error acquiring the state lock`
**Symptom:** `terraform apply` fails with a lock error.
**Root Cause:** A previous Terraform run was interrupted and left the state file locked.
**Fix:**
```bash
terraform force-unlock <LOCK_ID>
# The LOCK_ID is shown in the error message
```

### Error 2: `InvalidClientTokenId` or `AuthFailure`
**Symptom:** Any Terraform command fails with AWS auth error.
**Root Cause:** AWS credentials are invalid or expired.
**Fix:**
```bash
aws configure  # Re-enter credentials
aws sts get-caller-identity  # Verify
```

### Error 3: EC2 app not accessible after `terraform apply`
**Symptom:** `curl http://<EC2_IP>/health` returns connection refused.
**Root Cause:** The `user_data` script is still running.
**Fix:** Wait 5 minutes. To check if user_data is still running:
```bash
ssh -i ~/.ssh/your-key.pem ubuntu@<EC2_IP>
sudo tail -f /var/log/cloud-init-output.log
# Wait until you see "app started successfully"
```

### Error 4: `Flask app fails to start — database error`
**Symptom:** `docker logs summitmedia_api` shows SQLite error.
**Root Cause:** The `/data` directory doesn't exist or has wrong permissions.
**Fix:**
```bash
# On the EC2 instance
docker compose -f /app/docker-compose.yml down -v
docker compose -f /app/docker-compose.yml up -d --build
```

### Error 5: `S3 bucket already exists`
**Symptom:** `terraform apply` fails with `BucketAlreadyExists`.
**Root Cause:** S3 bucket names are globally unique. Your chosen name is taken.
**Fix:** Add a random suffix to the bucket name in `variables.tf` or `main.tf`:
```hcl
resource "aws_s3_bucket" "assets" {
  bucket = "${var.project_name}-assets-${random_id.suffix.hex}"
}
```

---

## 11. Final Validation Checklist

- [ ] `terraform init` completes with no errors
- [ ] `terraform plan` shows 12 resources to create
- [ ] `terraform apply` completes successfully
- [ ] `terraform output ec2_public_ip` returns a valid IP
- [ ] `curl http://<EC2_IP>/health` returns `{"status":"ok"}`
- [ ] Browser opens the SummitMedia dashboard at `http://<EC2_IP>`
- [ ] Asset library shows 8 pre-seeded assets
- [ ] Can create a new asset via the "Upload Asset" modal
- [ ] Can filter assets by type
- [ ] `terraform state list` shows all 12 resources
- [ ] `aws s3 ls s3://<bucket-name>` works (even if empty)

---

## 12. Cleanup

```bash
# Destroy all AWS infrastructure (avoids billing)
cd infra/terraform
terraform destroy -var-file="terraform.tfvars"
# Type "yes" to confirm

# Verify everything is destroyed
terraform state list
# Should show empty or no output

# Remove local Docker resources
cd ../../app
docker compose down -v
```

> **Important:** Always run `terraform destroy` when you're done with the AWS resources. Forgetting to do this will incur charges on your AWS account.

---

© 2026 Greamio Technologies Private Limited. All rights reserved.
