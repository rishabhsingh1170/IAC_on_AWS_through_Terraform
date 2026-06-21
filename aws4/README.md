# Serverless File Processing Pipeline on AWS using Terraform

A fully automated serverless file processing pipeline built with **AWS Lambda**, **Amazon S3**, **Amazon DynamoDB**, **Amazon SNS**, **Amazon EventBridge**, and **Amazon CloudWatch**, provisioned entirely using **Terraform**.

---

## Architecture Diagram

![Architecture Diagram](archit.jpeg)

---

## Overview

This project implements an event-driven serverless architecture that automatically:

1. Accepts file uploads into an S3 bucket.
2. Processes uploaded files using AWS Lambda.
3. Stores processing metadata in DynamoDB.
4. Sends notifications through SNS.
5. Generates reports automatically.
6. Stores generated reports in a dedicated S3 bucket.
7. Cleans up old files on a scheduled basis.
8. Monitors the pipeline using CloudWatch Alarms and Dashboards.

---

## Architecture Flow

```text
User Uploads File
        │
        ▼
┌────────────────────┐
│ Raw Files Bucket   │
│ (S3)               │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│ File Processor     │
│ Lambda Function    │
└─────────┬──────────┘
          │
          ├──────────────► Processed Files Bucket
          │
          ├──────────────► DynamoDB File Logs
          │
          └──────────────► SNS Notification
                                   │
                                   ▼
                        ┌─────────────────┐
                        │ File Reporter   │
                        │ Lambda Function │
                        └───────┬─────────┘
                                │
                                ▼
                       Reports Bucket (S3)

EventBridge (Daily Schedule)
            │
            ▼
┌────────────────────┐
│ File Cleanup       │
│ Lambda Function    │
└────────────────────┘

CloudWatch Dashboard & Alarms
            │
            ▼
     Monitoring & Alerts
```

---

## AWS Services Used

### Amazon S3

Three buckets are created:

| Bucket                  | Purpose                  |
| ----------------------- | ------------------------ |
| rishabh-raw-files       | Stores uploaded files    |
| rishabh-processed-files | Stores processed files   |
| rishabh-reports         | Stores generated reports |

---

### AWS Lambda

#### File Processor Lambda

Triggered when a file is uploaded to the raw files bucket.

Responsibilities:

* Read uploaded file
* Process content
* Save processed output
* Log metadata to DynamoDB
* Publish SNS notification

---

#### File Reporter Lambda

Triggered through SNS notifications.

Responsibilities:

* Read processing logs
* Generate reports
* Store reports in Reports Bucket

---

#### File Cleanup Lambda

Triggered daily using EventBridge.

Responsibilities:

* Remove old files
* Maintain storage hygiene

---

### DynamoDB

Table Name:

```text
file-logs
```

Primary Key:

| Attribute | Type   |
| --------- | ------ |
| file_id   | String |
| timestamp | String |

Used to store:

* File metadata
* Processing status
* Processing timestamps
* Report information

---

### SNS Notifications

Topic:

```text
file-processing-complete
```

Notifications are sent when:

* File processing completes
* Pipeline events occur
* CloudWatch alarms are triggered

Email subscriptions are supported.

---

### EventBridge Scheduler

Runs cleanup Lambda automatically.

Schedule:

```text
cron(0 0 * * ? *)
```

Execution Time:

* Every day at midnight UTC

---

### CloudWatch Monitoring

#### Alarm

Monitors Lambda processing errors.

Triggers SNS notifications when:

* Errors occur in file processing Lambda

---

#### Dashboard

Custom dashboard includes:

* Lambda Invocations
* Lambda Errors

Provides real-time visibility into pipeline health.

---

## IAM Permissions

A dedicated IAM role is created for Lambda functions.

Attached Policies:

* AmazonS3FullAccess
* AmazonDynamoDBFullAccess
* AmazonSNSFullAccess
* CloudWatchFullAccess

---

## Project Structure

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars
│
├── lambda/
│   ├── file_processor.zip
│   ├── file_reporter.zip
│   └── file_cleanup.zip
│
├── archit.jpeg
└── README.md
```

---

## Deployment Steps

### Initialize Terraform

```bash
terraform init
```

---

### Validate Configuration

```bash
terraform validate
```

---

### Review Execution Plan

```bash
terraform plan
```

---

### Deploy Infrastructure

```bash
terraform apply
```

Type:

```text
yes
```

when prompted.

---

## Testing the Pipeline

### Step 1

Upload a file to:

```text
rishabh-raw-files
```

### Step 2

Verify:

* File Processor Lambda executes
* Processed output appears in processed bucket
* DynamoDB entry is created
* SNS notification is received

### Step 3

Verify:

* File Reporter Lambda executes
* Report is generated
* Report appears in reports bucket

---

## Monitoring

Open CloudWatch:

```text
CloudWatch
 ├── Dashboards
 ├── Metrics
 ├── Alarms
 └── Logs
```

Monitor:

* Lambda Invocations
* Lambda Errors
* Processing Trends
* Pipeline Health

---

## Security Features

* Dedicated IAM Role for Lambda
* Event-driven architecture
* No servers to manage
* Managed AWS services
* Centralized logging and monitoring

---

## Benefits

* Fully Serverless
* Highly Scalable
* Event Driven
* Cost Efficient
* Automated Monitoring
* Automated Reporting
* Infrastructure as Code (Terraform)
* Minimal Operational Overhead

---

## Future Enhancements

* Dead Letter Queue (DLQ)
* AWS Step Functions Workflow
* SQS-based Retry Mechanism
* Custom CloudWatch Metrics
* Report Analytics Dashboard
* Multi-file Batch Processing
* Email Attachments for Reports

---

## Author

**Rishabh Kumar Singh**

MCA, MANIT Bhopal

AWS | Terraform | DevOps | Cloud Computing
