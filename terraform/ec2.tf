# Configure AWS Provider
provider "aws" {
  region = "ap-south-1" # Change to your preferred region
}

# Log segregation Node (ELK)
resource "aws_instance" "elk" {
  ami                    = "ami-0f559c3642608c138"
  instance_type          = "m7i-flex.large"
  count                  = 1
  key_name               = "Pathnex-ec2-key"  # Change according to your pem file
  subnet_id              = "subnet-060e30fbb2ffaa857" # Change according to your subnet
  vpc_security_group_ids = ["sg-006c76c984d9e1309"]   # Change according to your SG

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "elk-node"
    Role = "elk"
  }
}

# Client Nodes (where logs are generated)
resource "aws_instance" "clients" {
  ami                    = "ami-0f559c3642608c138"
  instance_type          = "m7i-flex.large"
  count                  = 2
  key_name               = "Pathnex-ec2-key"  # Change according to your pem file
  subnet_id              = "subnet-060e30fbb2ffaa857" # Change according to your subnet
  vpc_security_group_ids = ["sg-006c76c984d9e1309"]   # Change according to your SG

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "client-node-${count.index}"
    Role = "client"
  }
}

output "elk_public_ip" {
  value = aws_instance.elk[0].public_ip
}

output "elk_private_ip" {
  value = aws_instance.elk[0].private_ip
}

output "client_public_ips" {
  value = aws_instance.clients[*].public_ip
}

output "client_private_ips" {
  value = aws_instance.clients[*].private_ip
}