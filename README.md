# Terraform AWS Infrastructure

Multi-environment AWS infrastructure managed with Terraform, featuring modular design, high availability, and automated deployment workflows.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [AWS Landing Zone](#aws-landing-zone)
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
- **AWS Landing Zone**: Enterprise multi-account foundation with Organizations, SCPs, and centralized security
- **High Availability**: Resources distributed across 4 availability zones (us-west-2a/b/c/d)
- **Modular Design**: Reusable Terraform modules with `for_each` meta-arguments
- **Bastion Host**: Secure SSH access via NLB-fronted Auto Scaling Group
- **Multi-Distribution Support**: Amazon Linux 2023, Ubuntu 22.04, RHEL 9, Debian 12, Windows Server 2022
- **Automated CI/CD**: GitHub Actions workflows for all environments
- **IAM Management**: Role-based access control with instance profiles
- **Security Services**: CloudTrail, GuardDuty, AWS Config, Security Hub integration
- **Network Foundation**: Transit Gateway for multi-account VPC connectivity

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

## 🏢 AWS Landing Zone

Enterprise-grade AWS multi-account foundation with centralized security, logging, and governance.

### Overview

The AWS Landing Zone provides organizational structure, security baseline, and network foundation for managing multiple AWS accounts. This implementation follows AWS best practices for account isolation, security controls, and centralized monitoring.

**Key Features:**

- 🏗️ **AWS Organizations**: Multi-account structure with 4 Organizational Units
- 🔐 **Security Services**: CloudTrail, GuardDuty, AWS Config, Security Hub
- 📊 **Centralized Logging**: S3-based log aggregation with lifecycle management
- 🚫 **Service Control Policies**: Region restrictions, MFA enforcement, security protections
- 🌐 **Network Foundation**: Transit Gateway for multi-account VPC connectivity
- 💰 **Cost Optimized**: Flexible deployment tiers from $2-7/month to $50-80/month

### Architecture

```
AWS Organization (Management Account)
│
├── Security OU
│   ├── security-account (Delegated admin for Security Hub)
│   └── logging-account (Centralized CloudTrail, Config, VPC Flow Logs)
│
├── Infrastructure OU
│   └── network-account (Transit Gateway, Route 53 private zones)
│
├── Workloads OU
│   ├── dev-account
│   ├── qa-account
│   └── prod-account
│
└── Suspended OU (For decommissioned accounts)
```

### Modular Structure

```
landing-zone/
├── main.tf                      # Orchestration of all modules
├── variables.tf                 # Configuration inputs with cost controls
├── outputs.tf                   # Landing zone resource IDs
├── backend.tf                   # S3 state backend
├── provider.tf                  # AWS provider configuration
│
└── modules/
    ├── organization/            # AWS Organizations + OUs
    ├── member-account/          # Reusable account creation
    ├── scp/                     # Service Control Policies
    ├── centralized-logging/     # S3 bucket with lifecycle
    ├── security-services/       # CloudTrail, GuardDuty, Config, SecurityHub
    └── transit-gateway/         # Multi-account networking
```

### Member Accounts

| Account | Email | Purpose | OU |
|---------|-------|---------|-----|
| **dev** | <akmshasan+aws-dev@yahoo.com> | Development workloads | Workloads |
| **qa** | <akmshasan+aws-qa@yahoo.com> | Quality assurance | Workloads |
| **prod** | <akmshasan+aws-prod@yahoo.com> | Production workloads | Workloads |
| **security** | <akmshasan+aws-security@yahoo.com> | Security Hub admin | Security |
| **logging** | <akmshasan+aws-logging@yahoo.com> | Log archive storage | Security |
| **network** | <akmshasan+aws-network@yahoo.com> | Transit Gateway, DNS | Infrastructure |

### Service Control Policies

1. **Region Restriction** (`deny_regions`)
   - Enforces operations in us-west-2 and us-east-1 only
   - Prevents resource creation in unauthorized regions
   - Applied to: All member accounts

2. **MFA Enforcement** (`require_mfa`)
   - Requires Multi-Factor Authentication for console access
   - Blocks API calls without MFA token
   - Applied to: All member accounts

3. **Security Service Protection** (`protect_security`)
   - Prevents disabling CloudTrail, GuardDuty, Config, Security Hub
   - Blocks security service deletion or modification
   - Applied to: All member accounts

4. **Root Account Restrictions** (`deny_root`)
   - Denies all actions when authenticated as root user
   - Enforces use of IAM users/roles
   - Applied to: All member accounts

### Security Services

#### CloudTrail (Organization Trail)

- **Purpose**: Audit logging for all accounts
- **Scope**: Organization-wide, auto-enabled for new accounts
- **Features**: Data events (S3/Lambda), CloudWatch insights
- **Storage**: Centralized S3 bucket in logging account
- **Cost**: ~$2-5/month (management events) + data events

#### GuardDuty

- **Purpose**: Threat detection across all accounts
- **Auto-Enable**: New accounts automatically protected
- **Delegated Admin**: Security account manages findings
- **Features**: S3 protection, Kubernetes audit logs, Malware protection
- **Cost**: ~$5-15/month (30-day free trial available)
- **Default**: Disabled (set `enable_guardduty = true` to activate)

#### AWS Config

- **Purpose**: Resource compliance and configuration tracking
- **Scope**: Management account recording
- **Storage**: Logs sent to centralized S3 bucket
- **Features**: Configuration snapshots, compliance rules
- **Cost**: ~$2-5/month
- **Default**: Disabled (set `enable_config = true` to activate)

#### Security Hub

- **Purpose**: Centralized security findings aggregation
- **Standards**: CIS AWS Foundations, AWS Foundational Security Best Practices
- **Delegated Admin**: Security account consolidates findings
- **Integration**: GuardDuty, Config, IAM Access Analyzer
- **Cost**: ~$1-3/month (10,000 checks free tier)
- **Default**: Disabled (set `enable_security_hub = true` to activate)

### Network Foundation

#### Transit Gateway

- **Purpose**: Multi-account VPC connectivity hub
- **ASN**: 64512 (BGP autonomous system)
- **Features**: Auto-accept attachments, DNS support, default route table
- **Sharing**: AWS RAM shares to all member accounts
- **Cost**: **$36/month** (hourly charge) + data transfer
- **Default**: Disabled (set `enable_transit_gateway = true` to activate)

#### Route 53 Private Zone

- **Domain**: internal.example.com
- **Purpose**: Cross-account DNS resolution
- **Sharing**: Associated with Transit Gateway
- **Cost**: ~$0.50/month per hosted zone

### Centralized Logging

**S3 Bucket**: `landing-zone-logs-<org-id>`

- **Lifecycle Policies**:
  - 30 days → Standard-IA
  - 90 days → Glacier Flexible Retrieval
  - 180 days → Glacier Deep Archive
  - Retention: 90 days (configurable)

- **Features**:
  - Versioning enabled
  - Server-side encryption (AES256)
  - Public access blocked
  - Prevent destroy lifecycle protection

- **Log Types**:
  - CloudTrail organization trail
  - AWS Config configuration snapshots
  - VPC Flow Logs (future integration)
  - S3 access logs

### Cost Tiers

#### Minimal Tier ($2-7/month)

```hcl
enable_cloudtrail       = true   # Required for compliance
enable_guardduty        = false
enable_config           = false
enable_security_hub     = false
enable_transit_gateway  = false
```

**Includes**: CloudTrail organization trail, S3 storage, basic logging

#### Security Baseline ($10-25/month)

```hcl
enable_cloudtrail       = true
enable_guardduty        = true   # 30-day free trial
enable_config           = true
enable_security_hub     = true
enable_transit_gateway  = false
```

**Includes**: Full security monitoring, compliance tracking, threat detection

#### Full Deployment ($50-80/month)

```hcl
enable_cloudtrail       = true
enable_guardduty        = true
enable_config           = true
enable_security_hub     = true
enable_transit_gateway  = true   # +$36/month
```

**Includes**: Complete landing zone with multi-account networking

### Prerequisites

#### IAM Permissions

The `terraform-sa` IAM user requires these managed policies:

```bash
# Attach required policies
aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/AWSOrganizationsFullAccess

aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/AmazonGuardDutyFullAccess

aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/AWSSecurityHubFullAccess

aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/AWSCloudTrail_FullAccess

aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/AWSConfigRole

aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/AWSResourceAccessManagerFullAccess

aws iam attach-user-policy --user-name terraform-sa \
  --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
```

#### Email Configuration

Update `landing-zone/variables.tf` with your email addresses:

```hcl
variable "member_accounts" {
  default = {
    dev = {
      email = "your-email+aws-dev@example.com"
      ou    = "Workloads"
    }
    # ... other accounts
  }
}
```

**Note**: Use email aliases (e.g., `+aws-dev`) to manage multiple accounts with one inbox.

### Deployment

#### 1. Initialize Landing Zone

```bash
make landing-zone-init
```

#### 2. Customize Configuration

Create `landing-zone/terraform.tfvars` to enable/disable services:

```hcl
# Minimal deployment (recommended for initial testing)
enable_cloudtrail       = false  # Enable when ready (~$2-5/month)
enable_guardduty        = false  # Enable for threat detection (~$5-15/month, 30-day free trial)
enable_config           = false  # Enable for compliance tracking (~$2-5/month)
enable_security_hub     = false  # Enable for security findings (~$1-3/month)
enable_transit_gateway  = false  # Enable for multi-account networking ($36/month)
```

#### 3. Plan and Apply

```bash
# Review changes
make landing-zone-plan

# Deploy landing zone
make landing-zone-apply

# Or use the combined workflow
make landing-zone
```

**Note**: On first deployment, you may need a two-stage apply if security services are enabled, as account IDs are needed for delegated admin configuration.

#### 4. Verify Deployment

```bash
# List all landing zone resources
make landing-zone-list

# Check member account IDs
cd landing-zone && terraform output member_accounts

# Verify organizational units
cd landing-zone && terraform output organizational_units

# Check organization structure via AWS CLI
aws organizations list-accounts

# List applied SCPs
aws organizations list-policies --filter SERVICE_CONTROL_POLICY
```

### Accessing Member Accounts

Each member account has `OrganizationAccountAccessRole` with full administrative access from the management account.

**Account IDs** (as deployed):

- dev: `510144816849`
- qa: `736578948113`
- prod: `861480959344`
- security: `353235763037`
- logging: `767000629190`
- network: `137924572014`

**To assume a role manually:**

```bash
# Assume role in dev account
aws sts assume-role \
  --role-arn arn:aws:iam::510144816849:role/OrganizationAccountAccessRole \
  --role-session-name dev-session

# Use the returned credentials in your AWS CLI/SDK
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_SESSION_TOKEN=...
```

**For Terraform** (automatic cross-account deployment):

The dev/prod/qa environments are configured to automatically assume roles in their respective accounts using remote state data sources. No manual role switching required!

### CI/CD Workflow

GitHub Actions workflow: `.github/workflows/landing-zone-ci.yml`

**Triggers:**

- Push to `main` branch (landing-zone/** paths)
- Pull requests to `main` branch
- Manual workflow dispatch

**Jobs:**

- terraform-validate: Validate configuration
- terraform-plan: Show planned changes
- deploy: Apply changes (manual approval required)

**Environment Protection**: Deployment requires manual approval for production safety.

**Branch Strategy**: Landing zone changes deploy from `main` branch only. Use feature branches and PRs for changes.

### Integration with Existing Environments

#### Cross-Account Deployment Configuration

Dev, prod, and qa environments are configured to deploy into the **management account** by default. Cross-account deployment to dedicated member accounts is available but requires account activation.

**Current Configuration** (default):

```hcl
# dev/provider.tf
data "terraform_remote_state" "landing_zone" {
  backend = "s3"
  config = {
    bucket = "terraform-state-shafiul"
    key    = "landing-zone/terraform.tfstate"
    region = "us-west-2"
  }
}

# Deploy resources in the management account (temporarily)
# TODO: Activate dev member account and uncomment assume_role below for multi-account isolation
provider "aws" {
  region = "us-west-2"

  # Uncomment after activating dev account (510144816849):
  # assume_role {
  #   role_arn = "arn:aws:iam::${data.terraform_remote_state.landing_zone.outputs.member_accounts["dev"]}:role/OrganizationAccountAccessRole"
  # }
}
```

**What this means:**

- `make dev-plan` deploys resources in the **management account** (499618069435)
- `make prod-apply` deploys resources in the **management account** (499618069435)
- `make qa-apply` deploys resources in the **management account** (499618069435)
- Resources work immediately without additional setup
- No hardcoded account IDs - dynamically fetched from landing zone state

**To enable true multi-account isolation:**

1. Activate EC2 service in each member account (one-time setup):
   - Sign in to AWS Console
   - Switch to dev/prod/qa account via role: `OrganizationAccountAccessRole`
   - Navigate to EC2 dashboard: <https://console.aws.amazon.com/ec2>
   - Click "Get Started" or access any EC2 feature to activate the service

2. Uncomment the `assume_role` block in `dev/provider.tf`, `prod/provider.tf`, `qa/provider.tf`

3. Re-initialize Terraform:

   ```bash
   cd dev && terraform init -reconfigure
   cd ../prod && terraform init -reconfigure
   cd ../qa && terraform init -reconfigure
   ```

4. Deploy to isolated accounts:

   ```bash
   make dev    # Now deploys to dev account (510144816849)
   make prod   # Now deploys to prod account (861480959344)
   make qa     # Now deploys to qa account (736578948113)
   ```

#### State Migration (If Needed)

If you have existing resources in the management account that you want to move to member accounts:

```bash
# 1. Destroy resources in management account
cd dev && terraform destroy

# 2. Remove old state
rm -rf .terraform terraform.tfstate*

# 3. Re-initialize with new provider configuration
terraform init

# 4. Deploy to isolated dev account
terraform apply
```

#### 1. Attach VPCs to Transit Gateway

After enabling Transit Gateway (`enable_transit_gateway = true`), attach existing VPCs:

```hcl
# In dev/network.tf
resource "aws_ec2_transit_gateway_vpc_attachment" "dev" {
  subnet_ids         = module.private_subnets.subnet_ids
  transit_gateway_id = data.terraform_remote_state.landing_zone.outputs.transit_gateway_id
  vpc_id             = module.vpc.vpc_id

  tags = {
    Name        = "dev-vpc-attachment"
    Environment = "dev"
  }
}
```

#### 2. Enable Centralized Logging

Reference the template in `dev/security-member-example.tf` to send logs to the central bucket:

```hcl
# dev/main.tf - reference landing zone outputs
data "terraform_remote_state" "landing_zone" {
  backend = "s3"
  config = {
    bucket = "terraform-state-shafiul"
    key    = "landing-zone/terraform.tfstate"
    region = "us-west-2"
  }
}

# VPC Flow Logs to central bucket
resource "aws_flow_log" "dev_vpc" {
  log_destination_type = "s3"
  log_destination      = "${data.terraform_remote_state.landing_zone.outputs.log_archive_bucket_arn}/vpc-flow-logs/dev/"
  traffic_type         = "ALL"
  vpc_id               = module.vpc.vpc_id

  tags = {
    Name        = "dev-vpc-flow-logs"
    Environment = "dev"
  }
}
```

### Deployed Resources Summary

**Organizational Structure:**

- 1 AWS Organization (o-pll3l1360j)
- 4 Organizational Units (Security, Infrastructure, Workloads, Suspended)
- 6 Member Accounts (dev, qa, prod, security, logging, network)

**Security Controls:**

- 4 Service Control Policies
  - DenyOperationsOutsideAllowedRegions (attached to Workloads OU)
  - ProtectSecurityServices (attached to Workloads, Security, Infrastructure OUs)
  - DenyRootAccountUsage (attached to Workloads OU)
  - RequireMFAForSensitiveOperations (attached to Workloads OU)

**Security Services** (when enabled):

- CloudTrail: Organization-wide audit logging
- GuardDuty: Threat detection with delegated admin
- AWS Config: Configuration compliance tracking
- Security Hub: Centralized security findings

**Network Foundation** (when enabled):

- Transit Gateway: Multi-account VPC hub
- Route 53 Private Zones: Cross-account DNS

**Storage:**

- S3 bucket for centralized logging (when logging services enabled)
- Lifecycle policies: 30d→IA, 90d→Glacier, 180d→Deep Archive

### Troubleshooting

**Issue**: "AlreadyInOrganizationException" during first apply

**Solution**: The organization already exists. Import it:

```bash
cd landing-zone
terraform import 'module.organization.aws_organizations_organization.main[0]' <org-id>
terraform apply
```

**Issue**: "Invalid count argument" for delegated admin resources

**Solution**: This is expected on first deployment. Account IDs are unknown until member accounts are created. The deployment automatically handles this with the two-stage approach.

**Issue**: "OptInRequired" errors when deploying to member accounts

**Solution**: New AWS member accounts require one-time EC2 service activation before use:

1. Sign in to AWS Console as root user or switch to the member account
2. Navigate to EC2 dashboard: <https://console.aws.amazon.com/ec2>
3. Click "Get Started" or access any EC2 feature to activate the service
4. Wait a few minutes for activation to complete
5. Retry Terraform deployment

**Alternative**: Deploy in the management account instead by commenting out the `assume_role` block in provider.tf (already done by default).

**Issue**: Can't assume role in member account

**Solution**: Verify the IAM user has `sts:AssumeRole` permission:

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::499618069435:user/terraform-sa \
  --action-names sts:AssumeRole \
  --resource-arns "arn:aws:iam::510144816849:role/OrganizationAccountAccessRole"
```

**Issue**: GitHub Actions can't deploy to member accounts

**Solution**: Ensure `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` secrets belong to a user with `PowerUserAccess` or explicit `sts:AssumeRole` permissions.
}

```

### Lifecycle Management

#### Protected Resources

These resources have `prevent_destroy` lifecycle protection:

- AWS Organization
- Member accounts (dev, qa, prod, security, logging, network)
- Centralized logging S3 bucket

#### Destruction Process

**⚠️ WARNING**: Member accounts cannot be fully deleted via Terraform.

To destroy the landing zone:

```bash
# 1. Disable protection in code
# Edit modules/organization/main.tf, modules/member-account/main.tf, modules/centralized-logging/main.tf
# Remove lifecycle { prevent_destroy = true } blocks

# 2. Remove member accounts from Terraform state (cannot delete via API)
terraform state rm 'module.member_accounts["dev"]'
terraform state rm 'module.member_accounts["qa"]'
terraform state rm 'module.member_accounts["prod"]'
terraform state rm 'module.member_accounts["security"]'
terraform state rm 'module.member_accounts["logging"]'
terraform state rm 'module.member_accounts["network"]'

# 3. Destroy remaining resources
terraform destroy

# 4. Manually close accounts in AWS Console
# AWS Organizations > Accounts > Select account > Close account
# Note: 90-day closure period, cannot reopen after 90 days
```

### Module Documentation

#### organization

Creates AWS Organization and Organizational Units.

**Inputs**:

- `organization_feature_set`: Feature set (default: "ALL")
- `organizational_units`: Map of OU names

**Outputs**:

- `organization_id`: Organization identifier
- `organization_arn`: Organization ARN
- `ou_ids`: Map of OU names to IDs
- `root_account_id`: Management account ID

#### member-account

Reusable module for creating member accounts.

**Inputs**:

- `account_name`: Account name
- `email`: Account email address
- `parent_id`: Parent OU ID

**Outputs**:

- `account_id`: Account identifier
- `account_arn`: Account ARN

#### scp

Service Control Policy creation and attachment.

**Inputs**:

- `policy_name`: Policy name
- `policy_description`: Policy description
- `policy_content`: JSON policy document
- `target_ids`: List of OUs or accounts to attach

**Outputs**:

- `policy_id`: Policy identifier
- `policy_arn`: Policy ARN

#### centralized-logging

S3 bucket for log aggregation with lifecycle management.

**Inputs**:

- `organization_id`: AWS Organization ID
- `log_retention_days`: Days to retain logs (default: 90)

**Outputs**:

- `bucket_name`: S3 bucket name
- `bucket_arn`: S3 bucket ARN

#### security-services

Organization-wide security services deployment.

**Inputs**:

- `enable_cloudtrail`: Enable CloudTrail (default: true)
- `enable_guardduty`: Enable GuardDuty (default: false)
- `enable_config`: Enable AWS Config (default: false)
- `enable_security_hub`: Enable Security Hub (default: false)
- `log_bucket_name`: Centralized logging bucket
- `security_account_id`: Security account for delegation (optional)

**Outputs**:

- `cloudtrail_arn`: CloudTrail ARN
- `guardduty_detector_id`: GuardDuty detector ID
- `config_recorder_id`: Config recorder ID
- `security_hub_arn`: Security Hub ARN

#### transit-gateway

Multi-account VPC connectivity and DNS.

**Inputs**:

- `organization_id`: AWS Organization ID
- `member_account_ids`: List of account IDs to share with
- `private_zone_domain`: Route 53 private zone domain (default: "internal.example.com")

**Outputs**:

- `transit_gateway_id`: Transit Gateway ID
- `transit_gateway_arn`: Transit Gateway ARN
- `route53_zone_id`: Private hosted zone ID
- `ram_share_arn`: RAM resource share ARN

### Best Practices

1. **Start Minimal**: Deploy with only CloudTrail enabled initially
2. **Enable Security Services Gradually**: Add GuardDuty, Config, Security Hub after validating costs
3. **Test in Dev First**: Apply changes to dev member account before prod
4. **Use Cost Alerts**: Set up AWS Budgets for landing zone costs
5. **Review SCPs**: Test policies in Workloads OU before applying to Security/Infrastructure OUs
6. **Monitor GuardDuty Findings**: Use 30-day free trial to assess threat detection value
7. **Backup State**: S3 versioning enabled for landing-zone state recovery
8. **Email Aliases**: Use + addressing to manage all accounts from one inbox
9. **IAM Permissions**: Grant terraform-sa only required permissions
10. **Document Changes**: Update this README when modifying landing zone structure

### Troubleshooting

**Issue**: "OrganizationAccountAccessRole not found"

```bash
# Member accounts need this role created manually if missing
# SSH to member account and create:
aws iam create-role --role-name OrganizationAccountAccessRole \
  --assume-role-policy-document file://trust-policy.json
```

**Issue**: "Access Denied for Organizations operations"

```bash
# Verify IAM policies attached to terraform-sa
aws iam list-attached-user-policies --user-name terraform-sa
```

**Issue**: "Email already in use"

- AWS requires unique email per account
- Use email aliases: `your-email+aws-dev@example.com`
- Or use different email addresses

**Issue**: "Cannot delete member account via Terraform"

- This is expected AWS behavior
- Use `terraform state rm` to remove from state
- Manually close accounts in AWS Console

**Issue**: High costs after deployment

```bash
# Disable expensive services
cd landing-zone
# Edit variables.tf: Set enable_guardduty, enable_config, enable_transit_gateway to false
terraform apply
```

### Security Considerations

- 🔒 **Organization Root User**: Secure with strong password + MFA
- 🔑 **IAM User Credentials**: Rotate `terraform-sa` access keys regularly
- 📧 **Email Security**: Use 2FA on email account for AWS notifications
- 🚫 **SCP Testing**: Test policies in non-production OUs first
- 📊 **CloudTrail**: Never disable organization trail
- 🔐 **Encryption**: All S3 buckets use server-side encryption
- 🌐 **Region Restrictions**: Prevent resource creation in unauthorized regions
- 👤 **Root Restrictions**: Block all root user actions via SCP

### Future Enhancements

- [ ] AWS Control Tower integration
- [ ] AWS SSO/IAM Identity Center configuration
- [ ] Cross-account IAM roles for developers
- [ ] AWS Backup policies for member accounts
- [ ] AWS Systems Manager automation
- [ ] VPC peering or PrivateLink for service connectivity
- [ ] AWS Firewall Manager for centralized security rules
- [ ] AWS Audit Manager for compliance frameworks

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

**Note**: No DynamoDB table required! Terraform now uses S3 native state locking (available since Terraform 1.6.0) which provides automatic locking using S3's versioning and conditional writes. This simplifies setup and reduces costs.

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
│   ├── security-member.tf       # Landing zone integration (future)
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
├── landing-zone/                # AWS Landing Zone (multi-account foundation)
│   ├── main.tf                  # Module orchestration
│   ├── variables.tf             # Configuration with cost controls
│   ├── outputs.tf               # Landing zone resource IDs
│   ├── backend.tf               # S3 state backend
│   └── provider.tf              # AWS provider configuration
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
│   ├── iam_instance_profile/    # IAM roles and instance profiles
│   │
│   └── landing-zone/            # Landing Zone modules
│       ├── organization/        # AWS Organizations + OUs
│       ├── member-account/      # Reusable account creation
│       ├── scp/                 # Service Control Policies
│       ├── centralized-logging/ # S3 bucket with lifecycle
│       ├── security-services/   # CloudTrail, GuardDuty, Config, SecurityHub
│       └── transit-gateway/     # Multi-account networking
│
├── .github/workflows/
│   ├── dev-ci.yml               # GitHub Actions CI/CD for dev
│   ├── prod-ci.yml              # GitHub Actions CI/CD for prod
│   ├── qa-ci.yml                # GitHub Actions CI/CD for qa
│   └── landing-zone-ci.yml      # GitHub Actions CI/CD for landing zone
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
- **Account**: 510144816849 (isolated member account)
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/env/dev/terraform.tfstate
- **CI/CD**: Automated via GitHub Actions on `dev` branch
- **Access**: Automatic cross-account via OrganizationAccountAccessRole
- **SCPs Applied**: Region restrictions, MFA enforcement, root account deny

### Production (prod)

- **Purpose**: Production workloads
- **Account**: 861480959344 (isolated member account)
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/env/prod/terraform.tfstate

### QA (qa)

- **Purpose**: Quality assurance and staging
- **Account**: 736578948113 (isolated member account)
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/env/qa/terraform.tfstate
- **CI/CD**: Automated via GitHub Actions on `qa` branch
- **Access**: Automatic cross-account via OrganizationAccountAccessRole
- **SCPs Applied**: Region restrictions, MFA enforcement, root account deny

### Landing Zone (landing-zone)

- **Purpose**: AWS Organizations multi-account foundation
- **Account**: 499618069435 (management account)
- **Region**: us-west-2
- **State**: s3://terraform-state-shafiul/landing-zone/terraform.tfstate
- **Scope**: Organization structure, member accounts, SCPs, security services
- **CI/CD**: Automated via GitHub Actions on `main` branch (manual approval required)
- **Resources**: 22 resources deployed (6 accounts, 4 OUs, 4 SCPs, organization config)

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

# Landing Zone
make landing-zone-init      # Initialize landing zone
make landing-zone-plan      # Show landing zone changes
make landing-zone-apply     # Apply landing zone changes
make landing-zone           # Full workflow (init, fmt, validate, plan, apply)
make landing-zone-destroy   # Destroy landing zone (requires state cleanup)

# Resource Listing
make dev-list              # List dev resources
make prod-list             # List prod resources  
make qa-list               # List qa resources
make landing-zone-list     # List landing zone resources
make list-all              # List all resources across all environments

# Cost Monitoring
make check-costs           # Check expensive resources (NAT GW, Transit GW, EC2, ALB)
make landing-zone
make landing-zone-destroy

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

GitHub Actions workflows automatically run on designated branches. All workflows authenticate with `terraform-sa` IAM user which has `PowerUserAccess` and can assume roles in member accounts.

### Development Environment

**Workflow**: `.github/workflows/dev-ci.yml`

**Triggers:**

- Push to `dev` branch
- Pull requests to `dev` branch
- Changes to `dev/**`, `modules/**`, or workflow file

**Deployment Target:** Dev account (510144816849) via automatic role assumption

**Jobs:**

- terraform-fmt: Format validation
- terraform-validate: Configuration validation
- terraform-plan: Show planned changes (cross-account)
- Comment PR with plan results

### Production Environment

**Workflow**: `.github/workflows/prod-ci.yml`

**Triggers:**

- Push to `prod` branch
- Pull requests to `prod` branch
- Changes to `prod/**`, `modules/**`, or workflow file

**Deployment Target:** Prod account (861480959344) via automatic role assumption

**Jobs:**

- terraform-fmt: Format validation
- terraform-validate: Configuration validation
- terraform-plan: Show planned changes (cross-account)
- Comment PR with plan results

### QA Environment

**Workflow**: `.github/workflows/qa-ci.yml`

**Triggers:**

- Push to `qa` branch
- Pull requests to `qa` branch
- Changes to `qa/**`, `modules/**`, or workflow file

**Deployment Target:** QA account (736578948113) via automatic role assumption

**Jobs:**

- terraform-fmt: Format validation
- terraform-validate: Configuration validation
- terraform-plan: Show planned changes (cross-account)
- Comment PR with plan results

### Landing Zone

**Workflow**: `.github/workflows/landing-zone-ci.yml`

```yaml
Triggers:
  - Push to main branch (landing-zone/** path)
  - Pull requests to main branch
  - Manual workflow dispatch

Jobs:
  - terraform-validate: Configuration validation
  - terraform-plan: Show planned changes
  - deploy: Apply changes (manual approval required)
```

**Environment Protection**: Landing zone deployment requires manual approval due to organization-wide impact.

**Best Practice**: Landing zone deploys from `main` branch for stability and production-ready code quality.

### Required Secrets

Configure in GitHub repository settings (Settings > Secrets and variables > Actions):

- `AWS_ACCESS_KEY_ID`: AWS access key for terraform-sa user (management account)
- `AWS_SECRET_ACCESS_KEY`: AWS secret key for terraform-sa user

**IAM Requirements:**

- User: `terraform-sa` in management account (499618069435)
- Policies: `PowerUserAccess`, `AWSOrganizationsFullAccess`, security service policies
- Cross-Account Access: Automatic via `sts:AssumeRole` to `OrganizationAccountAccessRole` in member accounts

**How CI/CD Works:**

1. GitHub Actions authenticates with `terraform-sa` credentials (management account)
2. Terraform reads landing zone state from S3
3. Provider automatically assumes role in target member account (dev/prod/qa)
4. Resources are created/modified in the isolated member account
5. State is saved back to S3 with proper account context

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
- ✅ **State Encryption**: S3 backend with versioning and native locking
- ✅ **SSH Keys**: Public key authentication only
- ✅ **Multi-Account Security**: SCPs enforce region restrictions and MFA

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
# S3 native locking - lock automatically releases after operation completes
# If stuck, verify no other terraform processes are running
# Force unlock only as last resort:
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
