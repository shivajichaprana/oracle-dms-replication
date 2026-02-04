output "dms_replication_instance_arn" {
  description = "DMS replication instance ARN"
  value       = aws_dms_replication_instance.oracle_dms_instance.replication_instance_arn
}

output "oracle_source_endpoint_arn" {
  description = "Oracle source endpoint ARN"
  value       = aws_dms_endpoint.oracle_source.endpoint_arn
}

output "s3_target_endpoint_arn" {
  description = "S3 target endpoint ARN"
  value       = aws_dms_endpoint.s3_target.endpoint_arn
}

output "s3_target_bucket" {
  description = "S3 target bucket name"
  value       = aws_s3_bucket.dms_target_bucket.bucket
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for DMS monitoring"
  value       = aws_cloudwatch_log_group.dms_logs.name
}

output "replication_task_arn" {
  description = "DMS replication task ARN"
  value       = aws_dms_replication_task.oracle_to_s3.replication_task_arn
}