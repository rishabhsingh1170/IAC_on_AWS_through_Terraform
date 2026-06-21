output "vpc_id" {
  value = aws_vpc.my_vpc.id
}

output "subnet1_id" {
  value = aws_subnet.subnet1.id
}

output "subnet2_id" {
  value = aws_subnet.subnet2.id
}

output "subnet3_id" {
  value = aws_subnet.subnet3.id
}

output "alb_DNS_name" {
  value = aws_lb.my_alb.dns_name
}