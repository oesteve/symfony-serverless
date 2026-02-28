resource "aws_ecr_repository" "repo" {
  name                 = var.project_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = var.project_name
  }
}

resource "null_resource" "docker_push" {
  count = local.build_docker ? 1 : 0

  provisioner "local-exec" {
    command = <<EOT
      set -e
      aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.repo.repository_url}
      docker build -t ${aws_ecr_repository.repo.repository_url}:${local.image_tag} -f ../docker/Dockerfile ..
      docker push ${aws_ecr_repository.repo.repository_url}:${local.image_tag}
    EOT
  }

  triggers = {
    # Redo the push only if any source file changes or the release flag is toggled
    src_hash     = local.src_hash
    build_docker = local.build_docker
  }

  depends_on = [aws_ecr_repository.repo]
}
