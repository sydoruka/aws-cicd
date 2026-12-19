locals {
  primary_user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
    echo "<h1>Primary Instance</h1>" > /usr/share/nginx/html/index.html
    echo "<p>Private IP: $(hostname -I)</p>" >> /usr/share/nginx/html/index.html
  EOF

  secondary_user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
    echo "<h1>Secondary Instance</h1>" > /usr/share/nginx/html/index.html
    echo "<p>Private IP: $(hostname -I)</p>" >> /usr/share/nginx/html/index.html
  EOF
}