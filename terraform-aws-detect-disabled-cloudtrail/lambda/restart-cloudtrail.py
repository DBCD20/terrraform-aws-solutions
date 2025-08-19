import boto3
import json
import logging
import os
from botocore.exceptions import ClientError

logger = logging.getLogger()
logger.setLevel(logging.INFO)

SNS_TOPIC_ARN = os.getenv("SNS_TOPIC_ARN")
CLOUDTRAIL_NAME = os.getenv("CLOUDTRAIL_NAME")

sns_client = boto3.client("sns")
cloudtrail_client = boto3.client("cloudtrail")

def send_alert(subject, message):
    try:
        sns_client.publish(TopicArn=SNS_TOPIC_ARN, Subject=subject, Message=message)
        logger.info("SNS alert sent.")
    except ClientError as e:
        logger.error(f"Failed to send SNS alert: {e}")

def reenable_cloudtrail():
    try:
        cloudtrail_client.start_logging(Name=CLOUDTRAIL_NAME)
        logger.info(f"CloudTrail {CLOUDTRAIL_NAME} re-enabled.")
    except ClientError as e:
        logger.error(f"Failed to re-enable CloudTrail: {e}")

def lambda_handler(event, context):
    logger.info(f"Event received: {json.dumps(event)}")
    detail = event.get("detail", {})
    event_name = detail.get("eventName", "Unknown")
    user = detail.get("userIdentity", {}).get("arn", "Unknown")
    
    msg = (
        f"CloudTrail action detected: {event_name}\n"
        f"User: {user}\n"
        f"Time: {detail.get('eventTime')}\n"
        f"Region: {detail.get('awsRegion')}\n"
        f"Source IP: {detail.get('sourceIPAddress')}\n"
    )

    send_alert(subject=f"[ALERT] CloudTrail {event_name}", message=msg)

    if event_name == "StopLogging":
        reenable_cloudtrail()
        
    logger.info("Lambda function completed successfully.")
    return {"statusCode": 200, "body": "OK"}
