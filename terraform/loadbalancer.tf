data "aws_autoscaling_groups" "wisecow" {
  filter {
    name   = "tag:eks:nodegroup-name"
    values = [aws_eks_node_group.wisecow.node_group_name]
  }

  filter {
    name   = "tag:eks:cluster-name"
    values = [aws_eks_cluster.this.name]
  }

  depends_on = [aws_eks_node_group.wisecow]
}

resource "aws_security_group" "alb" {
  name        = "${var.cluster_name}-alb-sg"
  description = "Allow HTTP traffic to the Wisecow load balancer"
  vpc_id      = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "wisecow-prod-alb-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "HTTP from the internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow outbound traffic to the nodes"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "node_port_from_alb" {
  security_group_id            = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  description                  = "Wisecow NodePort from the load balancer"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = local.node_port
  to_port                      = local.node_port
  ip_protocol                  = "tcp"
}

resource "aws_lb" "wisecow" {
  name               = "wisecow-prod-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  tags = merge(local.common_tags, {
    Name = "wisecow-prod-alb"
  })
}

resource "aws_lb_target_group" "wisecow" {
  name        = "wisecow-prod-tg"
  port        = local.node_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.this.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = local.common_tags
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.wisecow.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wisecow.arn
  }
}

resource "aws_autoscaling_attachment" "wisecow" {
  autoscaling_group_name = data.aws_autoscaling_groups.wisecow.names[0]
  lb_target_group_arn    = aws_lb_target_group.wisecow.arn
}
