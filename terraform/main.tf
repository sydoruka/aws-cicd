### VPC, Subnets

resource "aws_vpc" "primary_vpc" {
    cidr_block = "10.0.0.0/16"
}

resource "aws_internet_gateway" "primary_igw" {
    vpc_id = aws_vpc.primary_vpc.id
}

resource "aws_route_table" "main_rt" {
    vpc_id = aws_vpc.primary_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.primary_igw.id
    }
}

# Public subnets for EC2 instances and ALB
resource "aws_subnet" "subnet_a" {
    vpc_id     = aws_vpc.primary_vpc.id
    cidr_block = "10.0.1.0/24"
    availability_zone = data.aws_availability_zones.main.names[0]
    map_public_ip_on_launch = true
}

resource "aws_subnet" "subnet_b" {
    vpc_id     = aws_vpc.primary_vpc.id
    cidr_block = "10.0.2.0/24"
    availability_zone = data.aws_availability_zones.main.names[1]
    map_public_ip_on_launch = true
}

resource "aws_route_table_association" "rta_a" {
    subnet_id      = aws_subnet.subnet_a.id
    route_table_id = aws_route_table.main_rt.id
}

resource "aws_route_table_association" "rta_b" {
    subnet_id      = aws_subnet.subnet_b.id
    route_table_id = aws_route_table.main_rt.id
}

### EC2 Instances

resource "aws_instance" "instance_a" {
  ami           = data.aws_ssm_parameter.al2023.insecure_value
  instance_type = "t3.micro"

  subnet_id     = aws_subnet.subnet_a.id
  private_ip = "10.0.1.10"
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = local.user_data
  user_data_replace_on_change = true
  
  key_name = "ec2-key"
  iam_instance_profile = aws_iam_instance_profile.ec2.name

  tags = {
    Name = "Primary"
  }
}

resource "aws_instance" "instance_b" {
  ami           = data.aws_ssm_parameter.al2023.insecure_value
  instance_type = "t3.micro"

  subnet_id     = aws_subnet.subnet_b.id
  private_ip = "10.0.2.10"
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = local.user_data
  user_data_replace_on_change = true

  key_name = "ec2-key"
  iam_instance_profile = aws_iam_instance_profile.ec2.name

  tags = {
    Name = "Secondary"
  }
}

resource "aws_eip" "instance_a_eip" {
  domain = "vpc"
  instance = aws_instance.instance_a.id
}

resource "aws_eip" "instance_b_eip" {
  domain = "vpc"
  instance = aws_instance.instance_b.id
}

### Application Load Balancer

resource "aws_lb" "main" {
  name               = "test-lb-tf"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
}

resource "aws_lb_target_group" "main" {
  name     = "main-tg"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = aws_vpc.primary_vpc.id

  health_check {
    path    = "/"
    matcher = "200-399"
  }
}

resource "aws_lb_target_group_attachment" "primary" {
  target_group_arn = aws_lb_target_group.main.arn
  target_id        = aws_instance.instance_a.id
  port             = 3000
}

resource "aws_lb_target_group_attachment" "secondary" {
  target_group_arn = aws_lb_target_group.main.arn
  target_id        = aws_instance.instance_b.id
  port             = 3000
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.main.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}