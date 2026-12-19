output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "postgres_host" {
  value = aws_db_instance.postgres.endpoint
}

output "redis_host" {
  value = aws_elasticache_cluster.redis.cache_nodes[0].address
}