#Create AWS VPC
resource "aws_vpc" "vyanvpc" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_support   = "true"
  enable_dns_hostnames = "true"

  tags = {
    Name = "vyanvpc"
  }
}

# Public Subnets in Custom VPC
resource "aws_subnet" "vyanvpc-frontend-1" {
  vpc_id                  = aws_vpc.vyanvpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"

  tags = {
    Name = "vyanvpc-frontend-1"
  }
}

resource "aws_subnet" "vyanvpc-frontend-2" {
  vpc_id                  = aws_vpc.vyanvpc.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = "true"
  availability_zone       = "us-east-1b"

  tags = {
    Name = "vyanvpc-frontend-2"
  }
}

resource "aws_subnet" "vyanvpc-frontend-3" {
  vpc_id                  = aws_vpc.vyanvpc.id
  cidr_block              = "10.0.3.0/24"
  map_public_ip_on_launch = "true"
  availability_zone       = "us-east-1c"

  tags = {
    Name = "vyanvpc-frontend-3"
  }
}

# Private Subnets in Custom VPC
resource "aws_subnet" "vyanvpc-backend-1" {
  vpc_id                  = aws_vpc.vyanvpc.id
  cidr_block              = "10.0.4.0/24"
  map_public_ip_on_launch = false
  availability_zone       = "us-east-1a"

  tags = {
    Name = "vyanvpc-backend-1"
  }
}

resource "aws_subnet" "vyanvpc-backend-2" {
  vpc_id                  = aws_vpc.vyanvpc.id
  cidr_block              = "10.0.5.0/24"
  map_public_ip_on_launch = false
  availability_zone       = "us-east-1b"

  tags = {
    Name = "vyanvpc-backend-2"
  }
}

resource "aws_subnet" "vyanvpc-backend-3" {
  vpc_id                  = aws_vpc.vyanvpc.id
  cidr_block              = "10.0.6.0/24"
  map_public_ip_on_launch = false
  availability_zone       = "us-east-1c"

  tags = {
    Name = "vyanvpc-backend-3"
  }
}

# Custom internet Gateway
resource "aws_internet_gateway" "vyan-gw" {
  vpc_id = aws_vpc.vyanvpc.id

  tags = {
    Name = "vyan-gw"
  }
}

#Routing Table for the Custom VPC
resource "aws_route_table" "vyan-public" {
  vpc_id = aws_vpc.vyanvpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.vyan-gw.id
  }

  tags = {
    Name = "vyan-public-1"
  }
}

resource "aws_route_table_association" "vyan-public-1-a" {
  subnet_id      = aws_subnet.vyanvpc-frontend-1.id
  route_table_id = aws_route_table.vyan-public.id
}

resource "aws_route_table_association" "vyan-public-2-a" {
  subnet_id      = aws_subnet.vyanvpc-frontend-2.id
  route_table_id = aws_route_table.vyan-public.id
}

resource "aws_route_table_association" "vyan-public-3-a" {
  subnet_id      = aws_subnet.vyanvpc-frontend-3.id
  route_table_id = aws_route_table.vyan-public.id
}