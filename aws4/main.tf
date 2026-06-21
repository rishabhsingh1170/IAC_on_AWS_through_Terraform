# ROLE FOR LAMBDA TO ACCESS REQUIRED RESOURCESS
resource "aws_iam_role" "file_processing_role" {
  name = "file_processing_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"

        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Attach S3 Full Access
resource "aws_iam_role_policy_attachment" "s3_full_access" {
  role       = aws_iam_role.file_processing_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# Attach DynamoDB Full Access
resource "aws_iam_role_policy_attachment" "dynamodb_full_access" {
  role       = aws_iam_role.file_processing_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

# Attach CloudWatch Full Access
resource "aws_iam_role_policy_attachment" "cloudwatch_full_access" {
  role       = aws_iam_role.file_processing_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

# Attach SNS Full Access
resource "aws_iam_role_policy_attachment" "SNS_full_access" {
  role       = aws_iam_role.file_processing_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSNSFullAccess"
}

#CREATE 3 S3 BUCKETS

resource "aws_s3_bucket" "rishabh_raw_files" {
  bucket = "rishabh-raw-files"

  tags = {
    Name = "rishabh-raw-files"
  }
}

resource "aws_s3_bucket" "rishabh_processed_files" {
  bucket = "rishabh-processed-files"

  tags = {
    Name = "rishabh-processed-files"
  }
}

resource "aws_s3_bucket" "rishabh_reports" {
  bucket = "rishabh-reports"

  tags = {
    Name = "rishabh-reports"
  }
}

# CREATE DYNAMODB
resource "aws_dynamodb_table" "file_logs" {
  name         = "file-logs"
  billing_mode = "PAY_PER_REQUEST"

  hash_key  = "file_id"
  range_key = "timestamp"

  attribute {
    name = "file_id"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "S"
  }
}

#CREATE SNS TOPIC AND SUBSCRIPTION

resource "aws_sns_topic" "file_processing" {
  name = "file-processing-complete"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.file_processing.arn
  protocol  = "email"
  endpoint  = var.user_email
}

# CREATING LAMBDA FUNCTIONS

# file processing lambda function
resource "aws_lambda_function" "file_processor" {
  function_name = "file-processor"

  filename         = "lambda/file_processor.zip"
  source_code_hash = filebase64sha256("lambda/file_processor.zip")

  role    = aws_iam_role.file_processing_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.12"

  environment {
    variables = {
      OUTPUT_BUCKET = aws_s3_bucket.rishabh_processed_files.bucket
      DDB_TABLE     = aws_dynamodb_table.file_logs.name
      SNS_TOPIC_ARN = aws_sns_topic.file_processing.arn
    }
  }
}

# report genaration lambda function
resource "aws_lambda_function" "file_reporter" {
  function_name = "file-reporter"

  filename         = "lambda/file_reporter.zip"
  source_code_hash = filebase64sha256("lambda/file_reporter.zip")

  role    = aws_iam_role.file_processing_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.12"

  environment {
    variables = {
      OUTPUT_BUCKET = aws_s3_bucket.rishabh_processed_files.bucket
      DDB_TABLE     = aws_dynamodb_table.file_logs.name
      REPORT_BUCKET = aws_s3_bucket.rishabh_reports.bucket
    }
  }
}

# clean up lambda function
resource "aws_lambda_function" "file_cleanup" {
  function_name = "file-cleanup"

  filename         = "lambda/file_cleanup.zip"
  source_code_hash = filebase64sha256("lambda/file_cleanup.zip")

  role    = aws_iam_role.file_processing_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.12"

  environment {
    variables = {
      RAW_BUCKET = aws_s3_bucket.rishabh_raw_files.bucket
    }
  }
}

resource "aws_lambda_permission" "allow_sns_to_invoke_reporter" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.file_reporter.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.file_processing.arn
}

resource "aws_lambda_permission" "allow_bucket" {
  statement_id  = "AllowExecutionFromS3Bucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.file_processor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.rishabh_raw_files.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.file_cleanup.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.cleanup_schedule.arn
}

# create trigger for file upload to rishabh_raw_files bucket 
resource "aws_s3_bucket_notification" "processing_complete_tigger" {
  bucket = aws_s3_bucket.rishabh_raw_files.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.file_processor.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_bucket]
}

#create scheduled trigger for file clean up using eventBridge
resource "aws_cloudwatch_event_rule" "cleanup_schedule" {
  name                = "daily-cleanup"
  schedule_expression = "cron(0 0 * * ? *)"
}

resource "aws_cloudwatch_event_target" "cleanup_target" {
  rule = aws_cloudwatch_event_rule.cleanup_schedule.name
  arn  = aws_lambda_function.file_cleanup.arn
}

#create trigger for generate report based on sns 
resource "aws_sns_topic_subscription" "reporter_subscription" {
  topic_arn = aws_sns_topic.file_processing.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.file_reporter.arn
}

#CREATE CLOUDWATCH ALARM 
resource "aws_cloudwatch_metric_alarm" "lambda_error" {
  alarm_name                = "file-processor-error"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  evaluation_periods        = 1
  metric_name               = "error"
  namespace                 = "AWS/lambda"
  period                    = 60
  statistic                 = "Sum"
  threshold                 = 0
  alarm_description         = "This metric monitors file processing errors"
  insufficient_data_actions = []

  dimensions = {
    FunctionName = aws_lambda_function.file_processor.function_name
  }

  alarm_actions = [
    aws_sns_topic.file_processing.arn
  ]
}

#CLOUDWATCH DASHBOARD
resource "aws_cloudwatch_dashboard" "pipeline" {
  dashboard_name = "FileProcessingPipeline"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "Lambda Invocations"
          region = "ap-south-1"
          view   = "timeSeries"
          stat   = "Sum"

          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", "file-processor"]
          ]
        }
      },

      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "Lambda Errors"
          region = "ap-south-1"
          view   = "timeSeries"
          stat   = "Sum"

          metrics = [
            ["AWS/Lambda", "Errors", "FunctionName", "file-processor"]
          ]
        }
      }
    ]
  })
}
