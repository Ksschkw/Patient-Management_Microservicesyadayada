#!/bin/bash
set -e

echo "========================================================="
echo " Starting Patient Management Microservices"
echo "========================================================="

echo "1. Starting Native Infrastructure (Postgres, Redis, Kafka, LocalStack)..."
docker compose up -d

echo -n "2. Waiting for LocalStack to be fully ready..."
# Wait until LocalStack responds to a basic request
until curl -s http://localhost:4566/_localstack/health > /dev/null; do
    echo -n "."
    sleep 2
done
echo " Ready!"
sleep 5 # Extra buffer to ensure all services are ready

echo "3. Synthesizing CDK template..."
cd infrastructure
# Use the local maven wrapper to execute CDK synthesis
cdk synth --app="./mvnw -e -q compile exec:java -Dexec.mainClass=com.pm.stack.InfrastructureApp"

echo "4. Deploying to LocalStack..."
# Upload template and trigger stack creation
./localstack-deploy.sh

echo "5. Fetching Load Balancer API Gateway URL..."
ALB_DNS=$(AWS_DEFAULT_REGION=us-east-1 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test aws --endpoint-url=http://localhost:4566 elbv2 describe-load-balancers --query "LoadBalancers[0].DNSName" --output text)

if [ -z "$ALB_DNS" ] || [ "$ALB_DNS" == "None" ]; then
    echo "Warning: Could not fetch ALB DNS. Check LocalStack logs."
else
    echo "Gateway URL found: http://$ALB_DNS:4566"
    echo "7. Updating master-test.http with new URL..."
    cd ..
    # Use perl/sed to replace the @gateway variable in the master-test.http
    sed -i "s|^@gateway = http://.*|@gateway = http://$ALB_DNS:4566|g" api-requests/master-test.http
fi

echo "========================================================="
echo " Startup Complete!"
echo " Test your endpoints using api-requests/master-test.http"
echo "========================================================="
