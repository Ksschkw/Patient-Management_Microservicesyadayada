# Patient Management Microservices - API Testing Guide

This document is the **single source of truth** for testing the Patient Management system. Use these endpoints and JSON payloads to thoroughly test all functionality.

> [!TIP]
> **Base URLs:**
> - If testing via Native Docker (Gateway): `http://localhost:4004`
> - If testing via Native Services directly: `http://localhost:<service-port>`
> - If testing via LocalStack (AWS ELB): `http://lb-d9ddacf6.elb.localhost.localstack.cloud:4566`

---

## 1. Authentication Service (`:4005`)
The Auth Service handles JWT token generation and validation. It is the entry point for secured APIs.

### A. Login & Generate Token
> [!NOTE]
> Use this token as the `Authorization: Bearer <token>` header in all subsequent protected requests.

**Endpoint:** `POST /auth/login`

**Request:**
```bash
curl -X POST http://localhost:4004/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "password"
  }'
```

**Response (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzUxMiJ9.eyJzdWI..."
}
```

---

## 2. Patient Service (`:4000`)
Handles core patient records. All endpoints require the JWT token except where explicitly noted.

### A. Create a Patient
**Endpoint:** `POST /api/patients`

**Request:**
```bash
curl -X POST http://localhost:4004/api/patients \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <YOUR_TOKEN>" \
  -d '{
    "name": "Jane Doe",
    "email": "jane.doe@example.com",
    "address": "123 Main St, Tech City",
    "dateOfBirth": "1990-05-15",
    "registeredDate": "2026-08-19"
  }'
```

### B. Get All Patients (with Pagination, Sorting, Search)
**Endpoint:** `GET /api/patients`

**Query Parameters:**
- `page` (default: 1)
- `size` (default: 10)
- `sort` (asc/desc)
- `sortField` (name, email)
- `searchValue` (Filter by name/email)

**Request:**
```bash
curl -X GET "http://localhost:4004/api/patients?page=1&size=5&sort=asc&sortField=name&searchValue=Jane" \
  -H "Authorization: Bearer <YOUR_TOKEN>"
```

### C. Update a Patient
**Endpoint:** `PUT /api/patients/{id}`

**Request:**
```bash
curl -X PUT http://localhost:4004/api/patients/123e4567-e89b-12d3-a456-426614174000 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <YOUR_TOKEN>" \
  -d '{
    "name": "Jane Doe Updated",
    "email": "jane.updated@example.com",
    "address": "456 New St, Tech City",
    "dateOfBirth": "1990-05-15"
  }'
```

### D. Delete a Patient
**Endpoint:** `DELETE /api/patients/{id}`

**Request:**
```bash
curl -X DELETE http://localhost:4004/api/patients/123e4567-e89b-12d3-a456-426614174000 \
  -H "Authorization: Bearer <YOUR_TOKEN>"
```
*(Returns 204 No Content on success)*

---

## 3. Appointment Service (`:4006`)
This service is intentionally decoupled and can be tested directly on its native port.

### A. Get Appointments by Date Range
**Endpoint:** `GET http://localhost:4006/appointments`

**Query Parameters:**
- `from` (ISO LocalDateTime)
- `to` (ISO LocalDateTime)

**Request:**
```bash
curl -X GET "http://localhost:4006/appointments?from=2026-08-01T00:00:00&to=2026-08-30T23:59:59"
```

---

## 4. Swagger UI Access
With the Spring Boot version downgraded to 3.3.4, the native Swagger UIs are fully operational. Access them here:

*   **Patient Service Swagger:** [http://localhost:4000/swagger-ui/index.html](http://localhost:4000/swagger-ui/index.html)
*   **Auth Service Swagger:** [http://localhost:4005/swagger-ui/index.html](http://localhost:4005/swagger-ui/index.html)
