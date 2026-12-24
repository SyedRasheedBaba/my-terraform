
resource "aws_vpc" "teravpc" {
  cidr_block = local.vpc.vpccidr

  tags = {
    Name = local.vpc.vpcname
  }
}

resource "aws_subnet" "subnets" {
  count = local.subnet_count

  vpc_id            = aws_vpc.teravpc.id
  cidr_block        = local.subnet.subnetcidr[count.index]
  availability_zone = local.subnet.subnetaz[count.index]

  tags = {
    Name = local.subnet.subnetname[count.index]
  }
}

resource "aws_internet_gateway" "my-internet" {
  vpc_id = aws_vpc.teravpc.id

  tags = {
    Name = "my-gateway"
  }
}

resource "aws_route_table" "my-route-table" {
  vpc_id = aws_vpc.teravpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my-internet.id
  }

  tags = {
    Name = "tera-route-table"
  }
}

resource "aws_route_table_association" "my-association" {
  count = local.subnet_count

  route_table_id = aws_route_table.my-route-table.id
  subnet_id      = aws_subnet.subnets[count.index].id
}

resource "aws_security_group" "my-sg" {
  name        = "myown-sg"
  description = "my"
  vpc_id      = aws_vpc.teravpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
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
    Name = "myown-sg"
  }
}

resource "aws_key_pair" "my-key" {
  key_name   = "myown-key"
  public_key = file("C:/Users/Venkata Siva Reddy/.ssh/id_rsa.pub")
}

resource "aws_instance" "my-instance" {
  ami                         = "ami-051e7e5ff9c53105f"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.subnets[0].id
  key_name                    = aws_key_pair.my-key.key_name
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.my-sg.id
  ]

  tags = {
    Name = "myec2"
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [tags]
    prevent_destroy       = true
  }
}

resource "null_resource" "copy_file" {

  triggers = {
    instance_id = aws_instance.my-instance.id
    build_id    = "1.5"
  }

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("C:/Users/Venkata Siva Reddy/.ssh/id_rsa")
    host        = aws_instance.my-instance.public_ip
  }

  provisioner "file" {
    source      = "${path.module}/index.html"
    destination = "/tmp/index.html"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y nginx",
      "sudo cp /tmp/index.html /var/www/html/index.html",
      "sudo systemctl enable nginx",
      "sudo systemctl restart nginx"
    ]
  }

  depends_on = [
    aws_route_table_association.my-association
  ]
}
