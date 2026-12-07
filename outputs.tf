output "cloudfront_domain_name" {
  description = "CloudFront Distribution URL (HTTPS)"
  value       = module.cdn_alb.cloudfront_domain_name
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS Name"
  value       = module.cdn_alb.alb_dns_name
}

output "rds_endpoint" {
  description = "RDS MySQL Database Endpoint"
  value       = module.database.db_endpoint
}
