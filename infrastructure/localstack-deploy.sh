#!/bin/bash

set -e # Stops the script if any commands fails

export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

aws --endpoint-url=http://localhost:4566 s3 mb s3://cfn-templates || true
aws --endpoint-url=http://localhost:4566 s3 cp "$(dirname "$0")/cdk.out/localstack.template.json" s3://cfn-templates/localstack.template.json

aws --endpoint-url=http://localhost:4566 cloudformation create-stack \
    --stack-name patient-management \
    --template-url http://s3.localhost.localstack.cloud:4566/cfn-templates/localstack.template.json

aws --endpoint-url=http://localhost:4566 elbv2 describe-load-balancers \
    --query "LoadBalancers[0].DNSName" --output text
