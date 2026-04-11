# SummitMedia AWS Infrastructure + Asset Management Dashboard
**Powered by CloudBlitz**
**A Product of Greamio Technologies Private Limited**

---

## Project Overview

SummitMedia is a creative production company. This project provisions their AWS infrastructure using Terraform (VPC, EC2, Security Groups, S3, RDS) and deploys a full-stack **Media Asset Management Dashboard** on the provisioned EC2 instance. The web application is built with Python Flask (backend) and Bootstrap 5 HTML (frontend), using SQLite for local persistence.

## Technology Stack

| Layer | Technology |
|---|---|
| **Frontend** | HTML5 + Bootstrap 5 (CDN) + Vanilla JavaScript |
| **Backend** | Python 3.12 + Flask 3.0 + Gunicorn |
| **Database** | SQLite (file-based, no external server needed) |
| **Infrastructure** | AWS (VPC, EC2, S3, Security Groups) via Terraform |
| **IaC** | Terraform 1.7+ with modular structure |

## Full-Stack Architecture

```
Browser
   │
   ▼
┌─────────────────────────────────┐
│  Nginx (port 80)                │  ← AWS EC2 instance
│  Static: HTML/Bootstrap/JS      │
│  Proxy: /api/* → Gunicorn :5000 │
└────────────────┬────────────────┘
                 │
         ┌───────▼────────┐
         │  Flask + Python │
         │  Gunicorn 2 wkr │
         └───────┬─────────┘
                 │
         ┌───────▼────────┐
         │  SQLite file   │  /data/summitmedia.db
         │  (on EC2 EBS)  │
         └────────────────┘

Also provisioned:
 • S3 bucket for actual media asset file storage
 • RDS PostgreSQL (production upgrade path)
 • VPC with public/private subnets
```

## Application Features

**Asset Library**
- Browse, search, and filter all media assets by type (video/image/audio/document/graphic)
- Upload (register) new assets with file path (S3 URL), type, project, and size
- Edit asset metadata and archive assets

**Project Management**
- Create and manage production projects
- Filter assets by project name

**Dashboard**
- KPI cards: total assets, total projects, total storage consumed
- Asset breakdown by type with colour-coded badges

## Quick Start (Local with Docker)

```bash
cd terraform-summitmedia-aws/app
docker compose up -d --build
open http://localhost:8082
```

## Quick Start (Terraform — AWS EC2 Deployment)

```bash
cd terraform-summitmedia-aws/infra/terraform

# Configure your AWS credentials
aws configure

# Initialise Terraform
terraform init

# Review the plan
terraform plan -var-file="terraform.tfvars.example"

# Deploy infrastructure
terraform apply -var-file="terraform.tfvars.example"

# Get the EC2 public IP
terraform output ec2_public_ip
```

## Project Structure

```
terraform-summitmedia-aws/
├── app/
│   ├── frontend/
│   │   ├── index.html       # Bootstrap 5 SPA (dashboard, assets, projects)
│   │   └── app.js           # All frontend logic: CRUD, modal forms, toasts
│   ├── backend/
│   │   ├── app.py           # Flask routes (assets, projects, stats, health)
│   │   └── requirements.txt # Flask, Flask-CORS, gunicorn
│   ├── database/
│   │   ├── schema.sql       # SQLite tables: projects, assets
│   │   └── seed.sql         # 4 projects + 8 demo assets
│   ├── docker/
│   │   ├── Dockerfile.backend
│   │   ├── Dockerfile.frontend
│   │   └── nginx.conf
│   └── docker-compose.yml
├── infra/
│   └── terraform/
│       ├── main.tf          # Provider, VPC module, EC2, S3
│       ├── variables.tf
│       ├── outputs.tf
│       └── modules/         # vpc/, ec2/, s3/ submodules
└── scripts/
    └── deploy.sh            # Installs Docker + launches app on EC2
```

## Validation

```bash
# API health check
curl http://localhost:8082/health

# List assets
curl http://localhost:8082/api/assets | python3 -m json.tool | head -30

# Dashboard stats
curl http://localhost:8082/api/stats | python3 -m json.tool
```

## Cleanup

```bash
# Local Docker
docker compose -f app/docker-compose.yml down -v

# AWS Infrastructure
cd infra/terraform && terraform destroy
```

---

## License

This project is developed and owned by **CloudBlitz**, a product of **Greamio Technologies Private Limited**.
© 2026 Greamio Technologies Private Limited. All rights reserved.
