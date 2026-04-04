# Terraform AWS Custom VPC - Vyan Infrastructure

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white) ![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)

## 📌 Overview

This repository contains robust infrastructure-as-code (IaC) written in Terraform to provision a highly available, secure, and multi-tier Virtual Private Cloud (VPC) named **vyanvpc** in AWS (`us-east-1`). 

It is designed following AWS best practices to host a modern, full-stack microservices architecture (React.js frontend, Node/Express.js backend, Python applications, and MongoDB).

---

## 🏗️ Architecture & Network Design

The infrastructure spans across 3 Availability Zones (`us-east-1a`, `us-east-1b`, `us-east-1c`) to ensure high availability and network resilience.

```mermaid
flowchart TD
    Internet([Internet])
    
    subgraph AWS ["AWS Region: us-east-1"]
        IGW["Internet Gateway: vyan-gw"]
        
        subgraph VPC ["VPC: vyanvpc (10.0.0.0/16)"]
            subgraph AZ1 ["AZ: us-east-1a"]
                Pub1["Public Subnet 1<br>10.0.1.0/24<br>Frontend React & LB"]
                Priv1["Private Subnet 1<br>10.0.4.0/24<br>Backend Node, Python, DB"]
                NAT["NAT Gateway: vyan-nat-gw"]
                Pub1 --- NAT
            end
            
            subgraph AZ2 ["AZ: us-east-1b"]
                Pub2["Public Subnet 2<br>10.0.2.0/24<br>Frontend React"]
                Priv2["Private Subnet 2<br>10.0.5.0/24<br>Backend Node"]
            end
            
            subgraph AZ3 ["AZ: us-east-1c"]
                Pub3["Public Subnet 3<br>10.0.3.0/24<br>Frontend React"]
                Priv3["Private Subnet 3<br>10.0.6.0/24<br>Backend Node"]
            end
        end
    end
    
    Internet <--> IGW
    IGW <--> Pub1
    IGW <--> Pub2
    IGW <--> Pub3
    
    Priv1 -.->|Outbound| NAT
    Priv2 -.->|Outbound| NAT
    Priv3 -.->|Outbound| NAT
    NAT -.->|EIP| IGW
```

### Subnet Layout
| Layer | Type | CIDR Block | AZ | Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **Frontend 1** | Public | `10.0.1.0/24` | `us-east-1a` | React UI, Load Balancers, Bastion Hosts |
| **Frontend 2** | Public | `10.0.2.0/24` | `us-east-1b` | React UI, Load Balancers |
| **Frontend 3** | Public | `10.0.3.0/24` | `us-east-1c` | React UI, Load Balancers |
| **Backend 1** | Private | `10.0.4.0/24` | `us-east-1a` | Express.js, Python Apps, MongoDB |
| **Backend 2** | Private | `10.0.5.0/24` | `us-east-1b` | Express.js, Python Apps, MongoDB |
| **Backend 3** | Private | `10.0.6.0/24` | `us-east-1c` | Express.js, Python Apps, MongoDB |

### Traffic Flow & Gateways
- **Internet Gateway (IGW):** `vyan-gw` attached to public subnets, enabling direct ingress/egress from the internet.
- **NAT Gateway:** `vyan-nat-gw` deployed in `vyanvpc-frontend-1` with an Elastic IP allows instances in Private Subnets to make outbound requests (e.g., downloading system updates) securely without exposing them directly to the internet.

### Security Groups
The repository provisions strictly scoped security groups:
- `allow-frontend-react`: Permits inbound traffic on **Port 3000** from anywhere (`0.0.0.0/0`).
- `allow-backend-express`: Permits inbound traffic on **Port 4000** only from within the VPC (`10.0.0.0/16`).
- `allow-python-app`: Permits inbound traffic on **Port 8000** only from within the VPC (`10.0.0.0/16`).
- `allow-mongodb`: Permits inbound traffic on **Port 27017** only from within the VPC (`10.0.0.0/16`).
- `allow-vyan-ssh`: Open SSH access on **Port 22**. _(Note: For production, restrict this to a specific trusted IP range or use AWS Systems Manager Session Manager)._

---

## 🎯 Detailed Use Cases

1. **Secure Microservices Hosting:**
   Deploy a React.js application in public subnets allowing user traffic on port 3000. Behind the scenes, the React instance safely talks to backend Express APIs (port 4000) and analytical Python engines (port 8000) living in private subnets isolated from the public internet.
   
2. **Highly Available Database Deployment:**
   Deploy a MongoDB cluster in the private subnets. With rules enforcing incoming traffic only from `10.0.0.0/16`, the database cannot be hit via external public endpoints.

3. **Isolated Batch Processing:**
   Spin up temporary EC2 instances in private subnets to run data processing. These servers retrieve dependencies directly from the public internet using the NAT Gateway without being discoverable publicly.

---

## 🚀 Implementation Steps

