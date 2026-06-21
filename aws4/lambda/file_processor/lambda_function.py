import boto3
import os
import json
import uuid
from datetime import datetime

s3 = boto3.client("s3")
dynamodb = boto3.resource("dynamodb")
sns = boto3.client("sns")

OUTPUT_BUCKET = os.environ["OUTPUT_BUCKET"]
DDB_TABLE = os.environ["DDB_TABLE"]
SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]

table = dynamodb.Table(DDB_TABLE)


def lambda_handler(event, context):

    record = event["Records"][0]["s3"]

    source_bucket = record["bucket"]["name"]
    source_key = record["object"]["key"]
    file_size = record["object"].get("size", 0)

    file_id = str(uuid.uuid4())

    # Copy file
    s3.copy_object(
        Bucket=OUTPUT_BUCKET,
        CopySource={
            "Bucket": source_bucket,
            "Key": source_key
        },
        Key=source_key
    )

    timestamp = datetime.utcnow().isoformat()

    # Log to DynamoDB
    table.put_item(
        Item={
            "file_id": file_id,
            "timestamp": timestamp,
            "file_name": source_key,
            "size": file_size,
            "status": "PROCESSED"
        }
    )

    # Notify SNS
    sns.publish(
        TopicArn=SNS_TOPIC_ARN,
        Subject="File Processed",
        Message=json.dumps({
            "file_id": file_id,
            "file_name": source_key,
            "status": "PROCESSED"
        })
    )

    return {
        "statusCode": 200,
        "body": json.dumps("File processed successfully")
    }
