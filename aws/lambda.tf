resource "aws_lambda_function" "function" {
  function_name = var.project_name
  role          = aws_iam_role.lambda_role.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.repo.repository_url}:${local.image_tag}"

  # Force update when docker push happens
  environment {
    variables = {
      IMAGE_HASH = local.src_hash
    }
  }

  memory_size = 512
  timeout     = 30

  architectures = ["arm64"]

  # This depends on null_resource.docker_push being complete
  # so the image is definitely in ECR before Lambda is created/updated.
  depends_on = [null_resource.docker_push]
}

resource "aws_lambda_function_url" "url" {
  count              = local.deploy_api_gateway ? 0 : 1
  function_name      = aws_lambda_function.function.function_name
  authorization_type = "NONE"
}
