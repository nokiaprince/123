import base64
import json
import os

import boto3


def handler(event, context):
    queue_message = event.get("messages", [{}])[0]
    details = queue_message.get("details", {})

    bucket = details.get("bucket") or os.environ.get("BUCKET")
    key = details.get("key")

    if not bucket or not key:
        return {"statusCode": 400, "body": "Missing bucket/key"}

    s3 = boto3.client(
        "s3",
        endpoint_url=os.environ.get("S3_ENDPOINT"),
        aws_access_key_id=os.environ.get("AWS_ACCESS_KEY_ID"),
        aws_secret_access_key=os.environ.get("AWS_SECRET_ACCESS_KEY"),
    )

    obj = s3.get_object(Bucket=bucket, Key=key)
    _ = obj["Body"].read(1024)

    return {"statusCode": 200, "body": json.dumps({"processed": True, "bucket": bucket, "key": key})}
