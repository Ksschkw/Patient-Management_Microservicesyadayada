# 10 - LocalStack Pro Deployment

## Overview
This project uses **LocalStack Pro** to emulate the AWS Cloud environment locally on your machine. The infrastructure is defined using **AWS CDK (Java)** inside the `infrastructure/` directory and synthesized into CloudFormation templates. 

## AWS Resources Emulated
By deploying via CDK to LocalStack, we recreate a production-ready AWS topology locally:
1. **Amazon ECS (Fargate):** Runs our Dockerized microservices.
2. **Amazon RDS (PostgreSQL):** Provisions relational databases for our services.
3. **Amazon MSK (Managed Streaming for Apache Kafka):** Provides a resilient event bus.
4. **Application Load Balancer (ALB):** Sits in front of our API Gateway to load balance incoming traffic.

## Deployment Guide

### Prerequisites
1. Export your LocalStack Auth Token (required for Pro features like RDS, ECS, and MSK):
   ```bash
   export LOCALSTACK_AUTH_TOKEN="your_localstack_pro_token"
   ```
2. Start the Docker Compose environment:
   ```bash
   docker compose up -d
   ```
   This spins up the `localstack-main` container along with local Redis, Prometheus, and Grafana.

### Synthesizing the Infrastructure
The AWS CDK code must be compiled and synthesized into a CloudFormation template.
```bash
cd infrastructure
./mvnw clean install -DskipTests
cdk synth
```

### Executing the Deployment Script
Once LocalStack is healthy (port `4566` is responsive), trigger the deployment script which submits the CDK output to the LocalStack CloudFormation engine:
```bash
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

./infrastructure/localstack-deploy.sh
```

### Verifying the Stack
You can query the LocalStack APIs to ensure the ECS clusters and RDS databases are running:
```bash
aws --endpoint-url=http://localhost:4566 ecs list-clusters
aws --endpoint-url=http://localhost:4566 rds describe-db-instances
```
