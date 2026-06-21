output "sg_alb_id"{
  value = aws_security_group.sg_alb.id
}

output "sg_ec2_id"{
  value = aws_security_group.sg_ec2.id
}
