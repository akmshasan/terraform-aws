output "bucket_id" {
  description = "ID of the log archive S3 bucket"
  value       = aws_s3_bucket.log_archive.id
}

output "bucket_arn" {
  description = "ARN of the log archive S3 bucket"
  value       = aws_s3_bucket.log_archive.arn
}

output "bucket_name" {
  description = "Name of the log archive S3 bucket"
  value       = aws_s3_bucket.log_archive.bucket
}
