terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }
}
provider "aws" { region = "ap-south-1" }

variable "github_repo" { default = "KartikSharma0609/devops-observability-gitops" }

resource "aws_ecr_repository" "svc" {
  for_each             = toset(["orders", "payments"])
  name                 = "shopflow/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
  image_scanning_configuration { scan_on_push = true }
}

resource "aws_ecr_lifecycle_policy" "keep5" {
  for_each   = aws_ecr_repository.svc
  repository = each.value.name
  policy = jsonencode({ rules = [{
    rulePriority = 1, description = "keep last 5",
    selection = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 5 },
    action = { type = "expire" } }] })
}

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

resource "aws_iam_role" "gha" {
  name = "github-actions-ecr-push"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow", Action = "sts:AssumeRoleWithWebIdentity",
      Principal = { Federated = data.aws_iam_openid_connect_provider.github.arn },
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub" = "repo:KartikSharma0609@178472447/devops-observability-gitops@1461414785:ref:refs/heads/main"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "push" {
  role = aws_iam_role.gha.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      { Effect = "Allow", Action = "ecr:GetAuthorizationToken", Resource = "*" },
      { Effect = "Allow",
        Action = ["ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload", "ecr:UploadLayerPart",
                  "ecr:CompleteLayerUpload", "ecr:PutImage", "ecr:BatchGetImage"],
        Resource = [for r in aws_ecr_repository.svc : r.arn] }
    ]
  })
}

output "role_arn" { value = aws_iam_role.gha.arn }
