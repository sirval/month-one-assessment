# TechCorp Web Application — AWS Infrastructure

Month 1 Assessment: Deploying a highly available web application on AWS using Terraform.

## Architecture

- VPC (10.0.0.0/16) with 2 public and 2 private subnets across 2 Availability Zones
- Application Load Balancer distributing traffic to 2 Apache web servers
- PostgreSQL database server in a private subnet
- Bastion Host for secure SSH access to private instances
- NAT Gateways for outbound internet access from private subnets

## Prerequisites

- Terraform >= 1.3.0 (https://developer.hashicorp.com/terraform/install)
- AWS CLI v2 (https://aws.amazon.com/cli/)
- AWS account with access keys configured (`aws configure`)
- Your public IP address (`curl https://checkip.amazonaws.com`)

## File Structure

├── main.tf                    # All AWS resource definitions
├── variables.tf               # Variable declarations
├── outputs.tf                 # Output values
├── terraform.tfvars.example   # Example variable values (safe to share)
├── user_data/
│   ├── web_server_setup.sh    # Apache install script
│   └── db_server_setup.sh     # PostgreSQL install script
├── evidence/                  # Deployment screenshots
└── README.md                  # This file

## Deployment Steps

1. Clone this repository: