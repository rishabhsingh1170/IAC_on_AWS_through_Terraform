
output "tg_arm"{
  value = aws_lb_target_group.my_tg.arn
}

output "my_alb_dns_name"{
  value = aws_lb.my_alb.dns_name
}
