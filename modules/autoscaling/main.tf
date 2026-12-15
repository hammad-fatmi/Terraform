# ASG = keeps the right number of servers running, replaces dead ones
resource "aws_autoscaling_group" "tfasg" {
  name                = "${var.project_name}-asg"
  min_size            = 1 # never fewer than 1
  max_size            = 2 # never more than 2
  desired_capacity    = 1 # start with 1
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [var.target_group_arn] # register with the ALB
  health_check_type   = "ELB"                  # replace servers the ALB marks unhealthy

  launch_template {
    id      = var.launch_template_id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-asg"
    propagate_at_launch = true # copy tag onto each server
  }
}

# Scale out when busy, in when idle
resource "aws_autoscaling_policy" "tfcpupolicy" {
  name                   = "${var.project_name}-cpu-target"
  autoscaling_group_name = aws_autoscaling_group.tfasg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60 # aim for ~60% CPU
  }
}
