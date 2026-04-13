# PROJECT-INFORMATION.md — SummitMedia AWS Infrastructure
**Powered by CloudBlitz | Greamio Technologies Private Limited**

---

## 1. Client Overview

**Company:** SummitMedia Productions Ltd
**Industry:** Creative Production (Video, Photography, Brand Design)
**Size:** Small-to-mid — 35 employees, 3 studio locations
**Geography:** Toronto, Canada (client base across North America)
**Business Model:** Project-based B2B creative services — video production, brand campaigns, photography packages

---

## 2. Business Scenario — The Laptop Drive Era

SummitMedia's digital assets lived everywhere. Video files on Marcus the editor's laptop. Brand logos in Dropbox (someone's personal account). Client deliverables on a Synology NAS that the office manager, Sandra, managed with a Post-It note system on her monitor. In 2023, they produced 847 assets across 42 client projects. Locating a specific version of a video file typically took 12–20 minutes of Slack messages and folder archaeology.

Then came the Apex Gear product launch campaign. The client had paid $48,000 CAD for a 90-second brand video and a full social media asset pack. On delivery day, the lead editor, Jamie, accidentally overwrote the final master file with a rough cut. The original was on Marcus's laptop, which was off. Marcus was in Vancouver. The re-render took six hours. The client received their deliverables four hours late. They gave a 3-star review on Clutch.

The CEO, Priya Okonkwo, made one decision after that incident: *every asset goes to cloud storage, tracked in a system, versioned. No more laptop drives.*

---

## 3. Problem Statement

- **No centralised asset storage:** Assets were scattered across personal laptops, Dropbox, Google Drive, and a local NAS.
- **No access control:** Anyone with Dropbox credentials could delete files. No audit trail.
- **No project-to-asset linkage:** There was no way to query "show me all assets for the Nordic Foods project."
- **No scalability:** The NAS had 8 TB capacity and was at 78%. No expansion plan.
- **High AWS cost risk:** A previous developer had set up an S3 bucket without lifecycle policies. The company was paying for 2.3 TB of assets that were never accessed.

---

## 4. Why SummitMedia Came to CloudBlitz

Priya had spoken to an AWS reseller who proposed a $2,400/month managed service. CloudBlitz proposed building the infrastructure with Terraform so SummitMedia owned the code, the architecture, and the knowledge — and could maintain it independently after handover.

The combination of **Terraform IaC + a simple web dashboard** deployed on the same EC2 instance meant a total monthly AWS cost under $180.

---

## 5. Our Solution Approach

### Infrastructure (Terraform)
CloudBlitz built modular Terraform code that provisions:
- **VPC** with public and private subnets across two AZs
- **EC2 instance** (t3.small) in the public subnet with the web app deployed via `user_data` script
- **S3 bucket** for actual media file storage with versioning enabled and lifecycle rules to move assets older than 90 days to S3-IA
- **Security Groups** that allow only HTTP (80), HTTPS (443), and SSH (22) from specified IP ranges

### Application (Flask + SQLite)
The asset management dashboard is a lightweight Flask app that tracks asset metadata (name, type, S3 path, project, size) in a SQLite database on the EC2 instance's EBS volume. It is intentionally simple — the real storage is S3; the Flask app is just the index.

### Why SQLite?
For a 35-person company with 847 assets, SQLite is more than sufficient. There is no concurrent write load that would stress SQLite's single-writer model. If SummitMedia grows to 200+ employees, the migration path to RDS PostgreSQL is straightforward (Terraform already provisions the RDS module, commented out).

---

## 6. Proposed Architecture

```
          Internet
             │
    ┌────────▼──────────────────────────────┐
    │           AWS VPC                     │
    │   CIDR: 10.0.0.0/16                   │
    │                                       │
    │  ┌─────────────────────────────────┐  │
    │  │    Public Subnet (10.0.1.0/24)  │  │
    │  │                                 │  │
    │  │    EC2 t3.small                 │  │
    │  │    ├── Nginx (port 80)          │  │
    │  │    ├── Flask/Gunicorn (:5000)   │  │
    │  │    └── SQLite (/data/*.db)      │  │
    │  └─────────────────────────────────┘  │
    │                                       │
    │  S3 Bucket: summitmedia-assets-[id]   │
    │  (private, versioning ON)             │
    └───────────────────────────────────────┘
```

---

## 7. Project Execution Flow

**Week 1:** Terraform VPC + Security Group, EC2 provisioning with `user_data` (installs Docker/Nginx/Gunicorn)
**Week 2:** Flask API development (assets CRUD, projects, stats), SQLite schema
**Week 3:** Bootstrap frontend (dashboard, asset library, project manager), full integration
**Week 4:** S3 integration for file upload path storage, Terraform S3 module, lifecycle policies
**Week 5:** Testing on AWS, deploy script finalisation, documentation, handover

---

## 8. Team Structure

| Role | Person | Responsibility |
|---|---|---|
| Project Manager | Sneha Patel | Timeline, client communication |
| DevOps Engineer | Raj Malhotra | Terraform, EC2, S3, deployment automation |
| Backend Developer | Nisha Verma | Flask API, SQLite schema |
| Frontend Developer | Aditya Kumar | Bootstrap dashboard, JavaScript |

---

## 9. Meetings Structure

### Daily Standup (9:30 AM, 15 min) — remote via Google Meet
- Yesterday / Today / Blockers

### Weekly Client Check-in (Thursday, 30 min) with Priya Okonkwo
- Progress demo, requirement clarifications

### Retrospective (Friday, 20 min)
- Process improvements, blockers resolved

---

## 10. Simulated Ticketing System

**TICKET-301** — Terraform VPC with public/private subnets and Internet Gateway | Priority: Critical | Done
**TICKET-302** — EC2 `user_data` script: install Docker, Nginx, deploy Flask app | Priority: Critical | Done
**TICKET-303** — S3 bucket with versioning + lifecycle policy (90-day IA transition) | Priority: High | Done
**TICKET-304** — Flask API: assets CRUD (list, create, update, delete) + search/filter | Priority: High | Done
**TICKET-305** — Bootstrap frontend: dashboard stats, asset library table, modal forms | Priority: High | Done
**TICKET-306** — SQLite auto-initialisation with schema + seed on first boot | Priority: Medium | Done
**TICKET-307** — Terraform outputs: EC2 IP, S3 bucket name, for post-deploy validation | Priority: Medium | Done

---

## 11. Day-to-Day Activities (Student Simulation)

You are Raj Malhotra, the DevOps Engineer. Your day:

**Morning:** `terraform plan` before any infrastructure change. Even small changes (adding a security group rule) get planned first. You once skipped this and accidentally destroyed an EC2 instance that had three days of manually configured state. Never again.

**Midday:** Nisha has updated the Flask API to add an asset archive feature. You update the EC2 `user_data` script and test on a temporary EC2 instance. Once validated, you update the main Terraform config. You check `terraform state list` to confirm the EC2 resource shows the new configuration.

**Afternoon:** The S3 bucket lifecycle policy isn't applying correctly. You check the `aws s3api get-bucket-lifecycle-configuration` output against what Terraform shows in `terraform show`. There's a mismatch — Terraform applied an older version because `terraform apply` was run with `-auto-approve` without a fresh `plan`. Lesson: always `plan` first.

---

## 12. Delivery Timeline

| Week | Activity |
|---|---|
| Week 1–2 | Terraform infrastructure, EC2 setup, S3 bucket |
| Week 3–4 | Flask app + Bootstrap frontend, full integration |
| Week 5 | AWS deployment, testing, documentation, handover |

---

## 13. Cost Estimation

| Item | Cost |
|---|---|
| DevOps Engineer (5 weeks) | ₹1,75,000 |
| Backend Developer (3 weeks) | ₹90,000 |
| Frontend Developer (2 weeks) | ₹60,000 |
| Project Manager (5 weeks, part-time) | ₹50,000 |
| **Total Project Cost** | **₹3,75,000 (~$4,400 USD)** |
| Monthly AWS (EC2 t3.small + S3 + misc) | ~$95/month |

---

## 14. Outcomes and Business Impact

- **100% of assets now tracked** with S3 path, project, type, and size metadata
- **Search time** reduced from 12–20 minutes to under 10 seconds
- **Accidental overwrite prevention** via S3 versioning (all previous versions retrievable)
- **Infrastructure is reproducible** — any developer can `terraform apply` and get identical infrastructure
- Priya confirmed: *"For the first time, I can actually see what we have."*

---

## 15. How This Project Runs in a Real Company

In a real production scenario:
- **Terraform state** is stored in an S3 backend with DynamoDB locking (prevents concurrent applies)
- **CI/CD:** A GitHub Actions pipeline runs `terraform plan` on every PR and `terraform apply` after merge to main
- **Secrets:** AWS credentials never appear in code — they're injected via AWS IAM instance roles or GitHub OIDC
- **Backup:** The SQLite file is backed up daily to S3 via a cron job on the EC2 instance

---

## 16. Key Learning for Students

- **Terraform modular structure** — reusable VPC, EC2, S3 modules
- **`terraform plan` discipline** — always plan before apply
- **EC2 `user_data`** — bootstrapping applications at launch
- **S3 lifecycle policies** — cost optimisation at the infrastructure level
- **Flask as a production-viable lightweight API** — not just for prototypes
- **SQLite decision-making** — understanding when a file-based DB is the correct choice vs RDS

Maps to: **Infrastructure Engineer, Cloud Engineer, DevOps Engineer** roles at small and mid-sized companies where Terraform is the primary IaC tool.

---

© 2026 Greamio Technologies Private Limited. All rights reserved.
