# SummitMedia — AWS Architecture (Terraform)

```
                    Internet
                        │
                        ▼
              ┌─────────────────┐
              │ Internet Gateway │
              └────────┬────────┘
                       │
    ┌──────────────────┴──────────────────┐
    │ VPC 10.42.0.0/16                      │
    │  ┌─────────────┐  ┌─────────────┐    │
    │  │ public-1a   │  │ public-1b   │    │
    │  │ 10.42.1.0/24│  │ 10.42.2.0/24│    │
    │  └──────┬──────┘  └─────────────┘    │
    │         │                             │
    │         ▼                             │
    │  ┌──────────────────────────────┐     │
    │  │ EC2 (AL2023) + optional EIP   │     │
    │  │ SG: SSH from allowed_ssh_cidr │     │
    │  │ User-data: Docker enabled     │     │
    │  └──────────────────────────────┘     │
    └─────────────────────────────────────────┘
```

**Modules**: `vpc` (network), `security` (SG), `ec2` (compute + EIP).
