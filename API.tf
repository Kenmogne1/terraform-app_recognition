###############################################
# API Gateway REST API

resource "aws_api_gateway_rest_api" "api" {
  name        = "${var.project_name}-api-${var.environment}"
  description = "REST API for the serverless photo recognition project"
}

# Cognito Authorizer

resource "aws_api_gateway_authorizer" "cognito_auth" {
  name            = "cognito-authorizer"
  rest_api_id     = aws_api_gateway_rest_api.api.id
  identity_source = "method.request.header.Authorization"
  type            = "COGNITO_USER_POOLS"
  provider_arns   = [aws_cognito_user_pool.user_pool.arn]
}

# API RESOURCES : /picture/add, /picture/search, /picture/delete

# /picture
resource "aws_api_gateway_resource" "picture_resource" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "picture"
}

# /picture/add
resource "aws_api_gateway_resource" "add_resource" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_resource.picture_resource.id
  path_part   = "add"
}

# /picture/search
resource "aws_api_gateway_resource" "search_resource" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_resource.picture_resource.id
  path_part   = "search"
}

# /picture/delete
resource "aws_api_gateway_resource" "delete_resource" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_resource.picture_resource.id
  path_part   = "delete"
}

# /picture/add → POST → AddPhotoLambda

resource "aws_api_gateway_method" "add_method" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.add_resource.id
  http_method   = "POST"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito_auth.id
}

resource "aws_api_gateway_integration" "add_integration" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.add_resource.id
  http_method             = aws_api_gateway_method.add_method.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.add_photo.invoke_arn
}

# /picture/search → POST → SearchPhotosLambda
###############################################
# IMPORTANT: This API uses a HEADER "search-key"

resource "aws_api_gateway_method" "search_method" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.search_resource.id
  http_method   = "POST"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito_auth.id

  # We declare the header search-key
  request_parameters = {
    "method.request.header.search-key" = true
  }
}

resource "aws_api_gateway_integration" "search_integration" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.search_resource.id
  http_method             = aws_api_gateway_method.search_method.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.search_photos.invoke_arn

  request_parameters = {
    "integration.request.header.search-key" = "method.request.header.search-key"
  }
}

# /picture/delete → POST → RemovePhotoLambda

resource "aws_api_gateway_method" "delete_method" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.delete_resource.id
  http_method   = "POST"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito_auth.id
}

resource "aws_api_gateway_integration" "delete_integration" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.delete_resource.id
  http_method             = aws_api_gateway_method.delete_method.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.remove_photo.invoke_arn
}


# Deployment


resource "aws_api_gateway_deployment" "deployment" {
  rest_api_id = aws_api_gateway_rest_api.api.id

  depends_on = [
    aws_api_gateway_integration.add_integration,
    aws_api_gateway_integration.search_integration,
    aws_api_gateway_integration.delete_integration
  ]

  lifecycle {
    create_before_destroy = true
  }

  # FORCER LE REDEPLOYMENT À CHAQUE APPLY
  triggers = {
    redeploy = timestamp()
  }
}

resource "aws_api_gateway_stage" "stage" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  deployment_id = aws_api_gateway_deployment.deployment.id
  stage_name    = var.environment
}


# Permissions API Gateway → Lambda


resource "aws_lambda_permission" "api_add" {
  statement_id  = "AllowAPIGatewayInvokeAdd"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.add_photo.function_name
  principal     = "apigateway.amazonaws.com"
}

resource "aws_lambda_permission" "api_search" {
  statement_id  = "AllowAPIGatewayInvokeSearch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.search_photos.function_name
  principal     = "apigateway.amazonaws.com"
}

resource "aws_lambda_permission" "api_delete" {
  statement_id  = "AllowAPIGatewayInvokeDelete"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.remove_photo.function_name
  principal     = "apigateway.amazonaws.com"
}

