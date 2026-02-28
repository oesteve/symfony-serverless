output "ecr_repository_url" {
  description = "The URL of the ECR repository"
  value       = aws_ecr_repository.repo.repository_url
}

output "lambda_function_arn" {
  description = "The ARN of the Lambda function"
  value       = aws_lambda_function.function.arn
}

output "lambda_function_url" {
  description = "The public URL for the Lambda function"
  value       = !local.deploy_api_gateway ? aws_lambda_function_url.url[0].function_url : null
}

output "api_gateway_url" {
  description = "The URL of the API Gateway"
  value       = local.deploy_api_gateway ? "${aws_api_gateway_stage.prod[0].invoke_url}/" : null
}
