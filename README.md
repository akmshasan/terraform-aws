# Terraform AWS Infrastructure

Multi-environment AWS infrastructure managed with Terraform, featuring modular design, high availability, and automated deployment workflows.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Modules](#modules)
- [Environments](#environments)
- [Usage](#usage)
- [Makefile Targets](#makefile-targets)
- [CI/CD](#cicd)
- [SSH Access](#ssh-access)
- [Contributing](#contributing)

## 🎯 Overview

This project implements a production-ready AWS infrastructure with:

- **Multi-Environment Support**: Separate configurations for dev, prod, and qa
- **High Availability**: Resources distributed across 4 availability zones (us-west-2a/b/c/d)
- **Modular Design**: Reusable Terraform modules with `for_each` meta-arguments
- **Bastion Host**: Secure SSH access via NLB-fronted Auto Scaling Group
- **Multi-Distribution Support**: Amazon Linux 2023, Ubuntu 22.04, RHEL 9, Debian 12, Windows Server 2022
- **Automated CI/CD**: GitHub Actions workflow for dev environment
- **IAM Management**: Role-based access control with instance profiles

## 🏗️ Architecture

### Network Layout

- **VPC**: 10.0.0.0/16 CIDR block with DNS support
- **Subnets** (4 tiers across 4 AZs):
  - **Public** (10.0.20.0/22 - 10.0.32.0/22): Internet-facing resources
  - **Private** (10.0.40.0/22 - 10.0.52.0/22): Application servers
  - **RDS** (10.0.60.0/22 - 10.0.72.0/22): Database tier
  - **K8s Workers** (10.0.0.0/22 - 10.0.12.0/22): Kubernetes nodes

### Bastion Infrastructure

- **Auto Scaling Group**: 4 instances (1 per AZ) for high availability
- **Network Load Balancer**: TCP/22 load balancing across all AZs
- **Security**: SSH access with public key authentication
- **Auto-Naming**: Instances tagged as `bastion-2a`, `bastion-2b`, `bastion-2c`, `bastion-2d`

### Components

```
├── VPC (10.0.0.0/16)
│   ├── Internet Gateway
│   ├── NAT Gateways (4 - one per AZ)
│   ├── Public Subnets (4 AZs)
│   ├── Private Subnets (4 AZs)
│   ├── RDS Subnets (4 AZs)
│   └── K8s Worker Subnets (4 AZs)
│
├── Bastion Hosts
│   ├── Launch Template (Amazon Linux 2023)
│   ├── Auto Scaling Group (min: 4, max: 8, desired: 4)
│   ├── Network Load Balancer (cross-zone enabled)
│   ├── Security Group (SSH from 0.0.0.0/0)
│   └── IAM Instance Profile (EC2 tagging permissions)
│
└── Route Tables
    ├── Public RT (routes to IGW)
    ├── Private RTs (4 - route to NAT GW per AZ)
    ├── RDS RTs (4 - route to NAT GW per AZ)
    └── K8s Worker RTs (4 - route to NAT GW per AZ)
```

## 📦 Prerequisites

- **Terraform**: >= 1.0
- **AWS CLI**: v2.x configured with credentials
- **AWS Account**: With appropriate permissions
- **Make**: For using Makefile targets
- **SSH Key**: For bastion access

### AWS Credentials Setup

```bash
# Configure AWS credentials
aws configure --profile default

# Or use credentials file
cat ~/.aws/credentials
[default]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
```

### S3 Backend

Create the S3 bucket for Terraform state:

```bash
aws s3 mb s3://terraform-state-shafiul --region us-west-2
aws s3api put-bucket-versioning \
  --bucket terraform-state-shafiul \
  --versioning-configuration Status=Enabled
```

## 🚀 Getting Started

### 1. Clone Repository

```bash
git clone https://github.com/akmshasan/terraform-aws.git
cd terraform-aws
```

### 2. Configure SSH Keys

Edit `dev/variables.tf` and add your SSH public key:

```hcl
variable "user_keys" {
  default = {
    "yourname" = "ssh-rsa AAAAB3NzaC... you@example.com"
  }
}

variable "server_access" {
  default = {
    "bastion" = ["yourname"]
  }
}
```

### 3. Initialize Terraform

```bash
make dev-init
```

### 4. Plan and Apply

```bash
# Review changes
make dev-plan

# Apply infrastructure
make dev
```

## 📁 Project Structure

```
.
├── dev/                         # Development environment
│   ├── network.tf               # VPC, subnets, route tables
│   ├── ec2-bastion.tf           # Bastion host infrastructure
│   ├── alb-example.tf           # ALB configuration examples (commented)
│   ├── alb-external-examples.tf # External ALB patterns
│   ├── alb-internal-examples.tf # Internal ALB patterns
│   ├── iam-profiles-example.tf  # IAM instance profile examples
│   ├── ec2-windows-example.tf   # Windows instance examples
│   ├── variables.tf             # Input variables
│   ├── locals.tf                # Local values and computed data
│   ├── outputs.tf               # Output values
│   ├── user-data.sh             # Linux user-data script
│   ├── user-data-web.sh         # Web server user-data script
│   └── user-data-windows.ps1    # Windows user-data script
│
├── prod/                         # Production environment
├── qa/                           # QA environment
│
├── modules/                     # Reusable Terraform modules
│   ├── vpc/                     # VPC module
│   ├── subnets/                 # Subnet creation with for_each
│   ├── igw/                     # Internet Gateway
│   ├── natgw/                   # NAT Gateway per AZ
│   ├── public_route_table/      # Public routing
│   ├── private_route_table/     # Private routing per AZ
│   ├── rt_association/          # Route table associations
│   ├── rt_association_az/       # AZ-specific associations
│   ├── security_group/          # Security groups with for_each rules
│   ├── launch_template/         # EC2 launch templates
│   ├── asg/                     # Auto Scaling Groups
│   ├── nlb/                     # Network Load Balancers
│   ├── alb/                     # Application Load Balancers
│   ├── ec2/                     # EC2 instances with for_each
│   └── iam_instance_profile/    # IAM roles and instance profiles
│
├── .github/workflows/
│   └── dev-ci.yml               # GitHub Actions CI/CD for dev
│
├── Makefile                      # Automation targets
├── provider.tf                   # AWS provider configuration
├── backend.tf                    # S3 backend (per environment)
├── .gitignore                    # Git ignore patterns
└── README.md                     # This file
```

## 🧩 Modules

### Core Network Modules

- **vpc**: VPC creation with DNS support
- **subnets**: Multi-AZ subnet creation with `for_each`
- **igw**: Internet Gateway attachment
- **natgw**: NAT Gateway deployment per AZ
- **public_route_table**: Public subnet routing
- **private_route_table**: Private subnet routing per AZ
- **rt_association**: Route table to subnet associations

### Compute Modules

- **launch_template**: EC2 launch templates with user-data support
- **asg**: Auto Scaling Groups with health checks
- **ec2**: Generic EC2 instance module with `for_each`

### Load Balancer Modules

- **nlb**: Network Load Balancer (Layer 4, TCP/UDP)
- **alb**: Application Load Balancer (Layer 7, HTTP/HTTPS)

### Security & IAM Modules

- **security_group**: Security groups with `for_each` for rules
- **iam_instance_profile**: IAM roles and instance profiles with `for_each` policies

## 🌍 Environments

### Development (dev)

- **Purpose**: Development and testing
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/env/dev/terraform.tfstate
- **CI/CD**: Automated via GitHub Actions on `dev` branch

### Production (prod)

- **Purpose**: Production workloads
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/env/prod/terraform.tfstate

### QA (qa)

- **Purpose**: Quality assurance and staging
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/env/qa/terraform.tfstate

## 💻 Usage

### Makefile Targets

```bash
# Development Environment
make dev-init      # Initialize Terraform for dev
make dev-fmt       # Format Terraform files
make dev-validate  # Validate Terraform configuration
make dev-plan      # Show execution plan
make dev           # Apply changes (requires confirmation)
make dev-destroy   # Destroy all resources

# Destroy Specific Module
make dev-destroy-module MODULE=bastion_asg

# Production Environment
make prod-init
make prod-plan
make prod
make prod-destroy

# QA Environment
make qa-init
make qa-plan
make qa
make qa-destroy

# General
make fmt          # Format all Terraform files
make validate     # Validate all configurations
```

### Manual Terraform Commands

```bash
cd dev

# Initialize
terraform init

# Plan
terraform plan

# Apply
terraform apply

# Destroy specific resource
terraform destroy -target=module.bastion_asg

# Output values
terraform output bastion_nlb_dns
```

## 🔄 CI/CD

GitHub Actions workflow automatically runs on `dev` branch:

```yaml
Triggers:
  - Push to dev branch
  - Pull requests to dev branch

Jobs:
  - terraform-fmt: Format validation
  - terraform-validate: Configuration validation
  - terraform-plan: Show planned changes
```

### Workflow File

Located at `.github/workflows/dev-ci.yml`

### Required Secrets

Configure in GitHub repository settings:

- `AWS_ACCESS_KEY_ID`: AWS access key
- `AWS_SECRET_ACCESS_KEY`: AWS secret key

## 🔐 SSH Access

### Connect to Bastion

```bash
# Get NLB DNS name
cd dev
terraform output bastion_nlb_dns

# Connect via SSH
ssh ec2-user@<bastion-nlb-dns>

# Or use the connection command output
terraform output bastion_connection_command
```

### Multi-User Access

Users are defined in `dev/variables.tf`:

```hcl
variable "user_keys" {
  default = {
    "alice"   = "ssh-rsa AAAAB3... alice@example.com"
    "bob"     = "ssh-rsa AAAAB3... bob@example.com"
    "charlie" = "ssh-rsa AAAAB3... charlie@example.com"
  }
}

variable "server_access" {
  default = {
    "bastion"    = ["alice", "bob", "charlie"]
    "web-server" = ["alice", "bob"]
    "db-server"  = ["alice"]
  }
}
```

### Supported OS Distributions

The user-data scripts auto-detect the correct default user:

- **Amazon Linux 2023**: `ec2-user`
- **Ubuntu 22.04**: `ubuntu`
- **Debian 12**: `admin`
- **RHEL 9**: `ec2-user`
- **Windows Server 2022**: `Administrator`

## 📊 Outputs

### Bastion Outputs

```bash
terraform output bastion_nlb_dns               # NLB DNS name
terraform output bastion_connection_command    # SSH connection command
terraform output bastion_asg_name              # Auto Scaling Group name
```

## 🎨 AMI Configurations

Supports multiple Linux distributions and architectures:

```hcl
ami_configs = {
  amazon_linux_2023_x86  # Default for bastion
  amazon_linux_2023_arm
  ubuntu_22_04_x86
  ubuntu_22_04_arm
  rhel_9_x86
  debian_12_x86
  windows_2022_x86
}
```

## 🛡️ Security Best Practices

- ✅ **IMDSv2 Required**: Launch templates enforce metadata v2
- ✅ **EBS Encryption**: All volumes encrypted by default
- ✅ **VPC Flow Logs**: Can be enabled via variables
- ✅ **Security Groups**: Principle of least privilege
- ✅ **IAM Roles**: Instance profiles with minimal permissions
- ✅ **State Encryption**: S3 backend with versioning enabled
- ✅ **SSH Keys**: Public key authentication only

## 🔧 Customization

### Add New Environment

1. Create new directory: `mkdir newenv`
2. Copy files from `dev/`: `cp dev/*.tf newenv/`
3. Update `backend.tf` with new state key
4. Add Makefile targets for `newenv`

### Add New Module

1. Create module directory: `mkdir modules/my_module`
2. Add `main.tf`, `variables.tf`, `outputs.tf`
3. Use `for_each` for resource iteration
4. Reference in environment configuration

### Customize Networking

Edit `dev/locals.tf`:

```hcl
locals {
  subnets = {
    my_new_tier = {
      cidrs = {
        us-west-2a = "10.0.80.0/22"
        # ... other AZs
      }
      map_public_ip_on_launch = false
    }
  }
}
```

## 📝 Troubleshooting

### Common Issues

**Issue**: Terraform state locked

```bash
# Force unlock (use with caution)
cd dev
terraform force-unlock <LOCK_ID>
```

**Issue**: Module not found

```bash
# Reinitialize
make dev-init
```

**Issue**: AMI not found

```bash
# Check AMI owner IDs in variables.tf
# Verify region availability
```

**Issue**: Instance tagging fails

```bash
# Check IAM permissions on instance profile
# Review CloudWatch logs or SSH to instance:
sudo journalctl -u cloud-final
```

### Debug Mode

```bash
export TF_LOG=DEBUG
make dev-plan
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Commit changes: `git commit -am 'Add new feature'`
4. Push to branch: `git push origin feature/my-feature`
5. Open a Pull Request

### Code Standards

- Use `terraform fmt` before committing
- Run `terraform validate` to check syntax
- Follow module naming conventions
- Document variables and outputs
- Use `for_each` instead of `count`

## 📄 License

This project is licensed under the MIT License.

## 👤 Author

**A K M Shafiul Hasan**

- GitHub: [@akmshasan](https://github.com/akmshasan)

## 🙏 Acknowledgments

- HashiCorp Terraform Documentation
- AWS Well-Architected Framework
- Terraform AWS Provider

---

**Note**: This is a reference architecture. Adjust security groups, CIDR blocks, and IAM permissions according to your security requirements before deploying to production.
