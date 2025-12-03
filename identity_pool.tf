
resource "aws_cognito_identity_pool" "identity_pool" {
  identity_pool_name               = "${var.project_name}-${var.environment}-identity-pool"
  allow_unauthenticated_identities = true

  cognito_identity_providers {
    provider_name = aws_cognito_user_pool.user_pool.endpoint
    client_id     = aws_cognito_user_pool_client.client.id
  }
}

# IAM Roles for Identity Pool

data "aws_iam_policy_document" "authenticated_role_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = ["cognito-identity.amazonaws.com"]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "cognito-identity.amazonaws.com:aud"
      values   = [aws_cognito_identity_pool.identity_pool.id]
    }

    condition {
      test     = "ForAnyValue:StringLike"
      variable = "cognito-identity.amazonaws.com:amr"
      values   = ["authenticated"]
    }
  }
}

resource "aws_iam_role" "authenticated_role" {
  name               = "${var.project_name}-${var.environment}-authenticated-role"
  assume_role_policy = data.aws_iam_policy_document.authenticated_role_assume.json
}


##########################
# Unauthenticated Role
##########################

data "aws_iam_policy_document" "unauthenticated_role_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = ["cognito-identity.amazonaws.com"]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "cognito-identity.amazonaws.com:aud"
      values   = [aws_cognito_identity_pool.identity_pool.id]
    }

    condition {
      test     = "ForAnyValue:StringLike"
      variable = "cognito-identity.amazonaws.com:amr"
      values   = ["unauthenticated"]
    }
  }
}

resource "aws_iam_role" "unauthenticated_role" {
  name               = "${var.project_name}-${var.environment}-unauthenticated-role"
  assume_role_policy = data.aws_iam_policy_document.unauthenticated_role_assume.json
}

# IAM Policies for S3 upload & Rekognition

data "aws_iam_policy_document" "authenticated_policies" {
  statement {
    effect  = "Allow"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.images.arn,
      "${aws_s3_bucket.images.arn}/*"
    ]
  }

  statement {
    effect    = "Allow"
    actions   = ["rekognition:*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "authenticated_policy" {
  name   = "${var.project_name}-${var.environment}-authenticated-policy"
  policy = data.aws_iam_policy_document.authenticated_policies.json
}

resource "aws_iam_role_policy_attachment" "authenticated_policy_attach" {
  role       = aws_iam_role.authenticated_role.name
  policy_arn = aws_iam_policy.authenticated_policy.arn
}

# Attach IAM roles to Identity Pool

resource "aws_cognito_identity_pool_roles_attachment" "identity_pool_roles" {
  identity_pool_id = aws_cognito_identity_pool.identity_pool.id

  roles = {
    "authenticated"   = aws_iam_role.authenticated_role.arn
    "unauthenticated" = aws_iam_role.unauthenticated_role.arn
  }
}

# Outputs

output "identity_pool_id" {
  value = aws_cognito_identity_pool.identity_pool.id
}

output "authenticated_role_arn" {
  value = aws_iam_role.authenticated_role.arn
}

output "unauthenticated_role_arn" {
  value = aws_iam_role.unauthenticated_role.arn
}
