# Create a zone for the domain
resource "aws_route53_zone" "main" {
  name = "fateoff.lol"
}