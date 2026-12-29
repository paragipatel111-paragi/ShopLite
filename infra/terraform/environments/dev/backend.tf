# Optional production backend. Uncomment after creating the S3 bucket.
# terraform {
#   backend "s3" {
#     bucket       = "YOUR-TERRAFORM-STATE-BUCKET"
#     key          = "shoplite/ENV/terraform.tfstate"
#     region       = "ap-south-1"
#     encrypt      = true
#     use_lockfile = true
#   }
# }
# Keep local state for LocalStack practice. Never commit *.tfstate files.
