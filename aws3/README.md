# AWS ALB + Auto Scaling Group with Terraform

This project builds a highly available web application on AWS using Terraform. The stack follows the architecture in the diagram: a VPC with three public subnets across three Availability Zones, an internet-facing Application Load Balancer, and an Auto Scaling Group running Apache on EC2 instances.

![AWS architecture diagram](architecture.jpg)

## Architecture Summary

The Terraform configuration creates:

- 1 VPC with CIDR `10.0.0.0/16`
- 3 public subnets across separate Availability Zones
- 1 Internet Gateway
- 1 route table with a default route to the Internet Gateway
- 1 Application Load Balancer
- 2 security groups
  - one for the load balancer
  - one for the EC2 instances
- 1 launch template
- 1 Auto Scaling Group
- 1 bootstrap script for Apache

## How The Architecture Works

Users access the Application Load Balancer over HTTP on port 80. The ALB forwards traffic to EC2 instances in the Auto Scaling Group through a target group. Each instance runs Apache and serves a simple page that displays the instance ID, which makes it easy to confirm that traffic is being distributed across instances.

This setup provides:

- high availability across multiple Availability Zones
- automatic scaling for EC2 instances
- a single public entry point through the ALB
- health checks for the application instances

## Files In This Project

- [main.tf](main.tf) - core infrastructure definition
- [provider.tf](provider.tf) - AWS provider and region configuration
- [variables.tf](variables.tf) - VPC and subnet CIDR inputs
- [userData.sh](userData.sh) - EC2 bootstrap script
- [output.tf](output.tf) - output definitions file

## Build Process

### 1. Configure the provider

I started by setting the AWS provider to use the `ap-south-1` region.

### 2. Create the network layer

I created a VPC with CIDR `10.0.0.0/16` and then added three public subnets:

- `10.0.0.0/24`
- `10.0.1.0/24`
- `10.0.2.0/24`

Each subnet is placed in a different Availability Zone so the application can keep running if one AZ has a problem.

### 3. Add internet access

I attached an Internet Gateway to the VPC and created a route table with a default route (`0.0.0.0/0`) to that gateway. Then I associated the route table with all three public subnets so resources in those subnets can reach the internet.

### 4. Define security groups

I created one security group for the ALB and one for the EC2 instances.

- The ALB security group allows inbound HTTP traffic from anywhere and allows outbound traffic.
- The instance security group allows inbound HTTP traffic only from the ALB security group.

This keeps the EC2 instances off the public internet while still allowing web traffic through the load balancer.

### 5. Deploy the Application Load Balancer

I created an internet-facing ALB and placed it in all three public subnets.

I also created a target group for HTTP traffic on port 80 and configured a listener on the ALB to forward incoming requests to that target group. The target group uses a health check on `/`.

### 6. Create the launch template

The launch template defines:

- the AMI
- the `t3.micro` instance type
- the EC2 instance security group
- user data for bootstrapping Apache
- instance tags

### 7. Create the Auto Scaling Group

I created an Auto Scaling Group that spans all three subnets and registers its instances with the target group.

Current scaling settings:

- desired capacity: 3
- minimum size: 2
- maximum size: 4

### 8. Bootstrap the EC2 instances

The user data script updates the package list, installs Apache, fetches the EC2 instance ID from the metadata service, and writes it to `/var/www/html/index.html`.

That page makes it easy to verify that the ALB is sending traffic to different instances.

## Deployment Steps

1. Initialize Terraform.

```bash
terraform init
```

2. Preview the infrastructure plan.

```bash
terraform plan
```

3. Apply the configuration.

```bash
terraform apply
```

4. Copy the ALB DNS name from the Terraform output or the AWS console.

5. Open the ALB URL in a browser over HTTP.

## Verification

After the deployment finishes, refresh the ALB URL a few times. You should see pages like this:

```html
Instance ID: i-xxxxxxxxxxxxxxxxx
```

If the page changes between refreshes, the load balancer is routing traffic across multiple EC2 instances.

## Cleanup

When you are finished testing, destroy the stack with:

```bash
terraform destroy
```
