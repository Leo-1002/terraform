# network.tf（完整版，包含所有网络资源）
# 1. 定义 VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"  # VPC 的 CIDR 块（可自定义）
  enable_dns_support   = true  # 启用 DNS 解析（如解析 EC2 内网域名）
  enable_dns_hostnames = true  # 启用 DNS 主机名（实例自动获取域名）
  tags = {
    Name = "tf-vpc"
  }
}

# 2. 定义公有子网（用于实例公网访问）
resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id  # 关联 VPC
  cidr_block        = "10.0.1.0/24"  # 子网的 CIDR 块（可自定义）
  availability_zone = "cn-northwest-1a"  # 替换为你的可用区（如宁夏区可用区 a）
  map_public_ip_on_launch = true  # 实例启动时自动分配公网 IP（与 launch_template 的 associate_public_ip_address 二选一）
  tags = {
    Name = "public-subnet"
  }
}

# 3. 定义互联网网关（用于子网访问公网）
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id  # 关联 VPC
  tags = {
    Name = "main-igw"
  }
}

# 4. 定义路由表（关联互联网网关）
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id  # 关联 VPC

  # 路由规则：所有公网流量（0.0.0.0/0）通过互联网网关转发
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id  # 路由到互联网网关
  }

  tags = {
    Name = "public-route-table"
  }
}

# 5. 关联子网与路由表（使子网内的实例能访问公网）
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id  # 关联公有子网
  route_table_id = aws_route_table.public.id  # 关联路由表
}

# 6. 定义安全组（控制实例的网络访问权限）
resource "aws_security_group" "instance_sg" {
  name        = "instance-sg"
  description = "允许 SSH、HTTP、HTTPS 访问"
  vpc_id      = aws_vpc.main.id  # 关联 VPC（必须！）

  # 入站规则（允许外部访问）
  ingress {
    from_port   = 22    # SSH
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # 测试用（允许所有 IP），生产环境建议替换为你的公网 IP（如 "123.123.123.123/32"）
  }

  ingress {
    from_port   = 80    # HTTP
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443   # HTTPS
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # 出站规则（允许实例访问所有外部服务）
  egress {
    from_port   = 0    # 所有端口
    to_port     = 0
    protocol    = "-1"  # 所有协议
    cidr_blocks = ["0.0.0.0/0"]  # 所有 IP
  }

  tags = {
    Name = "instance-sg"
  }
}
