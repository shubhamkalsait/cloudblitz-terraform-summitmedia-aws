# SummitMedia Terraform — Troubleshooting

## Error: no matching AMI

**Fix**: Update `aws_ami` filter in `modules/ec2/main.tf` for your region.

## Terraform wants to change VPC CIDR

**Cause**: Changing `vpc_cidr` in-place is often blocked.

**Fix**: New VPC or `terraform destroy` (destructive in shared accounts).

## Cannot SSH to EC2

**Checks**: Security group `allowed_ssh_cidr` includes your current IP; instance is in public subnet; correct user `ec2-user`.

## EIP limit

**Fix**: Release unused EIPs in the account or set `create_eip = false`.