### Prerequisites
1. An AWS Account with administrative privileges.
2. An **S3 Bucket** created specifically to store Terraform remote state securely (e.g., `<YOUR_S3_BUCKET_NAME>`).
3. An environment configured with AWS connectivity:
   - Run from **AWS CloudShell**.
   - OR run from an EC2 instance equipped with an appropriate IAM Role (`AmazonVPCFullAccess`, `AmazonEC2FullAccess`, etc.).
4. Terraform CLI Installed (`>= 1.0.0`).
5. Git Installed.

### Step 1: Clone the Repository
Clone the project repository to your local machine or cloud environment and navigate into the directory:
```bash
git clone https://github.com/mpandey95/terraform-aws-vpc.git
cd terraform-aws-vpc
```

### Step 2: Configure State Backend
In `provider.tf`, ensure the S3 backend is pointing perfectly to your bucket:
```hcl
terraform {
  backend "s3" {
    bucket = "<YOUR_S3_BUCKET_NAME>" # Ensure this bucket is created manually beforehand!
    key    = "terraform/vpc"
    region = "us-east-1"
  }
}
```

### Step 3: Initialize Terraform Modules
Run the initial command to download AWS modules and initialize the S3 state locking backend:
```bash
terraform init
```

### Step 4: Validate and Format Configuration
It's always a best practice to ensure syntax is clean and code is well-formatted.
```bash
terraform fmt
terraform validate
```

### Step 5: Plan the Infrastructure Setup
Preview exactly what resources Terraform will create so you can review security groups, subnets, and VPC configurations visually before applying:
```bash
terraform plan
```

### Step 6: Provision the Architecture
If the plan looks correct, execute the provisioning commands. (You will be prompted to type `yes`):
```bash
terraform apply
```

---

## 🧹 Cleanup Procedures

To avoid unwanted AWS charges for the NAT Gateway and attached Elastic IPs, tear down the infrastructure if it's currently unused:

```bash
terraform destroy
```

## 🛠️ File Structure

* `provider.tf`: Configures the AWS Provider and Terraform S3 Backend.
* `vpc.tf`: Generates VPC, Public & Private Subnets, the Internet Gateway, and Route Tables.
* `nat.tf`: Generates an Elastic IP, NAT Gateway, and attaches them to the Private Network's route tables.
* `security_group.tf`: Detailed firewalls allowing React, Node, Python, and MongoDB traffics based on subnet tier.
* `variables.tf`: Contains environment variables, setting `us-east-1` as the default AWS Region.

---
_Designed explicitly for AWS modern, scalable multi-tier architectures._

---

**Manish Pandey** — Senior DevOps/Platform Engineer

### 🛠️ Technology Stack
#### ☁️ Cloud & Platforms
![GCP](https://img.shields.io/badge/GCP-Expert-blue?style=flat-square&logo=google-cloud)
![AWS](https://img.shields.io/badge/AWS-Expert-FF9900?style=flat-square&logo=amazon-aws)

#### ⚙️ Platform & DevOps
![Kubernetes](https://img.shields.io/badge/Kubernetes-Expert-blue?style=flat-square&logo=kubernetes)
![Docker](https://img.shields.io/badge/Docker-Expert-2496ED?style=flat-square&logo=docker)
![Terraform](https://img.shields.io/badge/Terraform-Advanced-7B42BC?style=flat-square&logo=terraform)
![Helm](https://img.shields.io/badge/Helm-Advanced-0F1689?style=flat-square&logo=helm)
![Ansible](https://img.shields.io/badge/Ansible-Expert-EE0000?style=flat-square&logo=ansible)
![CI/CD](https://img.shields.io/badge/CI%2FCD-Expert-green?style=flat-square&logo=github-actions)

#### 🔐 Security & Ops
![IAM](https://img.shields.io/badge/IAM-Expert-red?style=flat-square)
![Networking](https://img.shields.io/badge/Networking-Advanced-blue?style=flat-square)
![Monitoring](https://img.shields.io/badge/Monitoring%20%26%20Logging-Expert-green?style=flat-square&logo=grafana)
![Secrets Management](https://img.shields.io/badge/Secrets%20Mgmt-Advanced-yellow?style=flat-square&logo=vault)

#### 🧑‍💻 Programming
![Python](https://img.shields.io/badge/Python-Advanced-3776AB?style=flat-square&logo=python)
![Bash](https://img.shields.io/badge/Bash-Advanced-4EAA25?style=flat-square&logo=gnu-bash)
![YAML](https://img.shields.io/badge/YAML-Advanced-CB171E?style=flat-square)

#### 💾 Database
![SQL](https://img.shields.io/badge/SQL-Advanced-CC2927?style=flat-square&logo=mysql)
![MongoDB](https://img.shields.io/badge/MongoDB-Advanced-13AA52?style=flat-square&logo=mongodb)

### Connect With Me
- **GitHub:** [@mpandey95](https://github.com/mpandey95)
- **LinkedIn:** [manish-pandey95](https://linkedin.com/in/manish-pandey95)
- **Email:** <mnshkmrpnd@gmail.com>

### License
See **LICENSE** | Support: [GitHub](https://github.com/mpandey95) • [LinkedIn](https://linkedin.com/in/manish-pandey95)
