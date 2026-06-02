# TechCorp Web Application — AWS Infrastructure (Terraform)

> **Month 1 Cloud Engineering Assessment**
> Deploying a production-style, highly available web application on AWS using Terraform (Infrastructure as Code).

---

## Architecture Overview

```
                        INTERNET
                           |
                    +------+------+
                    |   Internet  |
                    |   Gateway   |
                    +------+------+
                           |
          +----------------+----------------+
          |                                 |
   Public Subnet 1                   Public Subnet 2
   (10.0.1.0/24)                    (10.0.2.0/24)
   AZ: us-east-1a                   AZ: us-east-1b
   +-------------+                  +-------------+
   | Bastion Host|                  |             |
   | (t3.micro)  |                  |             |
   +-------------+                  +-------------+
   | NAT GW 1    |                  | NAT GW 2    |
   +------+------+                  +------+------+
          |                                |
          |     +------------------+       |
          |     |   Application    |       |
          |     |  Load Balancer   |       |
          |     +--------+---------+       |
          |              |                 |
          |         +----+----+            |
          |         |         |            |
   Private Subnet 1 |         | Private Subnet 2
   (10.0.3.0/24)   |         | (10.0.4.0/24)
   AZ: us-east-1a  |         | AZ: us-east-1b
   +-----------+   |         |  +-----------+
   |Web Server1|<--+         +->|Web Server2|
   |(t3.micro) |                |(t3.micro) |
   +-----------+                +-----------+
   +-----------+
   | DB Server |
   |(t3.small) |
   |PostgreSQL |
   +-----------+
```

### What Gets Created (31 Resources)

| Category | Resources | Count |
|----------|-----------|-------|
| Networking | VPC, 4 Subnets, Internet Gateway, 2 NAT Gateways, 3 Route Tables, 4 Route Table Associations | 15 |
| Security | 4 Security Groups (Bastion, Web, Database, ALB) | 4 |
| Compute | 4 EC2 Instances (Bastion, 2 Web Servers, 1 DB Server) | 4 |
| Load Balancing | ALB, Target Group, 2 Target Attachments, Listener | 5 |
| Elastic IPs | 3 EIPs (Bastion, NAT GW 1, NAT GW 2) | 3 |
| **Total** | | **31** |

---

## Prerequisites

Before starting, make sure you have:

| Tool | Install Link | Verify Command |
|------|-------------|----------------|
| Terraform >= 1.3.0 | https://developer.hashicorp.com/terraform/install | `terraform -v` |
| AWS CLI v2 | https://aws.amazon.com/cli/ | `aws --version` |
| Git | https://git-scm.com/downloads | `git --version` |
| AWS Account | https://aws.amazon.com/ | — |

### AWS CLI Configuration

```bash
aws configure
# AWS Access Key ID:     <your-key>
# AWS Secret Access Key: <your-secret>
# Default region name:   us-east-1
# Default output format: json
```

### Find Your Public IP

```bash
curl -s https://checkip.amazonaws.com
# Example output: 105.127.11.142
# Use as: "105.127.11.142/32" in terraform.tfvars
```

---

## File Structure

```
month-one-assessment/
├── main.tf                    # All 31 AWS resource definitions
├── variables.tf               # Variable declarations with types & defaults
├── outputs.tf                 # Output values (VPC ID, ALB URL, IPs)
├── terraform.tfvars.example   # Example values (safe to commit)
├── .gitignore                 # Protects sensitive files from Git
├── user_data/
│   ├── web_server_setup.sh    # Installs Apache + creates demo page
│   └── db_server_setup.sh     # Installs PostgreSQL + creates database
├── evidence/                  # Deployment screenshots
└── README.md                  # This file
```

---

## Deployment Steps

### Step 1 — Clone the Repository

```bash
git clone https://github.com/<your-username>/month-one-assessment.git
cd month-one-assessment
```

### Step 2 — Create Your Variables File

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your actual values:

```hcl
region                = "us-east-1"
environment           = "dev"
admin_ip              = "YOUR_PUBLIC_IP/32"      # from curl checkip.amazonaws.com
bastion_instance_type = "t3.micro"
web_instance_type     = "t3.micro"
db_instance_type      = "t3.small"
key_pair_name         = ""
ssh_username          = "techcorp-admin"
ssh_password          = "YourStrongPassword!"    # change this!
```

