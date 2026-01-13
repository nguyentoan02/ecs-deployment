#!/bin/bash
set -e # Dừng lại nếu có lỗi

BUCKET="flexiblejob-terraform-state"
REGION="ap-southeast-1"

echo ">>> Kiểm tra Cloud Infrastructure..."

# 1. Tự tạo S3 Bucket lưu State nếu chưa có
if ! aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" --create-bucket-configuration LocationConstraint="$REGION"
    aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
    echo "✔ Đã tạo S3 Bucket: $BUCKET"
fi

# 2. Khởi tạo Terraform
cd infrastructure
terraform init -backend-config=../global/backend.hcl

# 3. Triển khai
terraform apply -var-file=../envs/prod.tfvars -auto-approve

echo "🚀 HẠ TẦNG ĐÃ SẴN SÀNG TẠI https://flexiblejob.site"