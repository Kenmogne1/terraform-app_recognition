# IAM Rule share for the 3 Lambdas

resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-lambda-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}


# Permissions CloudWatch Logs 

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}


# Personnality policities for S3, Rekognition, OpenSearch

resource "aws_iam_policy" "lambda_policy" {
  name = "${var.project_name}-lambda-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [

      # S3 : read/write/delete objects
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ],
        Resource = "arn:aws:s3:::${aws_s3_bucket.images.bucket}/*"
      },

      # Rekognition
      {
        Effect = "Allow",
        Action = [
          "rekognition:DetectLabels",
          "rekognition:DetectText"
        ],
        Resource = "*"
      },

      # OpenSearch actions
      {
        Effect = "Allow",
        Action = [
          "es:ESHttpPost",
          "es:ESHttpPut",
          "es:ESHttpGet",
          "es:ESHttpDelete"
        ],
        Resource = "${aws_opensearch_domain.search.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_custom" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}


# Lambda AddPhoto

resource "aws_lambda_function" "add_photo" {
  function_name = "${var.project_name}-add-photo-${var.environment}"

  filename = "${path.module}/lambda/app.jar"
  runtime  = var.lambda_runtime
  handler  = "com.budilov.AddPhotoLambda"
  role     = aws_iam_role.lambda_role.arn

  timeout     = 30
  memory_size = 1024

  source_code_hash = filebase64sha256("${path.module}/lambda/app.jar")

  environment {
    variables = {
      ES_SERVICE_URL  = "https://${aws_opensearch_domain.search.endpoint}"
      COGNITO_POOL_ID = aws_cognito_identity_pool.identity_pool.id
      USER_POOL_ID    = aws_cognito_user_pool.user_pool.id
      ACCOUNT_NUMBER  = data.aws_caller_identity.current.account_id
      BUCKET_NAME     = aws_s3_bucket.images.bucket

    }
  }
}


# Lambda RemovePhoto

resource "aws_lambda_function" "remove_photo" {
  function_name = "${var.project_name}-remove-photo-${var.environment}"

  filename = "${path.module}/lambda/app.jar"
  runtime  = var.lambda_runtime
  handler  = "com.budilov.RemovePhotoLambda"
  role     = aws_iam_role.lambda_role.arn

  timeout     = 30
  memory_size = 1024

  source_code_hash = filebase64sha256("${path.module}/lambda/app.jar")

  environment {
    variables = {
      ES_SERVICE_URL  = "https://${aws_opensearch_domain.search.endpoint}"
      COGNITO_POOL_ID = aws_cognito_identity_pool.identity_pool.id
      USER_POOL_ID    = aws_cognito_user_pool.user_pool.id
      ACCOUNT_NUMBER  = data.aws_caller_identity.current.account_id
      BUCKET_NAME     = aws_s3_bucket.images.bucket
    }
  }
}


# Lambda SearchPhotos

resource "aws_lambda_function" "search_photos" {
  function_name = "${var.project_name}-search-photos-${var.environment}"

  filename = "${path.module}/lambda/app.jar"
  runtime  = var.lambda_runtime
  handler  = "com.budilov.SearchPhotosHandler"
  role     = aws_iam_role.lambda_role.arn

  timeout     = 30
  memory_size = 1024

  source_code_hash = filebase64sha256("${path.module}/lambda/app.jar")

  environment {
    variables = {
      ES_SERVICE_URL  = "https://${aws_opensearch_domain.search.endpoint}"
      COGNITO_POOL_ID = aws_cognito_identity_pool.identity_pool.id
      USER_POOL_ID    = aws_cognito_user_pool.user_pool.id
      ACCOUNT_NUMBER  = data.aws_caller_identity.current.account_id
      BUCKET_NAME     = aws_s3_bucket.images.bucket
    }
  }
}
