output "vpc_id" {
  value = aws_vpc.my_vpc.id
}

output "my_vpc_cidr"{
  value = aws_vpc.my_vpc.cidr_block
}

output "vpc_name" {
  value = aws_vpc.my_vpc.tags["Name"]
}

output "public_subnet1_id"{
  value = aws_subnet.public_subnet1.id
}

output "public_subnet2_id"{
  value = aws_subnet.public_subnet2.id
}

output "private_subnet1_id"{
  value = aws_subnet.private_subnet1.id
}

output "private_subnet2_id"{
  value = aws_subnet.private_subnet2.id
}
