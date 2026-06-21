import boto3
import json
import os
from decimal import Decimal
from datetime import datetime

dynamodb = boto3.resource("dynamodb")
s3 = boto3.client("s3")

TABLE_NAME = os.environ["DDB_TABLE"]
REPORT_BUCKET = os.environ["REPORT_BUCKET"]

table = dynamodb.Table(TABLE_NAME)


def convert_decimals(obj):

    if isinstance(obj, list):
        return [convert_decimals(i) for i in obj]

    if isinstance(obj, dict):
        return {
            k: convert_decimals(v)
            for k, v in obj.items()
        }

    if isinstance(obj, Decimal):
        return int(obj)

    return obj


def lambda_handler(event, context):

    response = table.scan()

    items = response.get("Items", [])
    items = convert_decimals(items)

    report = {
        "generated_at": datetime.utcnow().isoformat(),
        "total_files": len(items),
        "records": items
    }

    now = datetime.utcnow()

    key = (
        f"reports/"
        f"{now.year}/"
        f"{now.month:02d}/"
        f"{now.day:02d}/"
        f"report-{now.strftime('%H%M%S')}.json"
    )

    s3.put_object(
        Bucket=REPORT_BUCKET,
        Key=key,
        Body=json.dumps(report, indent=2),
        ContentType="application/json"
    )

    return {
        "statusCode": 200,
        "body": json.dumps({
            "report": key
        })
    }
