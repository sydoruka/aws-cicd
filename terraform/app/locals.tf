locals {
  project_name = "bookstore"

  aws_region   = "eu-north-1"
  ecr_registry = "951343843019.dkr.ecr.eu-north-1.amazonaws.com"  

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y docker
    systemctl enable --now docker
    usermod -aG docker ec2-user
    curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    echo '${base64encode(file("${path.module}/../../docker-compose.yaml"))}' | base64 -d > /home/ec2-user/docker-compose.yaml
   
    cat > /home/ec2-user/.env <<ENV
    DB_HOST=${aws_db_instance.postgres.address}
    DB_SECRET_ARN=${aws_db_instance.postgres.master_user_secret[0].secret_arn}
    ENV
    chown ec2-user:ec2-user /home/ec2-user/.env

    # Log in to ECR (credentials come from the instance profile) and start everything
    aws ecr get-login-password --region ${local.aws_region} | \
      docker login --username AWS --password-stdin ${local.ecr_registry}

    cd /home/ec2-user
    /usr/local/bin/docker-compose pull
    /usr/local/bin/docker-compose up -d
  EOF
}