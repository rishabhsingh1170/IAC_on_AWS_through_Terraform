#VPC
resource "aws_vpc" "my_vpc" {
  cidr_block       = var.cidr
  instance_tenancy = "default"

  tags = {
    Name = "my-vpc"
  }
}

#public subnet 1
resource "aws_subnet" "public_subnet1" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = var.public_subnet1_cidr
  availability_zone = var.AZ1
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet1"
  }
}

#public subnet 2
resource "aws_subnet" "public_subnet2" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = var.public_subnet2_cidr
  availability_zone = var.AZ2
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet2"
  }
}

#private subnet 1
resource "aws_subnet" "private_subnet1" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = var.private_subnet1_cidr
  availability_zone = var.AZ1

  tags = {
    Name = "private-subnet1"
  }
}

#private subnet 2
resource "aws_subnet" "private_subnet2" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = var.private_subnet2_cidr
  availability_zone = var.AZ2
  tags = {
    Name = "private-subnet2"
  }
}

#Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "igw"
  }
}

#route table for public subnets and igw
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "my-rt"
  }
}

resource "aws_route_table_association" "rt_ass_pbl_sn1" {
  subnet_id      = aws_subnet.public_subnet1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "rt_ass_pbl_sn2" {
  subnet_id      = aws_subnet.public_subnet2.id
  route_table_id = aws_route_table.public_rt.id
}

# creatin elastic ip for nat
resource "aws_eip" "nat_eip1" {
  domain = "vpc"

  tags = {
   Name = "nat-eip1"
  }
}

resource "aws_eip" "nat_eip2" {
  domain = "vpc"

  tags = {
   Name = "nat-eip2"
  }
}

#Nat Gateways
resource "aws_nat_gateway" "nat_igw1" {
  allocation_id = aws_eip.nat_eip1.id
  subnet_id     = aws_subnet.public_subnet1.id

  tags = {
    Name = "nat-gateway1"
  }

  depends_on = [aws_internet_gateway.igw]
}

resource "aws_nat_gateway" "nat_igw2" {
  allocation_id = aws_eip.nat_eip2.id
  subnet_id     = aws_subnet.public_subnet2.id

  tags = {
    Name = "nat-gateway2"
  }

  depends_on = [aws_internet_gateway.igw]
}

#Private Route Tables
resource "aws_route_table" "private_rt1" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat_igw1.id
  }

  tags = {
    Name = "privat-rt-1"
  }
}

resource "aws_route_table" "private_rt2"{
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat_igw2.id
  }

  tags = {
    Name = "privat-rt-2"
  }
}

#assosiating private subnets to private route tables
resource "aws_route_table_association" "ass_private_subnet1" {
  subnet_id      = aws_subnet.private_subnet1.id
  route_table_id = aws_route_table.private_rt1.id
}

resource "aws_route_table_association" "ass_private_subnet2" {
  subnet_id      = aws_subnet.private_subnet2.id
  route_table_id = aws_route_table.private_rt2.id
}
