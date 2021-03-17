# Email Queuing Solution

This document describes about how email queuing solution is implemented and how it can be tested.

There are three main components involved in email sending.

1) EmailSend

EmailSend's handler is now putting email contents in S3 bucket and link of s3 file in the bucket in SQS. It is not communicating with SES for sending emails.
For local, emails are not put on the SQS and it only prints email sent based on the parameters passed.
For Dev, Test, UAT, Infra and Support-Dev, it is first checking the email addresses which are received in the request for verification in AWS. If any of the email addresses are not verified, the API call returns error. This is done because there comes plenty of requests with non-verified email addresses on aws account and we don't need to put them on queue as SES will anyway reject them. This functionality is only there for above mentioned environments and not for prod, pre-prod and replica.

2) SQSConsumer
SQSConsumer is a lambda function, which is scheduled to be triggered after certain duration. This consumer function reads messages from SQS and then calls SQSWorker to process each message.
If there is a need to trigger SQSConsumer locally, /ces/emailservice/process-all-emails end point can be used.
Running SQSConusmer locally, still queries the SQS, S3 and SES from EPS-DEV only, so it should be used carefully.

3)SQSWorker
SQSWorker reads the messages, downloads the email file from S3 and sends email using SES. SQSWorker is invoked by the SQSConsumer only.

Parameters in Email Queuing :

EmailMaxReceiveCount - This indicates that after how many fail attempts a message from source queue should be moved to dead letter queue. For example, if this parameter is set to 2, after receiving this message 2 times from queue, if it still can't be processed, it will be moved to dead letter queue.

EmailThrottleRate - This sets the throttle rate for the worker process(which actually sends the email). So for eps-dev accounts, emails are sent 1 per second, so this should be set as 1. For eps-prod accounts emails are sent 14 per second, where we should keep it 10, as SQS can only receive maximum of 10 messages in one request.

EmailDLQAlarm - Email address used by Cloud Watch Alarm to send emails when messages are moved to dead letter queue.

EmailSQSExpression - Cron expression to specify when the consumer should be triggered on various environments.

EmailConsumerExecutionTimeInMinutes -  Number of minutes consumer should execute after started. This is used, as we don't want consumer of one environment to overlap with consumer of other environment and make sure that consumer ends before the next environment starts.
