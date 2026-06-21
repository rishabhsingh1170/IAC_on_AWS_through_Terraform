output "my_s3_bucket_name" {
  value = aws_s3_bucket.s3_bucket.bucket
}

output "s3_bucket_obj_id" {
  value = aws_s3_object.my_obj.key
}

output "s3_bucket_id"{
  value = aws_s3_bucket.s3_bucket.id
}

output "s3_bucket_arn"{
  value = aws_s3_bucket.s3_bucket.arn
}

output "s3_bucket_regional_domain_name"{
  value = aws_s3_bucket.s3_bucket.bucket_regional_domain_name

}

