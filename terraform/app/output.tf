output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "postgres_host" {
  value = aws_db_instance.postgres.endpoint
}

output "redis_host" {
  value = aws_elasticache_replication_group.redis.primary_endpoint_address
}

output "instance_ips" {
  value = {
    primary   = aws_eip.instance_a_eip.public_ip
    secondary = aws_eip.instance_b_eip.public_ip
  }
}

output "db_secret_arn" {
  value = aws_db_instance.postgres.master_user_secret[0].secret_arn
}