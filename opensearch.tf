resource "aws_opensearch_domain" "search" {
  domain_name = "recognsearch"

  engine_version = "OpenSearch_1.3" # Version compatible du repo

  cluster_config {
    instance_type          = "t3.small.search"
    instance_count         = 1
    zone_awareness_enabled = false
  }

  ebs_options {
    ebs_enabled = true
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}


resource "aws_opensearch_domain_policy" "search_policy" {

  domain_name = aws_opensearch_domain.search.domain_name

  access_policies = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          AWS = [
            aws_iam_role.lambda_role.arn # Autorise la Lambda
          ]
        },
        Action = "es:*",

        Resource = "${aws_opensearch_domain.search.arn}/*"
      }
    ]
  })
}

# Données du compte AWS (nécessaire pour access policy)
data "aws_caller_identity" "current" {}



