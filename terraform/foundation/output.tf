# Check the name servers for the zone, which will be specified in GoDaddy
output "name_servers" {
  value = aws_route53_zone.main.name_servers
}