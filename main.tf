provider "aws" {
  region = "ap-south-1"
}
resource "aws_vpc" "dpw_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = { Name = "dpw-vpc" }
}
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.dpw_vpc.id
  tags = { Name = "dpw-igw" }
}
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.dpw_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = { Name = "dpw-public-subnet" }
}
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.dpw_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }
  tags = { Name = "dpw-public-rt" }
}
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}
resource "aws_security_group" "web_sg" {
  name   = "dpw-web-sg"
  vpc_id = aws_vpc.dpw_vpc.id
ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]    # for testing; lock down in prod
  }
egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
tags = { Name = "dpw-web-sg" }
}
# Create 5 identical EC2 instances
resource "aws_instance" "servers" {
  count                  = 5
  ami                    = "ami-01b6d88af12965bb6"  # make sure this AMI exists in ap-south-1
  instance_type          = "t3.micro"
  key_name               = "ansible"               # replace if you use another key
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
tags = {
    Name = "terraform-server-${count.index + 1}"
  }
}

