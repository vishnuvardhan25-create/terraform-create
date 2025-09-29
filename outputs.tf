output "public_ips" {
  value = [for s in aws_instance.servers : s.public_ip]
  description = "Public IPs of the 5 EC2 instances"
}

