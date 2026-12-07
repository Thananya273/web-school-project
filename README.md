# AWS 3-Tier WordPress Web Application Infrastructure (Terraform)

This repository contains modular Infrastructure-as-Code (IaC) built with Terraform to provision a highly available, scalable, and secure three-tier WordPress architecture on AWS (`ap-southeast-1`).

## Architecture Overview
Incoming user traffic flows securely through the following layers:
1. **Edge & CDN (`cdn_alb`):** Amazon CloudFront enforces HTTPS (`redirect-to-https`) and communicates with the origin over TLS 1.2+.
2. **Web Tier (`cdn_alb` & `networking`):** Internet-facing Application Load Balancer (ALB) across 2 Availability Zones with HTTP-to-HTTPS (301) redirection and TLS 1.3 (`ELBSecurityPolicy-TLS13-1-2-2021-06`).
3. **Application Tier (`compute`):** EC2 Auto Scaling Group (min: 1, max: 4) running WordPress inside private subnets, scaling out when average CPU > 80% for 30 mins and scaling in when CPU < 40% for 30 mins.
4. **Database Tier (`database`):** Multi-AZ, storage-encrypted Amazon RDS MySQL 8.0 instance isolated in private database subnets with no internet route.

## Module Structure
```text
web-school-project/
├── main.tf                  # Root configuration orchestrating all 5 modules
├── variables.tf             # Root input variable declarations
├── outputs.tf               # Exports CloudFront URL, ALB DNS, and RDS endpoint
├── terraform.tfvars.example # Template for required environment variables
└── modules/
    ├── networking/          # VPC (10.0.0.0/16), 6 subnets across 2 AZs, IGW, NAT GW, NACLs
    ├── security/            # Chained Security Groups (ALB -> EC2 -> RDS) & SSM IAM Role
    ├── database/            # Multi-AZ encrypted RDS MySQL 8.0 & subnet groups
    ├── cdn_alb/             # CloudFront distribution, ACM HTTPS ALB, & Target Group
    └── compute/             # WordPress Launch Template, ASG (1-4), & CloudWatch Alarms
```

## Security Highlights
* **End-to-End Encryption:** HTTPS enforced at both CloudFront and ALB layers; RDS storage encryption enabled (`storage_encrypted = true`).
* **Zero Open SSH Ports:** Public port 22 is completely closed; administrative access is handled securely via **AWS Systems Manager (SSM) Session Manager** (`AmazonSSMManagedInstanceCore`).
* **Defense-in-Depth Networking:** Stateful chained Security Groups paired with stateless Network ACLs (NACLs) isolating application and database tiers.

## Usage & Validation
```bash
# 1. Initialize providers and local modules
terraform init

# 2. Format and validate configuration
terraform fmt -recursive
terraform validate

# 3. Preview infrastructure execution plan (39 resources)
terraform plan
```

## Outputs

| Output Name | Description |
| :--- | :--- |
| `cloudfront_domain_name` | Public HTTPS endpoint for the WordPress site |
| `alb_dns_name` | DNS name of the Application Load Balancer |
| `rds_endpoint` | Connection endpoint for the private RDS MySQL database |
