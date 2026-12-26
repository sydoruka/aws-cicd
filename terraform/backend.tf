# S3 Terraform state file backend
terraform {
  backend "s3" {
    bucket = "sa2101-terraform-state"
    key = "dev/terraform.tfstate"
    region = "eu-north-1"
  }
}

# Postgres RDS database instance
resource "aws_db_instance" "postgres" {
  identifier        = "backend-rds"
  engine            = "postgres"
  instance_class    = "db.t4g.micro"
  allocated_storage = 20
 
  db_name                     = "mydb"
  username                    = "dbadmin"
  password                    = "password"
  skip_final_snapshot = true # without this, terraform destroy fails
  db_subnet_group_name = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.postgres.id]
}

# Redis ElastiCache cluster
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id = "backend-redis"
  description          = "Redis with TLS"
  engine               = "redis"
  node_type            = "cache.t4g.micro"
  num_cache_clusters   = 1
  subnet_group_name    = aws_elasticache_subnet_group.redis.name
  security_group_ids   = [aws_security_group.redis.id]

  transit_encryption_enabled = true
}

# Private subnets for RDS and ElastiCache (Redis)
resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.primary_vpc.id
  cidr_block        = cidrsubnet(aws_vpc.primary_vpc.cidr_block, 8, count.index + 10) # 10.0.10.0/24, 10.0.11.0/24
  availability_zone = data.aws_availability_zones.main.names[count.index]
}

resource "aws_db_subnet_group" "postgres" {
  name       = "postgres-private"
  subnet_ids = aws_subnet.private[*].id
}
 
resource "aws_elasticache_subnet_group" "redis" {
  name       = "redis-private"
  subnet_ids = aws_subnet.private[*].id
}

# Allow Postgres and Redis only from inside the VPC
resource "aws_security_group" "postgres" {
  name   = "postgres"
  vpc_id = aws_vpc.primary_vpc.id
 
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.primary_vpc.cidr_block]
  }
}

resource "aws_security_group" "redis" {
  name   = "redis"
  vpc_id = aws_vpc.primary_vpc.id
 
  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.primary_vpc.cidr_block]
  }
}