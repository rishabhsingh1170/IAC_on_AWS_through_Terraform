import boto3
import os
from datetime import datetime, timezone, timedelta

s3 = boto3.client("s3")

RAW_BUCKET = os.environ["RAW_BUCKET"]


def lambda_handler(event, context):

    cutoff_date = datetime.now(
        timezone.utc
    ) - timedelta(days=30)

    deleted = 0

    paginator = s3.get_paginator(
        "list_objects_v2"
    )

    for page in paginator.paginate(
        Bucket=RAW_BUCKET
    ):

        if "Contents" not in page:
            continue

        for obj in page["Contents"]:

            if obj["LastModified"] < cutoff_date:

                s3.delete_object(
                    Bucket=RAW_BUCKET,
                    Key=obj["Key"]
                )

                deleted += 1

    return {
        "statusCode": 200,
        "body": f"Deleted {deleted} files"
    }
