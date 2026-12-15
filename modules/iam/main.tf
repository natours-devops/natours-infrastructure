data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}


// ROLE 1:  EKS Cluster Role
resource "aws_iam_role" "cluster_role" {
  name = "${var.cluster_name}-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = { Name = "${var.cluster_name}-cluster-role" }
}

resource "aws_iam_role_policy_attachment" "cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.cluster_role.name
}


// ROLE 2: EKS Node Role
resource "aws_iam_role" "node_role" {
  name = "${var.cluster_name}-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = { Name = "${var.cluster_name}-node-role" }
}

resource "aws_iam_role_policy_attachment" "node_worker_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.node_role.name
}

resource "aws_iam_role_policy_attachment" "node_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.node_role.name
}

resource "aws_iam_role_policy_attachment" "node_ecr_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.node_role.name
}

resource "aws_iam_role_policy_attachment" "node_cloudwatch_policy" {
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  role       = aws_iam_role.node_role.name
}


/* --------------------------
ROLE 3: ALB Controller Role
Method: EKS Pod Identity
Attaches to: kube-system/aws-load-balancer-controller
-----------------------------*/

resource "aws_iam_role" "alb_controller" {
  name               = "${var.cluster_name}-alb-controller-role"
  assume_role_policy =  data.aws_iam_policy_document.assume_role.json
  tags               = { Name = "${var.cluster_name}-alb-controller-role" }
}

resource "aws_iam_policy" "alb_controller" {
  name        = "${var.cluster_name}-alb-controller-policy"
  description = "Allows ALB controller to manage load balancers"

  
  policy = file("${path.module}/policies/alb-controller-iam-policy.json")
}

resource "aws_iam_role_policy_attachment" "alb_controller" {
  policy_arn = aws_iam_policy.alb_controller.arn
  role       = aws_iam_role.alb_controller.name
}

/*-----------------------
ROLE 4: Booking Service Role
Method: EKS Pod Identity
Attaches to: default/booking-service-sa
Permission: SQS publish only
--------------------------*/
resource "aws_iam_policy" "booking_sqs" {
  name        = "${var.cluster_name}-booking-sqs-policy"
  description = "Allows booking service to publish to SQS"

  policy = templatefile("${path.module}/policies/booking-sqs-iam-policy.json.tftpl", {
    queue_arn = var.sqs_queue_arn
  })
}

resource "aws_iam_role" "booking_service" {
  name               = "${var.cluster_name}-booking-service-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = { Name = "${var.cluster_name}-booking-service-role" }
}

resource "aws_iam_role_policy_attachment" "booking_sqs" {
  policy_arn = aws_iam_policy.booking_sqs.arn
  role       = aws_iam_role.booking_service.name
}

resource "aws_iam_role_policy_attachment" "booking_secrets" {
  policy_arn = aws_iam_policy.secrets_manager.arn  
  role       = aws_iam_role.booking_service.name   
}


/*---------------------------------
ROLE 5: Notification Service Role
Method: EKS Pod Identity
Attaches to: default/notification-service-sa
permission: SQS consume + delete
----------------------------------*/
resource "aws_iam_policy" "notification_sqs" {
  name        = "${var.cluster_name}-notification-sqs-policy"
  description = "Allows notification service to consume from SQS"

  policy = templatefile("${path.module}/policies/notification-sqs-iam-policy.json.tftpl", {
    queue_arns = [var.sqs_queue_arn, var.sqs_dlq_arn]
  })
}

resource "aws_iam_role" "notification_service" {
  name               = "${var.cluster_name}-notification-service-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = { Name = "${var.cluster_name}-notification-service-role" }
}

resource "aws_iam_role_policy_attachment" "notification_sqs" {
  policy_arn = aws_iam_policy.notification_sqs.arn
  role       = aws_iam_role.notification_service.name
}

resource "aws_iam_role_policy_attachment" "notification_secrets" {
  policy_arn = aws_iam_policy.secrets_manager.arn
  role       = aws_iam_role.notification_service.name 
}

/*
ROLE 6: All Services Role
Method: EKS Pod Identity
Attaches to: default/backend-services-sa
Permission: Secrets Manager read
*/
resource "aws_iam_policy" "secrets_manager" {
  name        = "${var.cluster_name}-secrets-manager-policy"
  description = "Allows all services to read secrets from Secrets Manager"

  policy = templatefile("${path.module}/policies/secrets-manager-iam-policy.json.tftpl", {
    secret_arn = "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:natours-prod-X8YUBQ"
  })
}

resource "aws_iam_role" "backend_services" {
  name               = "${var.cluster_name}-backend-services-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = { Name = "${var.cluster_name}-backend-services-role" }
}

resource "aws_iam_role_policy_attachment" "all_services_secrets" {
  policy_arn = aws_iam_policy.secrets_manager.arn
  role       = aws_iam_role.backend_services.name
}

/*-------------------
Role 7: for the external_DNS
----------------------*/
resource "aws_iam_role" "external_dns" {
  name               = "${var.cluster_name}-external-dns-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_policy" "external_dns" {
  name = "route53-application-aliases"

  policy = templatefile("${path.module}/policies/external-dns-iam-policy.json.tftpl", {
    zone_arn = var.external_dns.zone_arn
    record_names = concat(
      var.external_dns.record_names,
      [for name in var.external_dns.record_names : "${replace(var.external_dns.txt_prefix, "%%{record_type}", "a")}${name}"],
    )
  })
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  policy_arn = aws_iam_policy.external_dns.arn
  role       = aws_iam_role.external_dns.name
}