resource "aws_s3_bucket" "s3_bucket" {
  bucket = "rishabh-s3-bucket-1"

  tags = {
    Name        = "rishabh-s3-bucket-1"
  }
}

resource "aws_s3_object" "my_obj" {
  bucket = aws_s3_bucket.s3_bucket.id
  key    = "index.html"
  source = "index.html"

  content_type = "text/html"

  # The filemd5() function is available in Terraform 0.11.12 and later
  # For Terraform 0.11.11 and earlier, use the md5() function and the file() function:
  # etag = "${md5(file("path/to/file"))}"
  etag = filemd5("index.html")
}
