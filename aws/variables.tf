variable "aws_region" {
  description = "AWS region for deployments"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "A project name for naming resources"
  type        = string
  default     = "php-lambda-docker"
}

locals {
  changelog = file("../CHANGELOG.md")
  # Check if [release:build_docker] is present in the Unreleased section of CHANGELOG.md
  # We look for the section starting with ## [Unreleased] up to the next version header
  unreleased_section = split("## [", local.changelog)[1]
  build_docker       = length(regexall("\\[release:build_docker\\]", local.unreleased_section)) > 0
  deploy_api_gateway = length(regexall("\\[release:deploy_api_gateway\\]", local.unreleased_section)) > 0

  # Hash all source files and CHANGELOG.md to trigger a rebuild
  # We include src, config, public, docker directory and CHANGELOG.md
  src_hash = sha1(join("", [
    for f in fileset("../", "{src,config,public,docker}/**") : filemd5("../${f}")
  ], [filemd5("../CHANGELOG.md")]))

  # Use the build date as the Docker image tag
  # We use time_static to ensure the tag only changes when a rebuild is triggered.
  image_tag = formatdate("YYYYMMDD-hhmmss", time_static.build_time.rfc3339)
}
