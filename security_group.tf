#Security Group for vyanvpc
resource "aws_security_group" "allow-vyan-ssh" {
  vpc_id      = aws_vpc.vyanvpc.id
  name        = "allow-vyan-ssh"
  description = "security group that allows ssh connection"

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-vyan-ssh"
  }
}

# Security Group for Backend Express.js (port 4000)
resource "aws_security_group" "allow-backend-express" {
  vpc_id      = aws_vpc.vyanvpc.id
  name        = "allow-backend-express"
  description = "Allow inbound traffic to Express.js backend on port 4000"

  ingress {
    from_port   = 4000
    to_port     = 4000
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-backend-express"
  }
}

# Security Group for Frontend React.js (port 3000)
resource "aws_security_group" "allow-frontend-react" {
  vpc_id      = aws_vpc.vyanvpc.id
  name        = "allow-frontend-react"
  description = "Allow inbound traffic to React.js frontend on port 3000"

  ingress {
    from_port   = 3000
    to_port     = 3000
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
    Name = "allow-frontend-react"
  }
}

# Security Group for Python app (port 8000)
resource "aws_security_group" "allow-python-app" {
  vpc_id      = aws_vpc.vyanvpc.id
  name        = "allow-python-app"
  description = "Allow inbound traffic to Python app on port 8000"

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-python-app"
  }
}

# Security Group for MongoDB (port 27017)
resource "aws_security_group" "allow-mongodb" {
  vpc_id      = aws_vpc.vyanvpc.id
  name        = "allow-mongodb"
  description = "Allow inbound traffic to MongoDB on port 27017 within VPC"

  ingress {
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-mongodb"
  }
}