> **IMPORTANT:** Never commit `terraform.tfvars` to Git — it contains your password. The `.gitignore` file handles this.

### Step 3 — Initialize Terraform

```bash
terraform init
```

Downloads the AWS provider plugin. You should see: `Terraform has been successfully initialized!`

### Step 4 — Preview the Infrastructure

```bash
terraform plan
```

Review all 31 resources that will be created. No changes are made yet.

### Step 5 — Deploy

```bash
terraform apply
```

Type `yes` when prompted. Deployment takes approximately 5–8 minutes.

### Step 6 — Verify Outputs

After deployment, Terraform prints key values:

```
alb_url                    = "http://techcorp-alb-xxxxx.us-east-1.elb.amazonaws.com"
bastion_public_ip          = "x.x.x.x"
database_server_private_ip = "10.0.3.x"
vpc_id                     = "vpc-xxxxxxxxx"
web_server_1_private_ip    = "10.0.3.x"
web_server_2_private_ip    = "10.0.4.x"
```

To view outputs again anytime:

```bash
terraform output
```

---

## Testing & Verification

### Test 1 — Web Application via ALB

Open the `alb_url` in your browser. Refresh multiple times — you should see the Instance ID alternate between two web servers (round-robin load balancing).

### Test 2 — SSH to Bastion Host

```bash
ssh techcorp-admin@<bastion_public_ip>
# Enter your ssh_password
```

### Test 3 — SSH from Bastion to Web Server

```bash
# From inside the Bastion:
ssh techcorp-admin@<web_server_1_private_ip>
```

### Test 4 — SSH from Bastion to Database Server

```bash
# From inside the Bastion:
ssh techcorp-admin@<database_server_private_ip>
```

### Test 5 — Connect to PostgreSQL

```bash
# From inside the DB server:
sudo -u postgres psql -d techcorp_db
SELECT * FROM health_check;
\q
```

---

## Security Design

| Layer | Control | Implementation |
|-------|---------|---------------|
| Bastion Host | SSH restricted to admin IP | Security Group allows port 22 from `admin_ip` only |
| Web Servers | SSH only via Bastion | Security Group references Bastion SG (not IP) |
| Web Servers | HTTP/HTTPS open | Ports 80/443 open to all (served via ALB) |
| Database | PostgreSQL restricted | Port 5432 allowed only from Web Security Group |
| Database | SSH only via Bastion | Security Group references Bastion SG |
| Private Subnets | No inbound internet | NAT Gateways allow outbound only |
| Passwords | Not in Git | `.gitignore` excludes `terraform.tfvars` and state files |

---

## Estimated Costs

| Resource | Qty | Approx. Monthly Cost |
|----------|-----|---------------------|
| t3.micro (Bastion + 2 Web) | 3 | ~$30 |
| t3.small (DB) | 1 | ~$15 |
| NAT Gateways | 2 | ~$64 |
| Elastic IPs | 3 | ~$10 |
| Application Load Balancer | 1 | ~$18 |
| **Total** | | **~$137/month** |

> **Tip:** Destroy the infrastructure immediately after taking evidence screenshots to minimize charges.

---

## Cleanup — Destroy All Resources

```bash
terraform destroy
```

Type `yes` when prompted. This permanently deletes all 31 resources and stops all AWS charges. Takes approximately 5 minutes.

---

## Troubleshooting

| Problem | Solution |
|---------|---------|
| `502 Bad Gateway` on ALB URL | Wait 3–5 minutes for Apache to install via user data scripts |
| Cannot SSH to Bastion | Your IP may have changed — run `curl -s checkip.amazonaws.com`, update `admin_ip` in terraform.tfvars, run `terraform apply` |
| `Permission denied` SSH to Web/DB | The user data script may still be running — wait 2 minutes and retry |
| `PendingVerification` error | New AWS account still being verified — wait 10–30 minutes and retry `terraform apply` |
| PostgreSQL not running on DB | SSH in and check: `sudo cat /var/log/user-data.log` |

---

## Evidence Screenshots

The `evidence/` folder contains deployment proof:

- Terraform plan output
- Terraform apply completion
- AWS Console: VPC, EC2 Instances, Load Balancer, Security Groups
- ALB serving web pages from both web servers
- SSH access: Bastion → Web Server → DB Server
- PostgreSQL connection and query results
- Redacted terraform.tfstate file