locals {
  user_data = <<-EOF
    #!/bin/bash
    dnf install -y docker
    systemctl enable --now docker
    usermod -aG docker ec2-user
    curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    echo '${base64encode(file("${path.module}/../docker-compose.yaml"))}' | base64 -d > /home/ec2-user/docker-compose.yaml
  EOF
}