terraform {
  backend "s3" {
    bucket = "<YOUR_S3_BUCKET_NAME>" # Replace with your securely configured S3 bucket name
    key    = "terraform/vpc"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.AWS_REGION
}