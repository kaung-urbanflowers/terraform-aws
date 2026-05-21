# =========================================================
# Security Groups
# =========================================================

resource "aws_security_group" "ec2_sg" {
  name        = "${var.project_name}-ec2-sg"
  description = "Plain EC2 security group"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ec2_ssh" {
  security_group_id = aws_security_group.ec2_sg.id
  description       = "SSH"
  cidr_ipv4         = var.allowed_ssh_ip
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_http" {
  security_group_id = aws_security_group.ec2_sg.id
  description       = "HTTP"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_https" {
  security_group_id = aws_security_group.ec2_sg.id
  description       = "HTTPS"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "ec2_all" {
  security_group_id = aws_security_group.ec2_sg.id
  description       = "Allow all outbound"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "postgres_sg" {
  name        = "${var.project_name}-postgres-sg"
  description = "PostgreSQL EC2 security group"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "${var.project_name}-postgres-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "postgres_ssh" {
  security_group_id = aws_security_group.postgres_sg.id
  description       = "SSH"
  cidr_ipv4         = var.allowed_ssh_ip
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "postgres_db" {
  security_group_id = aws_security_group.postgres_sg.id
  description       = "PostgreSQL"
  cidr_ipv4         = var.allowed_postgres_ip
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "postgres_all" {
  security_group_id = aws_security_group.postgres_sg.id
  description       = "Allow all outbound"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# =========================================================
# EC2 Instance (plain)
# =========================================================

resource "aws_instance" "ec2" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt upgrade -y
              apt install -y nginx curl

              systemctl enable nginx
              systemctl start nginx

              # Install nvm + Node.js + pm2 for ubuntu user
              su - ubuntu -c '
                export NVM_DIR="$HOME/.nvm"
                curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
                . "$NVM_DIR/nvm.sh"
                nvm install --lts
                nvm use --lts
                nvm alias default lts/*
                npm install -g pm2
                pm2 startup systemd -u ubuntu --hp /home/ubuntu
              '
              EOF

  tags = {
    Name = "${var.project_name}-ec2"
  }
}

resource "aws_eip" "ec2_eip" {
  instance = aws_instance.ec2.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-ec2-eip"
  }
}

# =========================================================
# EC2 Instance with PostgreSQL
# =========================================================

resource "aws_instance" "postgres" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.db_instance_type
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.postgres_sg.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_size = var.db_volumne_size
    volume_type = var.db_volumme_type
  }

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt upgrade -y
              apt install -y postgresql postgresql-contrib
              systemctl enable postgresql

              PG_VERSION=$(ls /etc/postgresql/ | head -n 1)
              sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/g" \
              /etc/postgresql/$PG_VERSION/main/postgresql.conf
              echo "host all all 0.0.0.0/0 md5" >> /etc/postgresql/$PG_VERSION/main/pg_hba.conf

              systemctl restart postgresql

              sudo -u postgres psql <<SQL
              CREATE USER ${var.db_user} WITH ENCRYPTED PASSWORD '${var.db_password}';
              CREATE DATABASE ${var.db_name};
              GRANT ALL PRIVILEGES ON DATABASE ${var.db_name} TO ${var.db_user};
              SQL
              EOF

  tags = {
    Name = "${var.project_name}-postgres"
  }
}

resource "aws_eip" "postgres_eip" {
  instance = aws_instance.postgres.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-postgres-eip"
  }
}

# =========================================================
# Outputs
# =========================================================

output "ec2_public_ip" {
  value = aws_eip.ec2_eip.public_ip
}

output "postgres_public_ip" {
  value = aws_eip.postgres_eip.public_ip
}

output "postgres_connection" {
  value     = "postgresql://${var.db_user}:${var.db_password}@${aws_eip.postgres_eip.public_ip}:5432/${var.db_name}"
  sensitive = true
}
