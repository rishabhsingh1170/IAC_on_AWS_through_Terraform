# AWS Scalable Web Application Infrastructure using Terraform

## Overview

This project provisions a highly available and scalable AWS infrastructure using Terraform. The architecture follows AWS best practices by separating public and private resources across multiple Availability Zones.

The infrastructure includes:

* VPC
* Public and Private Subnets
* Internet Gateway
* NAT Gateways
* Route Tables
* Security Groups
* Application Load Balancer (ALB)
* Auto Scaling Group (ASG)
* EC2 Instances
* Amazon S3
* Amazon CloudFront
* IAM Roles and Instance Profiles

---

## Architecture Diagram

![Architecture Diagram](./archit.jpeg)

---

## Architecture Flow

1. Users access the application through CloudFront.
2. CloudFront serves static content from S3.
3. API requests are forwarded to the Application Load Balancer.
4. The ALB distributes traffic across EC2 instances running in private subnets.
5. Auto Scaling Group automatically manages EC2 capacity.
6. NAT Gateways provide outbound internet access for private instances.
7. IAM Roles allow EC2 instances to securely access AWS services.

---

## Architecture Components

### Networking

* Custom VPC (`10.0.0.0/16`)
* 2 Public Subnets
* 2 Private Subnets
* Internet Gateway
* Public Route Table
* Private Route Tables
* NAT Gateway(s)

### Compute

* Launch Template
* Auto Scaling Group
* EC2 Instances

### Load Balancing

* Application Load Balancer
* Target Group
* Listener Rules

### Security

#### ALB Security Group

* HTTP (80) from Internet
* HTTPS (443) from Internet
* All outbound traffic allowed

#### EC2 Security Group

* HTTP (80) only from ALB Security Group
* All outbound traffic allowed

### Content Delivery

* Amazon CloudFront
* Amazon S3 Static Website Hosting

### IAM

* EC2 IAM Role
* Instance Profile
* Required AWS Managed Policies

---

## Project Structure

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── provider.tf
├── userdata.sh
├── archit.jpeg
└── README.md
```

---

## Prerequisites

* Terraform >= 1.5
* AWS CLI configured
* AWS Account
* IAM User with required permissions

Verify AWS configuration:

```bash
aws sts get-caller-identity
```

---

## Deployment

### Initialize Terraform

```bash
terraform init
```

### Validate Configuration

```bash
terraform validate
```

### Review Execution Plan

```bash
terraform plan
```

### Deploy Infrastructure

```bash
terraform apply
```

Type:

```text
yes
```

when prompted.

---

## Destroy Infrastructure

To remove all resources:

```bash
terraform destroy
```

---

## Features

* Infrastructure as Code (IaC)
* High Availability across Availability Zones
* Scalable Compute using Auto Scaling
* Secure Network Segmentation
* CloudFront Content Delivery
* S3 Static Content Hosting
* ALB Traffic Distribution
* IAM Role Based Access Control

---

## Learning Outcomes

This project demonstrates practical implementation of:

* Terraform
* AWS VPC
* Public and Private Subnets
* Route Tables
* Internet Gateway
* NAT Gateway
* Security Groups
* Application Load Balancer
* Auto Scaling Groups
* CloudFront
* S3
* IAM Roles and Policies

---

## Author

**Rishabh Kumar Singh**

MCA Student, MANIT Bhopal

GitHub: https://github.com/rishabhsingh1170
