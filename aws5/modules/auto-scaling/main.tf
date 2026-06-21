#Launch Template
resource "aws_launch_template" "my_lt" {
  name_prefix = "apt-lt"
  image_id = "ami-07a00cf47dbbc844c"
  instance_type = "t3.micro"

  vpc_security_group_ids = [var.sg_ec2_id]

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "my-lnch-temp"
    }
  }

  user_data = filebase64("${path.module}/userData.sh")
}

#Auto Scaling Group
resource "aws_autoscaling_group" "my_asg" {
  name                      = "my_asg"
  max_size                  = 4
  min_size                  = 2
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 2
  vpc_zone_identifier       = [var.private_subnet1_id, var.private_subnet2_id]

  launch_template {
    id      = aws_launch_template.my_lt.id
    version = "$Latest"
  }

  target_group_arns = [var.tg_arn]
}
