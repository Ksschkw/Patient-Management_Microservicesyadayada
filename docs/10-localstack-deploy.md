# 10 - LocalStack Pro Deployment

## Overview
This project uses **LocalStack Pro** to emulate the AWS Cloud environment locally on your machine. The infrastructure is defined using **AWS CDK (Java)** inside the `infrastructure/` directory and synthesized into CloudFormation templates. 

## AWS Resources Emulated & Compromises
By deploying via CDK to LocalStack, we recreate a production-ready AWS topology locally. However, due to severe resource bottlenecks and timeouts when trying to simulate heavy AWS managed services, we made deliberate architectural compromises for local development:

1. **Amazon ECS (Fargate):** Runs our Dockerized microservices perfectly inside LocalStack.
2. **Application Load Balancer (ALB):** Sits in front of our API Gateway to load balance incoming traffic.
3. **Amazon RDS (PostgreSQL) - BYPASSED:** Simulating RDS instances in LocalStack was timing out during CloudFormation deployment. **Compromise:** The ECS tasks are dynamically routed to connect to the native, lightweight Docker Compose `postgres:17-alpine` container instead.
4. **Amazon MSK (Managed Streaming for Apache Kafka) - BYPASSED:** MSK provisioning consistently timed out. **Compromise:** We commented out the MSK cluster from the CDK and routed the ECS microservices directly to the native `kafka:9092` Docker container.

This hybrid approach allows us to test AWS networking, IAM, and ECS Fargate deployments inside LocalStack, while offloading the heavy database and messaging workloads to highly efficient native Docker containers.

## Troubleshooting & Bottlenecks Resolved

### 1. Port 4566 Conflicts
**Issue:** `docker-compose.yml` was originally configured to spin up its own `localstack` container, which conflicted with an existing, globally running `localstack-main` container that was already bound to port `4566`. This caused a crash loop.
**Fix:** We removed the redundant LocalStack definition from `docker-compose.yml` and attached the global `localstack-main` container to the project's Docker network (`patient-management_default`).

### 2. CloudFormation Timeouts
**Issue:** The deployment script (`localstack-deploy.sh`) failed repeatedly because LocalStack Pro could not provision MSK and RDS instances fast enough before hitting the CloudFormation timeout window.
**Fix:** We used `jq` and Python scripts to surgically strip these heavy resources from `localstack.template.json` and rewrite the ECS container Environment variables (`SPRING_DATASOURCE_URL`, `SPRING_KAFKA_BOOTSTRAP_SERVERS`) to point to `postgres:5432` and `kafka:9092`.

## Deployment Guide

### Prerequisites
1. Export your LocalStack Auth Token (required for Pro features):
   ```bash
   export LOCALSTACK_AUTH_TOKEN="your_localstack_pro_token"
   ```
2. Ensure you have `localstack-main` running globally.
3. Start the supporting Docker Compose environment (Postgres, Kafka, Redis, Monitoring):
   ```bash
   docker compose up -d
   ```

### Executing the Deployment Script
Once LocalStack is healthy (port `4566` is responsive), trigger the deployment script. It handles deleting the old stack, awaiting deletion, and deploying the new stack:
```bash
./infrastructure/localstack-deploy.sh
```

### Verifying the Stack
You can query the LocalStack APIs to ensure the ECS clusters are running:
```bash
aws --endpoint-url=http://localhost:4566 ecs list-clusters
```
