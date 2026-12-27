# Data source to get available AZs
data "aws_availability_zones" "main" {
  provider = aws
  state    = "available"
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# data "aws_acm_certificate" "main" {
#   domain      = "fateoff.lol"
#   statuses    = ["ISSUED"]
#   most_recent = true
# }

# data "aws_ecr_repository" "frontend" {
#   name = "bookstore/frontend"
# }

# data "aws_ecr_repository" "backend-rds" {
#   name = "bookstore/backend-rds"
# }

# data "aws_ecr_repository" "backend-redis" {
#   name = "bookstore/backend-redis"
# }
