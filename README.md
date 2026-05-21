# magellan-terraform

Terraform configuration for provisioning AWS infrastructure in the `ap-southeast-7` (Bangkok) region.

## Resources

- **Default VPC** (`data.aws_vpc.default`) — uses the account's default VPC and its subnets.
- **Plain EC2** (`aws_instance.ec2`) — Ubuntu 22.04, provisioned with nginx, nvm + Node.js (LTS), and pm2 via user_data. Open ports: 22 (SSH), 80 (HTTP), 443 (HTTPS).
- **PostgreSQL EC2** (`aws_instance.postgres`) — Ubuntu 22.04, provisioned with PostgreSQL via user_data. A database and user are created automatically. Open ports: 22 (SSH), 5432 (PostgreSQL).
- **Elastic IPs** — one for each EC2 instance.
- **Security groups** — separate SGs for each EC2, with rules defined as `aws_vpc_security_group_ingress_rule` / `aws_vpc_security_group_egress_rule` resources (recommended style for AWS provider v5+).

## Files

| File | Purpose |
| --- | --- |
| [terraform.tf](terraform.tf) | Required providers and versions |
| [provider.tf](provider.tf) | AWS provider configuration |
| [variables.tf](variables.tf) | Input variables and defaults |
| [data.tf](data.tf) | Data sources (Ubuntu AMI, default VPC, subnets) |
| [main.tf](main.tf) | Security groups, EC2 instances, EIPs, outputs |

## Variables

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `region` | string | `ap-southeast-7` | AWS region |
| `project_name` | string | `magellan` | Project name used to tag resources |
| `instance_type` | string | `t3.micro` | Plain EC2 instance type |
| `db_instance_type` | string | `t3.small` | DB EC2 instance type |
| `db_volumne_size` | number | `30` | DB root volume size (GB) |
| `db_volumme_type` | string | `gp3` | DB root volume type |
| `key_name` | string | `rio` | EC2 key pair name |
| `allowed_ssh_ip` | string | — | CIDR allowed for SSH (e.g. `1.2.3.4/32`) — **required** |
| `allowed_postgres_ip` | string | — | CIDR allowed to connect to PostgreSQL — **required** |
| `db_name` | string | `myapp` | PostgreSQL database name |
| `db_user` | string | `myuser` | PostgreSQL user |
| `db_password` | string (sensitive) | — | PostgreSQL user password — **required** |

## Outputs

| Name | Description |
| --- | --- |
| `ec2_public_ip` | Elastic IP of the plain EC2 |
| `postgres_public_ip` | Elastic IP of the PostgreSQL EC2 |
| `postgres_connection` | Full `postgresql://` connection string (sensitive) |

## Usage

Create a `terraform.tfvars` file with the required values:

```hcl
allowed_ssh_ip      = "1.2.3.4/32"
allowed_postgres_ip = "1.2.3.4/32"
db_password         = "StrongPassword123!"
```

Then run:

```bash
terraform init
terraform plan
terraform apply
```

To retrieve the PostgreSQL connection string:

```bash
terraform output -raw postgres_connection
```

## Requirements

- Terraform
- AWS provider `hashicorp/aws` 6.45.0
- AWS credentials configured (e.g. via `aws configure` or environment variables)
- An existing EC2 key pair matching `key_name` in the target region
