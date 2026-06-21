#Security Group For ALB
resource "aws_security_group" "sg_alb" {
  name        = "sg_alb"
  description = "securiy group for ALB"
  vpc_id      = var.my_vpc_id

  tags = {
    Name = "sg-alb"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4_alb" {
  security_group_id = aws_security_group.sg_alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "alb_https_alb" {
  security_group_id = aws_security_group.sg_alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4_alb" {
  security_group_id = aws_security_group.sg_alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

#Security Group for ec2
resource "aws_security_group" "sg_ec2" {
  name        = "sg_ec2"
  description = "security group for ec2"
  vpc_id      = var.my_vpc_id

  tags = {
    Name = "sg_ec2"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_ip4_ec2" {
  security_group_id = aws_security_group.sg_ec2.id
  referenced_security_group_id = aws_security_group.sg_alb.id
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4_ec2" {
  security_group_id = aws_security_group.sg_ec2.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}
