# Monitoring (AWS — optional extension)

- **CloudWatch:** default metrics for **EC2** (CPU, status checks), **EBS** volumes
- **SSM / CloudWatch Agent:** install on the EC2 instance for application logs (lab extension)
- **Config / GuardDuty:** enterprise security add-ons (not in base Terraform)

**Quick check:**

```bash
aws ec2 describe-instance-status --instance-ids <id>
```
