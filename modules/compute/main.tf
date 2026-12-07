resource "aws_launch_template" "wordpress_lt" {
  name_prefix   = "${var.project_name}-lt-"
  image_id      = var.wordpress_ami_id
  instance_type = "t3.small"

  iam_instance_profile {
    name = var.iam_instance_profile
  }

  vpc_security_group_ids = [var.ec2_sg_id]

  user_data = base64encode(<<-EOF
              #!/bin/bash
              # Automatically connect WordPress to the RDS MySQL database
              sed -i "s/database_name_here/${var.db_name}/g" /var/www/html/wp-config.php
              sed -i "s/username_here/${var.db_username}/g" /var/www/html/wp-config.php
              sed -i "s/password_here/${var.db_password}/g" /var/www/html/wp-config.php
              sed -i "s/localhost/${var.db_endpoint}/g" /var/www/html/wp-config.php
              systemctl restart httpd || systemctl restart apache2
              EOF
  )
}

resource "aws_autoscaling_group" "wordpress_asg" {
  name                = "${var.project_name}-asg"
  desired_capacity    = 1
  min_size            = 1
  max_size            = 4
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [var.target_group_arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.wordpress_lt.id
    version = "$Latest"
  }
}

# Policy & Alarm: Scale out when CPU > 80% for 30 minutes (6 periods x 300s = 1800s)
resource "aws_autoscaling_policy" "scale_out" {
  name                   = "${var.project_name}-scale-out"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.wordpress_asg.name
}

resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 6
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.wordpress_asg.name }
  alarm_actions       = [aws_autoscaling_policy.scale_out.arn]
}

# Policy & Alarm: Scale in when CPU < 40% for 30 minutes (6 periods x 300s = 1800s)
resource "aws_autoscaling_policy" "scale_in" {
  name                   = "${var.project_name}-scale-in"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.wordpress_asg.name
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.project_name}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 6
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 40
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.wordpress_asg.name }
  alarm_actions       = [aws_autoscaling_policy.scale_in.arn]
}
