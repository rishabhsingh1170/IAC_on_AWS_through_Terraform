//create vpc
resource "aws_vpc" "my_vpc" {
  cidr_block = var.cidr

  tags = {
    Name = "ec2-alb-asg-vpc"
  }
}

//create 3 subnets in the vpc in 3 different availability zones 
//for high availability of the application. Each subnet will be 
//in a different availability zone to ensure that the application 
//is highly available and can withstand the failure of one availability zone. 

resource "aws_subnet" "subnet1" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = var.subnet_cidr1
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "ec2-alb-asg-subnet1"
  }
}

resource "aws_subnet" "subnet2" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = var.subnet_cidr2
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "ec2-alb-asg-subnet2"
  }
}

resource "aws_subnet" "subnet3" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = var.subnet_cidr3
  availability_zone       = "ap-south-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "ec2-alb-asg-subnet3"
  }
}

//create internet gateway and attach it to the vpc
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "ec2-alb-asg-igw"
  }
}

//create route table and associate it with the subnets
resource "aws_route_table" "my_route_table" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }

  tags = {
    Name = "ec2-alb-asg-route-table"
  }
}

resource "aws_route_table_association" "subnet1_association" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.my_route_table.id
}

resource "aws_route_table_association" "subnet2_association" {
  subnet_id      = aws_subnet.subnet2.id
  route_table_id = aws_route_table.my_route_table.id
}

resource "aws_route_table_association" "subnet3_association" {
  subnet_id      = aws_subnet.subnet3.id
  route_table_id = aws_route_table.my_route_table.id
}


//create security group and allow inbound traffic on port 80
//for the Application Load Balancer
resource "aws_security_group" "sg_for_lb" {
  name        = "allow_http"
  description = "Allow HTTP inbound traffic"
  vpc_id      = aws_vpc.my_vpc.id

  tags = {
    Name = "allow_http"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4" {
  security_group_id = aws_security_group.sg_for_lb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.sg_for_lb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

//security group for the EC2 instances in the auto scaling group to allow
resource "aws_security_group" "sg_for_instances" {
  name        = "allow_http_instances"
  description = "Allow HTTP inbound traffic for EC2 instances from load balancer only"
  vpc_id      = aws_vpc.my_vpc.id

  tags = {
    Name = "allow_http"
  }
}

//allow inbound from laod balancer security group to instances security group on port 80
resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4_instances" {
  security_group_id            = aws_security_group.sg_for_instances.id
  referenced_security_group_id = aws_security_group.sg_for_lb.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4_instances" {
  security_group_id = aws_security_group.sg_for_instances.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

//creating aplication load balancer and target group 

resource "aws_lb" "my_alb" {
  name               = "my-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.sg_for_lb.id]
  subnets            = [aws_subnet.subnet1.id, aws_subnet.subnet2.id, aws_subnet.subnet3.id]

  tags = {
    Name = "ec2-alb-asg-alb"
  }
}

resource "aws_lb_target_group" "my_target_group" {
  name     = "ec2-alb-asg-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.my_vpc.id

  health_check {
    path = "/"
  }

  tags = {
    Name = "ec2-alb-asg-target-group"
  }
}

//create listener for the load balancer
resource "aws_lb_listener" "my_listener" {
  load_balancer_arn = aws_lb.my_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.my_target_group.arn
  }
}

//create launch template for the auto scaling group
resource "aws_launch_template" "app_lt" {
  name_prefix   = "app-lt-"
  image_id      = "ami-07a00cf47dbbc844c"
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.sg_for_instances.id
  ]

  user_data = base64encode(file("${path.module}/userData.sh"))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "asg-instance"
    }
  }
}

//create auto scaling group
resource "aws_autoscaling_group" "app_asg" {
  desired_capacity = 3
  min_size         = 2
  max_size         = 4

  vpc_zone_identifier = [
    aws_subnet.subnet1.id,
    aws_subnet.subnet2.id,
    aws_subnet.subnet3.id
  ]

  launch_template {
    id      = aws_launch_template.app_lt.id
    version = "$Latest"
  }

  target_group_arns = [
    aws_lb_target_group.my_target_group.arn
  ]

  health_check_type = "ELB"
}