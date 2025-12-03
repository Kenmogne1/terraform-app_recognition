output "api_url" {
  description = "Base URL of the API Gateway deployment"
  value       = aws_api_gateway_stage.stage.invoke_url
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket where images are stored"
  value       = aws_s3_bucket.images.bucket
}

output "opensearch_endpoint" {
  description = "OpenSearch domain endpoint"
  value       = aws_opensearch_domain.search.endpoint
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = aws_cognito_user_pool.user_pool.id
}

output "cognito_client_id" {
  description = "Cognito App Client ID"
  value       = aws_cognito_user_pool_client.client.id
}

output "lambda_add_photo_name" {
  value = aws_lambda_function.add_photo.function_name
}

output "lambda_search_photos_name" {
  value = aws_lambda_function.search_photos.function_name
}

output "lambda_remove_photo_name" {
  value = aws_lambda_function.remove_photo.function_name
}
