# month-one-assessment

TechCorp AWS infrastructure deployed with Terraform — Month 1 Cloud Engineering Assessment.

---

## Architecture

```
Internet
    │
    ▼
Internet Gateway
    │
    ▼
Application Load Balancer  (public subnets – AZ-a & AZ-b)
    │               │
    ▼               ▼
Web Server 1    Web Server 2
(private AZ-a)  (private AZ-b)

Bastion Host (public AZ-a)
    │
    ├──SSH──► Web Server 1
    ├──SSH──► Web Server 2
    └──SSH──► DB Server (private AZ-a)
```

**Resources provisioned**

| Resource | Details |
|---|---|
| VPC | `10.0.0.0/16`, DNS enabled |
| Public Subnets | `10.0.1.0/24` (AZ-a), `10.0.2.0/24` (AZ-b) |
| Private Subnets | `10.0.3.0/24` (AZ-a), `10.0.4.0/24` (AZ-b) |
| Internet Gateway | Attached to VPC |
| NAT Gateways | One per public subnet |
| Bastion Host | `t3.micro`, Amazon Linux 2, Elastic IP |
| Web Server 1 | `t3.micro`, Amazon Linux 2, Apache |
| Web Server 2 | `t3.micro`, Amazon Linux 2, Apache |
| DB Server | `t3.small`, Amazon Linux 2, PostgreSQL |
| ALB | HTTP listener → web target group |
| Security Groups | Bastion, Web, Database, ALB |

---

## Prerequisites

- [Terraform ≥ 1.0](https://developer.hashicorp.com/terraform/install)
- AWS CLI configured (`aws configure`) with sufficient IAM permissions
- An existing EC2 Key Pair in your target region (use aws to create key pair and download it)
- Your current public IP (find it at <https://checkip.amazonaws.com>)

---

## Deployment

### 1. Clone the repository

```bash
git clone https://github.com/lucadavid075/month-one-assessment.git
cd month-one-assessment
```

### 2. Set your variables

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — fill in my_ip_address and key_pair_name
```

### 3. Initialise Terraform

```bash
terraform init
```

### 4. Validate and preview

```bash
terraform validate
terraform fmt
terraform plan
```

### 5. Apply

```bash
terraform apply
```

Type `yes` when prompted. The apply takes approximately **3–5 minutes** (NAT Gateways take the longest).

### 6. Access the application

After apply completes, Terraform prints outputs

Open the `alb_url` in a browser — you'll see each web server's instance ID, alternating with each refresh (round-robin).

---

## SSH Access

### Step 1 – Connect to the Bastion

```bash
ssh -i "your-key.pem" ec2-user@<bastion_public_ip>
```

### Step 2 – Jump from Bastion to Web / DB servers

```bash
# Web Server 1
ssh techcorpweb@<web_server_1_private_ip>
# Password: set password in ssh_web_password and enter

# DB Server
ssh techcorpdb@<db_server_private_ip>
# Password: set password in ssh_db_password and enter
```
---

## Verify PostgreSQL

After SSHing into the DB server:

```bash
# Switch to postgres user
sudo -u postgres psql

# Connect to the app database
\c techcorp_db

# Quit
\q
```

---

## Cleanup

To destroy all provisioned resources:

```bash
terraform destroy
```

Type `yes` when prompted. This will permanently delete all resources — including EC2 instances, NAT Gateways, and Elastic IPs.

---

## Variable Reference

| Variable | Description | Default |
|---|---|---|
| `region` | AWS region | `us-east-1` |
| `web_instance_type` | Web server instance type | `t3.micro` |
| `db_instance_type` | DB server instance type | `t3.small` |
| `bastion_instance_type` | Bastion instance type | `t3.micro` |
| `key_pair_name` | Existing EC2 Key Pair name | `""` |
| `my_ip_address` | Your IP in CIDR (e.g. `1.2.3.4/32`) | *(required)* |
| `ssh_web_password` | Password for the 'techcorpweb' user used for SSH from Bastion to Web/DB servers | *(sensitive)* |
| `ssh_db_password` | Password for the 'techcorpdb' user used for SSH from Bastion to Web/DB servers | *(sensitive)* |
| `vpc_cidr` | CIDR block for the VPC | `""` |


---

## Output Reference

| Output | Description |
|---|---|
| `vpc_id` | VPC ID |
| `load_balancer_dns_name` | ALB DNS name |
| `bastion_public_ip` | Bastion Elastic IP |
| `alb_url` | Full URL to the web app |
| `ssh_instructions` | SSH Instructions - Use Keypair for bastion and password authentication for web and dev servers |
| `web_server_1_private_ip` | Private IP of Web Server 1  |
| `web_server_2_private_ip` | Private IP of Web Server 2 |
| `db_server_private_ip` | Private IP of the Database Server |

---

## File Structure

```
month-one-assessment/
├── main.tf                       # All resource definitions
├── variables.tf                  # Input variable declarations
├── outputs.tf                    # Output definitions
├── terraform.tfvars.example      # Example variable values
├── .gitignore                    # Excludes state, secrets, .terraform/
├── user_data/
│   ├── web_server_setup.sh       # Apache install + custom HTML page
│   └── db_server_setup.sh        # PostgreSQL install + app DB setup
├── evidence/                     # Screenshots (not committed to Git)
└── README.md
```

---

## Security Notes

- SSH (22) to the Bastion is restricted to **your IP only** via `my_ip_address`.
- Web servers are in **private subnets** — they have no public IPs.