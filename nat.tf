#Define External IP 
resource "aws_eip" "vyan-nat" {
}

resource "aws_nat_gateway" "vyan-nat-gw" {
  allocation_id = aws_eip.vyan-nat.id
  subnet_id     = aws_subnet.vyanvpc-frontend-1.id
  depends_on    = [aws_internet_gateway.vyan-gw]
}

resource "aws_route_table" "vyan-private" {
  vpc_id = aws_vpc.vyanvpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.vyan-nat-gw.id
  }

  tags = {
    Name = "vyan-private"
  }
}

# route associations private
resource "aws_route_table_association" "vyan-private-1-a" {
  subnet_id      = aws_subnet.vyanvpc-backend-1.id
  route_table_id = aws_route_table.vyan-private.id
}

resource "aws_route_table_association" "vyan-private-1-b" {
  subnet_id      = aws_subnet.vyanvpc-backend-2.id
  route_table_id = aws_route_table.vyan-private.id
}

resource "aws_route_table_association" "vyan-private-1-c" {
  subnet_id      = aws_subnet.vyanvpc-backend-3.id
  route_table_id = aws_route_table.vyan-private.id
}