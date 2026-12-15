# Application Load Balancer: public front door
resource "aws_lb" "tfalb" {
  name               = "${var.project_name}-alb"
  internal           = false                 # internet-facing
  load_balancer_type = "application"         # HTTP level
  subnets            = var.public_subnet_ids # needs 2+ AZs
  security_groups    = [var.alb_sg_id]
}

# Target group = the servers the ALB sends traffic to
resource "aws_lb_target_group" "tftargetgroup" {
  name     = "${var.project_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"   # URL the ALB pings
    matcher             = "200" # healthy = HTTP 200
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# Listener = "traffic on port 80 -> forward to target group"
resource "aws_lb_listener" "tflistener" {
  load_balancer_arn = aws_lb.tfalb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tftargetgroup.arn
  }
}
