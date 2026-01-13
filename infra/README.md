# Infrastructure as Code

This directory contains Terraform configurations for deploying the application infrastructure on AWS. The infrastructure includes VPC, RDS database, ECS containers, Application Load Balancer, and supporting services.

## Architecture Overview

The infrastructure is designed to deploy a scalable, secure, and highly available application on AWS:

- **VPC**: Isolated network environment with public and private subnets
- **RDS**: MySQL database in private subnets
- **ECS**: Container orchestration for the backend application
- **ALB**: Application Load Balancer for routing traffic
- **ECR**: Container registry for Docker images
- **Secrets Manager**: Secure storage for sensitive configuration
- **ACM**: SSL/TLS certificates for HTTPS
- **Security Groups**: Network security rules

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0 installed
- AWS account with necessary permissions
- S3 bucket for Terraform state storage

## Project Structure

```
infra/
├── infrastructure/          # Main Terraform configuration
│   ├── main.tf             # Main infrastructure resources
│   ├── variables.tf        # Variable definitions
│   ├── outputs.tf          # Output values
│   ├── providers.tf        # Provider configuration
│   ├── acm.tf              # SSL certificate configuration
│   ├── backend.tf          # ECS task definition
│   └── data.tf             # Data sources
├── modules/                # Reusable Terraform modules
│   ├── vpc/                # VPC and networking
│   ├── rds/                # RDS database
│   ├── ecs/                # ECS cluster and service
│   ├── alb/                # Application Load Balancer
│   ├── ecr/                # Elastic Container Registry
│   ├── security_groups/    # Security group rules
│   └── secrets_manager/    # AWS Secrets Manager
├── global/                 # Global configuration
│   └── backend.hcl         # Terraform backend configuration
├── envs/                   # Environment-specific variables
│   └── prod.tfvars         # Production environment variables
├── terraform.tfvars        # Local variable overrides
├── terraform.tfvars.example # Example variables file
└── setup.sh                # Automated setup script
```

## Configuration

### 1. Backend Configuration

The Terraform state is stored in an S3 bucket. Configure the backend in `global/backend.hcl`:

```hcl
bucket         = "your-terraform-state-bucket"
key            = "your-project/terraform.tfstate"
region         = "ap-southeast-1"
encrypt        = true
use_lockfile   = true
```

### 2. Environment Variables

Copy the example variables file and customize:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` or `envs/prod.tfvars` with your values:

```hcl
project_name   = "your-project-name"
environment    = "prod"
vpc_cidr       = "10.0.0.0/16"
db_name        = "your_database_name"
db_user        = "db_admin"
db_pass        = "your_secure_password"
container_port = 3200
domain_name    = "your-domain.com"
```

### 3. Secrets Manager

The infrastructure uses AWS Secrets Manager to store sensitive database credentials. The secret ARN should be provided or will be created by the secrets_manager module.

## Deployment

### Automated Deployment

Use the provided setup script:

```bash
chmod +x setup.sh
./setup.sh
```

The script will:
1. Create S3 bucket for Terraform state (if it doesn't exist)
2. Initialize Terraform
3. Apply the infrastructure configuration

### Manual Deployment

1. Initialize Terraform:

```bash
cd infrastructure
terraform init -backend-config=../global/backend.hcl
```

2. Plan the deployment:

```bash
terraform plan -var-file=../envs/prod.tfvars
```

3. Apply the configuration:

```bash
terraform apply -var-file=../envs/prod.tfvars
```

## Modules

### VPC Module

Creates a VPC with:
- Public subnets for load balancer
- Private subnets for ECS tasks and RDS
- Internet Gateway
- NAT Gateway for outbound internet access
- Route tables

### RDS Module

Deploys MySQL RDS instance:
- Multi-AZ deployment for high availability
- Automated backups
- Parameter group configuration
- Subnet group in private subnets

### ECS Module

Sets up ECS cluster and service:
- Fargate launch type
- Task definition with container configuration
- Service with desired count and auto-scaling
- Integration with Application Load Balancer
- IAM roles for task execution

### ALB Module

Application Load Balancer configuration:
- Listener on port 443 (HTTPS)
- Target group for ECS tasks
- Health check configuration
- SSL certificate from ACM

### ECR Module

Elastic Container Registry:
- Repository for Docker images
- Lifecycle policies for image cleanup

### Security Groups Module

Network security rules:
- ALB security group (allows HTTPS from internet)
- ECS security group (allows traffic from ALB)
- RDS security group (allows traffic from ECS)

### Secrets Manager Module

AWS Secrets Manager:
- Secret for database credentials
- Automatic rotation support

## Outputs

After deployment, Terraform outputs include:

- `alb_dns_name`: DNS name of the Application Load Balancer
- `execution_role_arn`: IAM role ARN for ECS task execution
- `database_secret_arn`: ARN of the database secret in Secrets Manager

These outputs can be used for:
- Configuring CI/CD pipelines
- Setting up monitoring
- Connecting other services

## Variables

### Required Variables

- `project_name`: Project identifier
- `environment`: Deployment environment (prod/staging)
- `vpc_cidr`: CIDR block for VPC
- `db_name`: Database name
- `db_user`: Database username
- `db_pass`: Database password (sensitive)
- `domain_name`: Domain name for SSL certificate
- `container_port`: Port the container listens on

### Optional Variables

- `region`: AWS region (default: ap-southeast-1)

## IAM Roles

The infrastructure creates IAM roles for:

- **ECS Task Role**: Allows ECS tasks to access AWS services
  - Secrets Manager read access
  - Other service-specific permissions

- **ECS Execution Role**: Allows ECS to pull images and write logs
  - ECR image pull
  - CloudWatch Logs write

## Security Considerations

- Database is deployed in private subnets (no direct internet access)
- ECS tasks run in private subnets
- Security groups restrict traffic to necessary ports only
- Secrets are stored in AWS Secrets Manager (encrypted)
- SSL/TLS certificates for HTTPS traffic
- IAM roles follow least privilege principle

## Cost Optimization

- Use Fargate Spot for non-production environments
- Configure RDS instance size based on workload
- Set up ECR lifecycle policies to clean up old images
- Use NAT Gateway only in production (consider NAT Instance for dev)

## Maintenance

### Updating Infrastructure

1. Modify Terraform configuration files
2. Run `terraform plan` to preview changes
3. Run `terraform apply` to apply changes

### Destroying Infrastructure

```bash
terraform destroy -var-file=../envs/prod.tfvars
```

**Warning**: This will delete all resources. Ensure you have backups of your database.

## Troubleshooting

### Common Issues

1. **State lock errors**: Another Terraform process may be running. Check S3 for lock files.

2. **IAM permission errors**: Ensure your AWS credentials have necessary permissions for all resources.

3. **VPC CIDR conflicts**: Ensure your VPC CIDR doesn't conflict with existing networks.

4. **Certificate validation**: ACM certificates require DNS validation. Ensure your domain DNS is properly configured.

## Best Practices

- Always review `terraform plan` output before applying
- Use separate state files for different environments
- Enable versioning on S3 bucket for state files
- Use remote state locking (DynamoDB table)
- Tag all resources for cost tracking
- Regularly update Terraform and provider versions
- Use Terraform workspaces for environment management
