terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.34.0"
    }
  }
}

provider "aws" {
  # Configuration options
  region = "ap-south-1"
}
resource "aws_vpc" "VPC1" {
  cidr_block           = "171.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_hostnames = true

  tags = {
    Name = "Devops_VPC"
  }
}
resource "aws_subnet" "SUB1" {
  vpc_id                  = aws_vpc.VPC1.id
  cidr_block              = "171.0.0.0/17"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "NSUB1"
  }
}
resource "aws_subnet" "SUB2" {
  vpc_id                  = aws_vpc.VPC1.id
  cidr_block              = "171.0.128.0/18"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "NSUB2"
  }
}
resource "aws_subnet" "SUB3" {
  vpc_id                  = aws_vpc.VPC1.id
  cidr_block              = "171.0.192.0/27"
  availability_zone       = "ap-south-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "NSUB3"
  }
}
resource "aws_internet_gateway" "IGW1" {
  vpc_id = aws_vpc.VPC1.id
  tags = {
    Name = "Devops_IGW"
  }
}

resource "aws_route_table" "R1" {
  vpc_id = aws_vpc.VPC1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.IGW1.id
  }

  tags = {
    Name = "Devops_RT"
  }
}

resource "aws_route_table_association" "RTA1" {
  subnet_id      = aws_subnet.SUB1.id
  route_table_id = aws_route_table.R1.id
}
resource "aws_route_table_association" "RTA2" {
  subnet_id      = aws_subnet.SUB2.id
  route_table_id = aws_route_table.R1.id
}
resource "aws_route_table_association" "RTA3" {
  subnet_id      = aws_subnet.SUB3.id
  route_table_id = aws_route_table.R1.id
}
resource "aws_security_group" "SG1" {
  name        = "SG1"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.VPC1.id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "SG1"
  }
}



resource "aws_key_pair" "KEY1" {
  key_name   = "trkey"
  public_key = file("trkey.pub")

}
resource "aws_instance" "INST" {
  ami                    = "ami-019715e0d74f695be"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.SUB1.id
  vpc_security_group_ids = [aws_security_group.SG1.id]
  key_name               = aws_key_pair.KEY1.id
  user_data              = file("web.sh")

  tags = {
    Name = "Devops_Instance"
  }

}
output "public_ip" {
  value = aws_instance.INST.public_ip

}
output "public_dns" {
  value = aws_instance.INST.public_dns

}