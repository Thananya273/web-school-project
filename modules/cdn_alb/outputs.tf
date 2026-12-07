output "target_group_arn" { value = aws_lb_target_group.tg.arn }
output "alb_dns_name" { value = aws_lb.alb.dns_name }
output "cloudfront_domain_name" { value = aws_cloudfront_distribution.cdn.domain_name }
