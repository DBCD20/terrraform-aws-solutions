# Terraform Module: CloudTrail Monitor & Auto-Remediation  

## Overview  
This Terraform module provides automated monitoring and remediation for **AWS CloudTrail**.  
It ensures that CloudTrail remains enabled across your account by:  

1. **Detecting when CloudTrail is disabled**  
2. **Sending notifications** through an Amazon SNS topic (email, Lambda, or other subscribers)  
3. **Automatically remediating** the issue by invoking a Lambda function to re-enable CloudTrail  

This helps maintain compliance, visibility, and auditability of your AWS environment.  

---

## Architecture  
The module provisions the following resources:  

- **Amazon CloudWatch Event / EventBridge Rule**  
  - Detects CloudTrail `StopLogging` or `DeleteTrail` events.  

- **Amazon SNS Topic**  
  - Sends alerts to subscribed email addresses (or other subscribers).  

- **AWS Lambda Function (Remediation)**  
  - Invoked when CloudTrail is disabled.  
  - Re-enables CloudTrail logging automatically.  

- **IAM Roles & Policies**  
  - Grants least-privilege permissions for Lambda to manage CloudTrail.  
  - Grants EventBridge permission to invoke the Lambda.  

---

## Features  
- Continuous monitoring of CloudTrail status  
- Automated alerting via SNS  
- Self-healing by re-enabling CloudTrail  
- Configurable CloudTrail name and region  
- Extensible design (you can add custom subscribers or actions)  

---

## Usage  

```hcl
module "cloudtrail_guard" {
  source  = "github.com/your-org/terraform-aws-cloudtrail-guard"

  trail_name            = "my-org-trail"
  sns_email_subscribers = ["security-team@example.com"]

  lambda_runtime        = "python3.11"
  lambda_timeout        = 30
}
```

## Example Event Flow

A malicious or accidental action disables CloudTrail.
EventBridge Rule detects the action.
An SNS Notification is sent to subscribers.
The Lambda Remediation Function executes and re-enables CloudTrail logging.

## Security Considerations
Lambda is granted only the minimum IAM permissions required to DescribeTrails and StartLogging. All remediation actions are logged to CloudWatch Logs. Ensure SNS topics are restricted to trusted subscribers.

### License

MIT License.

_📌 Note: This README and the Terraform configurations for this module were created with the assistance of AI._