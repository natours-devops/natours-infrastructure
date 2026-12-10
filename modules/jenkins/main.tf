# -------------------------
# IAM Role
# -------------------------

resource "aws_iam_role" "jenkins" {
  name = "${var.name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_policy" "jenkins_ecr" {
  name        = "${var.name}-policy"
  description = "Permissions required by Jenkins for ecr service"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },

      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:DescribeRepositories",
          "ecr:UploadLayerPart",
          "ecr:BatchGetImage",
          "ecr:ListImages"
        ]

        Resource = var.ecr_repository_arns
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_policy" "jenkins_ssm" {
  name        = "natours-jenkins-ssm-policy"
  description = "Allow Jenkins to read frontend parameters"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "ssm:GetParameter"
        ]

        Resource = "arn:aws:ssm:us-east-1:772097700150:parameter/natours/frontend/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "jenkins_ecr" {
  role       = aws_iam_role.jenkins.name
  policy_arn = aws_iam_policy.jenkins_ecr.arn
}

resource "aws_iam_role_policy_attachment" "jenkins_ssm" {
  role       = aws_iam_role.jenkins.name
  policy_arn = aws_iam_policy.jenkins_ssm.arn
}

resource "aws_iam_instance_profile" "jenkins" {
  name = "${var.name}-profile"
  role = aws_iam_role.jenkins.name

  tags = var.tags
}


# -------------------------
# Security Group
# -------------------------
resource "aws_security_group" "jenkins" {
  name        = "${var.name}-sg"
  description = "Security group for Jenkins server"
  vpc_id      = var.vpc_id
  
  tags = merge(
  var.tags,
  {
    Name = "${var.name}-sg"
  }
  )
}

resource "aws_vpc_security_group_ingress_rule" "allpw_tls" {
  security_group_id = aws_security_group.jenkins.id

  cidr_ipv4 = var.allowed_cidr
  from_port   = 8080
  to_port     = 8080
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.jenkins.id

  cidr_ipv4 = var.allowed_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_from_alb" {
  security_group_id            = aws_security_group.jenkins.id
  referenced_security_group_id = var.alb_security_group_id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4_jenkins" {
  security_group_id = aws_security_group.jenkins.id
   description = "Allow outbound traffic"

    from_port = 0
    to_port   = 0
    ip_protocol  = "-1"

    cidr_ipv4 = "0.0.0.0/0"
}

# }


# -------------------------
# Jenkins EC2
# -------------------------

resource "aws_instance" "jenkins" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id = var.subnet_id
  
  key_name = var.key_name

  vpc_security_group_ids = [
    aws_security_group.jenkins.id
  ]

  iam_instance_profile = aws_iam_instance_profile.jenkins.name
  associate_public_ip_address = true

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted = true
    delete_on_termination = true
  }

  tags = merge(
    var.tags,
    {
      Name = var.name
    }
  )
}

resource "aws_eip_association" "jenkins" {
  count = var.eip_allocation_id == null ? 0 : 1

  allocation_id       = var.eip_allocation_id
  instance_id         = aws_instance.jenkins.id
  allow_reassociation = false
}

# -------------------------
# Jenkins ALB target group
# -------------------------

resource "aws_lb_target_group" "jenkins" {
  name        = "${var.name}-tg"
  port        = 8080
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    protocol = "HTTP"
    path     = "/login"
    matcher  = "200"
  }

  tags = var.tags
}

resource "aws_lb_target_group_attachment" "jenkins" {
  target_group_arn = aws_lb_target_group.jenkins.arn
  target_id        = aws_instance.jenkins.id
  port             = aws_lb_target_group.jenkins.port
}
