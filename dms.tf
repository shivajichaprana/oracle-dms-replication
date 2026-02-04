# Random string for unique S3 bucket name
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}

# CloudWatch Log Group for DMS
resource "aws_cloudwatch_log_group" "dms_logs" {
  name              = "/aws/dms/oracle-dms-instance"
  retention_in_days = 7

  tags = {
    Name = "dms-logs"
  }
}

# DMS Replication Instance
resource "aws_dms_replication_instance" "oracle_dms_instance" {
  allocated_storage           = 20
  apply_immediately           = true
  auto_minor_version_upgrade  = true
  multi_az                    = false
  publicly_accessible         = false
  replication_instance_class  = var.dms_instance_class
  replication_instance_id     = "oracle-dms-instance"
  replication_subnet_group_id = aws_dms_replication_subnet_group.dms_subnet_group.id

  tags = {
    Name = "oracle-dms-instance"
  }

  depends_on = [aws_cloudwatch_log_group.dms_logs, aws_iam_role_policy_attachment.dms_cloudwatch_logs_policy]
}

# Source Endpoint (Oracle)
resource "aws_dms_endpoint" "oracle_source" {
  endpoint_id   = "oracle-source-endpoint"
  endpoint_type = "source"
  engine_name   = "oracle"
  server_name   = var.oracle_server_ip
  port          = 1521
  database_name = var.oracle_database_name
  username      = "dms_user"
  password      = var.oracle_password

  extra_connection_attributes = "addSupplementalLogging=Y;useLogminerReader=N"

  tags = {
    Name = "oracle-source-endpoint"
  }
}

# S3 Target Bucket
resource "aws_s3_bucket" "dms_target_bucket" {
  bucket        = "oracle-dms-target-${random_string.bucket_suffix.result}"
  force_destroy = true

  tags = {
    Name = "oracle-dms-target"
  }
}

resource "aws_s3_bucket_versioning" "dms_target_versioning" {
  bucket = aws_s3_bucket.dms_target_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "dms_target_encryption" {
  bucket = aws_s3_bucket.dms_target_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "dms_target_pab" {
  bucket = aws_s3_bucket.dms_target_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_dms_endpoint" "s3_target" {
  endpoint_id   = "s3-target-endpoint"
  endpoint_type = "target"
  engine_name   = "s3"

  s3_settings {
    bucket_name             = aws_s3_bucket.dms_target_bucket.bucket
    service_access_role_arn = aws_iam_role.dms_s3_role.arn
    timestamp_column_name   = "dms_timestamp"
  }

  tags = {
    Name = "s3-target-endpoint"
  }
}

# IAM Role for DMS CloudWatch Logs
resource "aws_iam_role" "dms_cloudwatch_logs_role" {
  name = "dms-cloudwatch-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dms.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "dms_cloudwatch_logs_policy" {
  role       = aws_iam_role.dms_cloudwatch_logs_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonDMSCloudWatchLogsRole"
}

# IAM Role for DMS to access S3
resource "aws_iam_role" "dms_s3_role" {
  name = "dms-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dms.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "dms_s3_policy" {
  name = "dms-s3-policy"
  role = aws_iam_role.dms_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.dms_target_bucket.arn,
          "${aws_s3_bucket.dms_target_bucket.arn}/*"
        ]
      }
    ]
  })
}

# DMS Replication Task
resource "aws_dms_replication_task" "oracle_to_s3" {
  migration_type           = "full-load"
  replication_instance_arn = aws_dms_replication_instance.oracle_dms_instance.replication_instance_arn
  replication_task_id      = "oracle-to-s3-task"
  source_endpoint_arn      = aws_dms_endpoint.oracle_source.endpoint_arn
  target_endpoint_arn      = aws_dms_endpoint.s3_target.endpoint_arn

  table_mappings = jsonencode({
    rules = [
      {
        rule-type = "selection"
        rule-id   = "1"
        rule-name = "1"
        object-locator = {
          schema-name = "TESTUSER"
          table-name  = "EMPLOYEES_TEST"
        }
        rule-action = "include"
      }
    ]
  })

  tags = {
    Name = "oracle-to-s3-replication-task"
  }

  depends_on = [
    aws_dms_endpoint.oracle_source,
    aws_dms_endpoint.s3_target,
    aws_iam_role_policy_attachment.dms_cloudwatch_logs_policy
  ]
}