# Patient Management System

A microservices-based patient management system built with Spring Boot. It uses event-driven communication (Kafka) and synchronous communication (REST APIs and gRPC). It is deployed locally using AWS CDK and LocalStack Pro to emulate an AWS ECS environment.

## Services Overview

| Service                 | Port                     | Java Version | Description                                        |
| ----------------------- | ------------------------ | ------------ | -------------------------------------------------- |
| **Patient Service**     | 4000                     | 17           | Patient CRUD operations, caching, event publishing |
| **Auth Service**        | 4005                     | 17           | JWT authentication and user management             |
| **Appointment Service** | 4006                     | 21           | Appointment scheduling and management              |
| **Billing Service**     | 4001 (HTTP), 9001 (gRPC) | 17           | Billing account management via gRPC                |
| **Analytics Service**   | 8080                     | 17           | Event analytics and reporting                      |
| **API Gateway**         | 4004                     | 17           | Centralized routing and JWT validation             |

## Technology Stack

- **Backend Framework**: Spring Boot (3.4.5 / 3.5.4)
- **Dependency Management**: Maven 3.9
- **Database**: PostgreSQL 17.2, Redis (for caching and rate limiting)
- **Message Broker**: Apache Kafka 2.8.0
- **Communication**: REST APIs (JSON) and gRPC (Protocol Buffers)
- **Infrastructure**: AWS CDK, LocalStack Pro, Docker (Multi-stage builds)
- **Observability**: Prometheus, Grafana, Spring Boot Actuator

## Architecture & Communication

- **REST APIs**: Service-to-service HTTP communication routed through the API Gateway.
- **gRPC**: Synchronous high-performance RPC calls between Patient Service and Billing Service.
- **Kafka Events**: Asynchronous messaging. For example, `patient-service` publishes events to a `patient` topic consumed by `analytics-service` and `appointment-service`.

## Infrastructure Setup

The infrastructure is emulated locally using LocalStack Pro and provisioned via AWS CDK.
- **ECS Fargate**: Hosts all microservices as containerized tasks.
- **RDS**: PostgreSQL databases for services requiring persistence.
- **ElastiCache**: Redis cluster.
- **MSK**: Managed Kafka cluster for events.
- **CloudMap**: Service discovery via the `patient-management.local` namespace.

Prometheus, Grafana, Postgres, Redis, and Kafka are deployed natively in Docker via `docker-compose.yml` to save LocalStack provisioning time, while the Spring Boot microservices are deployed into LocalStack ECS via CDK.

## Local Development and Deployment

### Prerequisites

- Java 17 and 21
- Maven 3.9+
- Docker and Docker Compose
- LocalStack Pro (Requires `LOCALSTACK_AUTH_TOKEN`)
- AWS CLI configuration (dummy credentials for LocalStack)
- `awslocal` CLI wrapper

### Running the Stack

1. **Start the Environment**
   Run the startup script to start the native containers, synthesize the CDK templates, deploy them to LocalStack, and fetch the dynamic Load Balancer URL:
   ```bash
   ./startup.sh
   ```

2. **Testing the APIs**
   The `startup.sh` script automatically updates `api-requests/master-test.http` with the correct LocalStack API Gateway URL. 
   You can run requests directly from the `.http` files in VS Code using the REST Client extension.

3. **Stopping the Environment**
   To clean up all ECS tasks, Docker containers, and volumes:
   ```bash
   ./shutdown.sh
   ```

### Rebuilding Images

If you make source code changes, rebuild the Docker images using the provided script before running `./startup.sh`:
```bash
./build-images.sh
```

## Testing

- **Unit/Integration Tests**: Run `mvn test` in each service directory.
- **Manual API Testing**: Use the requests defined in the `api-requests/` directory (e.g. `master-test.http`).

## API Documentation and Observability

- **Swagger UI**: Available via API Gateway routing.
- **Monitoring**: Grafana is available on `http://localhost:3000` (admin/admin), pulling metrics from Prometheus on port `9090`.

## Detailed Documentation

The `docs/` directory contains in-depth documentation covering various aspects of the system:
- `docs/00-overview.md` - High-level system architecture
- `docs/01-services.md` - Detailed service documentation
- `docs/10-localstack-deploy.md` - Comprehensive guide on LocalStack deployment
- `docs/11-api-testing-guide.md` - Complete guide to testing APIs with LocalStack
- *(and more...)*

## Utility Scripts
Additional scripts available in the root directory for development:
- `build-fast.sh` - Builds all services sequentially using Maven offline mode.
- `build-parallel.sh` - Builds all services in parallel to save time.
