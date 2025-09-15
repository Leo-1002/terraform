# launch_template.tf（完整修正版）
# 1. 添加缺失的数据资源：获取最新的 Amazon Linux 2 镜像
data "aws_ami" "amazon_linux_2" {
  most_recent = true   # 选择最新的镜像
  owners      = ["amazon"]  # 仅使用 Amazon 官方镜像

  filter {
    name   = "name"    # 过滤镜像名称
    values = ["amzn2-ami-hvm-*-x86_64-ebs"]  # 官方镜像命名格式
  }
}

# 2. 定义 EC2 启动模板
resource "aws_launch_template" "main" {
  name_prefix   = "tf-instance-template"
  image_id      = data.aws_ami.amazon_linux_2.id  # 使用数据资源获取的镜像 ID
  instance_type = var.instance_type
  key_name      = var.key_pair_name

  # 根硬盘配置（30GB gp3）
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size = 30
      volume_type = "gp3"
    }
  }

  # 使用正确的安全组参数名
  vpc_security_group_ids = [aws_security_group.instance_sg.id]  # 正确参数名！

  network_interfaces {
    associate_public_ip_address = true
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "tf-asg-instance"
    }
  }

  monitoring {
    enabled = true
  }
}
