# ECR = private Docker image storage
resource "aws_ecr_repository" "tfecr" {
  name                 = "${var.project_name}-app"
  image_tag_mutability = "MUTABLE" # tags like "latest" can be overwritten
  force_delete         = true      # destroy works even with images inside

  image_scanning_configuration {
    scan_on_push = true # scan new images for vulnerabilities
  }
}
