terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

variable "name" {
  type = string
}

variable "lambda_zip" {
  type = string
}

resource "aws_s3_bucket" "intake" {
  bucket = "${var.name}-intake"
}

resource "aws_dynamodb_table" "uploads" {
  name         = "${var.name}-uploads"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "object_id"

  attribute {
    name = "object_id"
    type = "S"
  }
}

resource "aws_iam_role" "intake" {
  name = "${var.name}-intake"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "write_upload_record" {
  role = aws_iam_role.intake.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "dynamodb:PutItem"
      Resource = aws_dynamodb_table.uploads.arn
    }]
  })
}

resource "aws_lambda_function" "intake" {
  function_name = "${var.name}-intake"
  role          = aws_iam_role.intake.arn
  runtime       = "nodejs24.x"
  handler       = "app/lambda.handler"
  filename      = var.lambda_zip

  environment {
    variables = {
      UPLOADS_TABLE = aws_dynamodb_table.uploads.name
    }
  }
}

resource "aws_lambda_permission" "allow_uploads" {
  statement_id  = "AllowUploads"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.intake.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.intake.arn
}

resource "aws_s3_bucket_notification" "uploads" {
  bucket = aws_s3_bucket.intake.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.intake.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_uploads]
}
