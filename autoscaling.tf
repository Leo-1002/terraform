# autoscaling.tf（修正版）
resource "aws_autoscaling_group" "main" {
  name                = "tf-asg"
  min_size            = 1    # 最小实例数
  max_size            = 3    # 最大实例数
  desired_capacity    = 1    # 初始实例数
  vpc_zone_identifier = [aws_subnet.public.id]  # 关联公有子网

  # 使用启动模板创建实例
  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"  # 使用最新版本的启动模板
  }

  # 健康检查（EC2 状态检查）
  health_check_type         = "EC2"  # 仅检查 EC2 实例状态（运行中）
  health_check_grace_period = 300    # 实例启动后 300 秒（5 分钟）内不检查健康状态

  # 标签（可选）
  tag {
    key                 = "Name"
    value               = "tf-asg-instance"
    propagate_at_launch = true  # 标签传播到所有实例
  }
}

# 单独定义 CPU 自动扩缩容策略
resource "aws_autoscaling_policy" "cpu_scaling" {
  name                   = "cpu-target-tracking"
  policy_type            = "TargetTrackingScaling"
  autoscaling_group_name = aws_autoscaling_group.main.name

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 70.0  # CPU 利用率超过 70% 时扩容
  }
}
