# AWS Two-Tier Web Infrastructure with Terraform

This Terraform configuration deploys two Apache web servers across separate Availability Zones in AWS and places them behind a public Application Load Balancer (ALB).

![Architecture diagram](archit.png)

## Architecture

The configuration creates:

- A VPC with a configurable CIDR block
- Two public subnets in `us-east-1a` and `us-east-1b`
- An internet gateway and public route table
- A security group allowing inbound HTTP (port 80) and SSH (port 22)
- Two `t3.micro` EC2 instances running Apache
- A public Application Load Balancer, target group, and HTTP listener
- An S3 bucket with all public access blocked

The load balancer distributes HTTP requests between the two EC2 instances. Each instance serves a page identifying the web server that handled the request.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install)
- An AWS account and credentials configured locally
- Permission to create VPC, EC2, ELB, IAM-related service resources, and S3 resources

For example, configure credentials using the AWS CLI:

```bash
aws configure
```

The AWS provider is pinned to `~> 6.0`, and resources are deployed to `us-east-1`.

## Usage

From the `aws2` directory, initialize and review the deployment:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

After the deployment completes, get the load balancer address:

```bash
terraform output loadbancerDNS
```

Open the displayed DNS name in a browser using `http://`. Refreshing the page may show requests being served by different instances.

## Input

| Name | Description | Type | Default |
| --- | --- | --- | --- |
| `cidr` | CIDR block assigned to the VPC | `string` | `10.0.0.0/16` |

To override the default CIDR, create a `terraform.tfvars` file:

```hcl
cidr = "10.0.0.0/16"
```

## Output

| Name | Description |
| --- | --- |
| `loadbancerDNS` | Public DNS name of the Application Load Balancer |

## Cleanup

Destroy the resources when they are no longer needed to avoid ongoing AWS charges:

```bash
terraform destroy
```

## Important notes

- The S3 bucket name `bucket-though-terraform` must be globally unique. Change it in `main.tf` if it is already taken.
- The configured AMI ID is specific to `us-east-1`; verify that it remains available before deployment.
- SSH is open to the internet, although no EC2 key pair is configured. Restrict or remove the SSH rule for production use.
- Terraform state files can contain sensitive infrastructure data and should not be committed to source control.
