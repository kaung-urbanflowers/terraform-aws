# magellan-terraform

Terraform configuration for provisioning AWS infrastructure in the `ap-southeast-7` (Bangkok) region.

## Resources

- **EC2 instance** (`aws_instance.web_server`) — Ubuntu 22.04 (Jammy) on the latest Canonical AMI.

## Files

| File | Purpose |
| --- | --- |
| [terraform.tf](terraform.tf) | Required providers and versions |
| [provider.tf](provider.tf) | AWS provider configuration |
| [variables.tf](variables.tf) | Input variables and defaults |
| [data.tf](data.tf) | Data sources (Ubuntu AMI lookup) |
| [main.tf](main.tf) | Resource definitions |

## Variables

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `region` | string | `ap-southeast-7` | AWS region |
| `vpc_id` | string | `value` | VPC ID |
| `instance_type` | string | `t3.micro` | EC2 instance type |
| `db_instance_type` | string | `t3.small` | RDS instance class |
| `db_volumne_size` | number | `20` | DB root volume size (GB) |
| `db_volumme_type` | string | `gp3` | DB root volume type |
| `key_name` | string | `rio` | EC2 key pair name |

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Requirements

- Terraform
- AWS provider `hashicorp/aws` 6.45.0
- AWS credentials configured (e.g. via `aws configure` or environment variables)
