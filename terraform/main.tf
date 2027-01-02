terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }

  backend "s3" {
    # 2단계에서 만든 S3 버킷 이름과 일치시킵니다.
    bucket       = "lab18-tfstate-yanggihoon"
    key          = "lab18/terraform.tfstate"
    region       = "ap-northeast-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-northeast-2"
}

# 기존 기본 VPC와 가용 영역별 기본 서브넷을 조회합니다.
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
  lifecycle {
    postcondition {
      condition     = length(self.ids) > 0
      error_message = "서울 리전 기본 VPC에 기본 서브넷이 없습니다."
    }
  }
}

# Docker 이미지를 저장할 전용 리포지토리
resource "aws_ecr_repository" "app" {
  name = "lab18-api"
}

# Fargate 태스크를 실행할 ECS 클러스터
resource "aws_ecs_cluster" "app" {
  name = "lab18-cluster"
}

# FastAPI 접속용 보안 그룹
resource "aws_security_group" "app" {
  name        = "lab18-api-sg"
  description = "FastAPI access for lab18"
  vpc_id      = data.aws_vpc.default.id

  # CodeBuild IAM 정책의 생성 조건에 필요한 태그
  tags = {
    Project = "lab18"
  }

  ingress {
    description = "Lab only - public FastAPI on TCP 8000"
    protocol    = "tcp"
    from_port   = 8000
    to_port     = 8000
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 다음 단계의 buildspec.yml에서 terraform output으로 읽습니다.
output "repository_url" {
  value = aws_ecr_repository.app.repository_url
}

output "cluster_name" {
  value = aws_ecs_cluster.app.name
}

output "security_group_id" {
  value = aws_security_group.app.id
}

output "subnet_ids" {
  value = sort(data.aws_subnets.default.ids)
}
