<div align="center">

# LankaCore Banking Platform

**Enterprise-Grade Digital Core Banking & Real-Time Payment Engine**

[![Java](https://img.shields.io/badge/Java-21-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)](https://openjdk.org/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-Microservices-6DB33F?style=for-the-badge&logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Spring Cloud](https://img.shields.io/badge/Spring%20Cloud-Eureka%20%7C%20Gateway-6DB33F?style=for-the-badge&logo=spring&logoColor=white)](https://spring.io/projects/spring-cloud)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-7-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://redis.io/)
[![Flyway](https://img.shields.io/badge/Flyway-Migrations-CC0200?style=for-the-badge&logo=flyway&logoColor=white)](https://flywaydb.org/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)

*Modeled on real-world Sri Lankan commercial banking & payment rail standards (CEFTS/SLIPS), engineered for strict financial consistency, concurrency safety, and auditability.*

</div>

---

## Overview

**LankaCore** is a modular, distributed Core Banking and Real-Time Payment platform built using a **Database-per-Service microservices architecture**. Rather than relying on mutable balance updates common in CRUD applications, LankaCore implements production banking primitives—including **double-entry bookkeeping**, **PostgreSQL pessimistic row locking**, **versioned Flyway migrations**, **idempotent payment execution**, and **Maker-Checker (four-eyes) governance**.

---

## System Architecture

```mermaid
flowchart TB
    subgraph Clients["Web & Client Layer"]
        Web["Customer & Staff Web Portal<br/>(Next.js + TypeScript)"]
    end

    subgraph Edge["Edge & Platform Layer"]
        GW["API Gateway (:8080)<br/>Routing • JWT Validation • Rate Limiting"]
        Eureka["Service Registry (:8761)<br/>Netflix Eureka"]
        KC["Keycloak IAM<br/>OAuth2 / OIDC / RBAC"]
    end

    subgraph Core["Core Banking Microservices"]
        Acc["Account & Ledger Service (:8081)"]
        Txn["Transaction & Payment Service (:8082)"]
        Cust["Customer & KYC Service (:8083)"]
        Notif["Notification & Audit Service (:8084)"]
    end

    subgraph Data["Data & Messaging Infrastructure"]
        PG_Acc[("PostgreSQL 16<br/>account_db")]
        PG_Txn[("PostgreSQL 16<br/>transaction_db")]
        PG_Cust[("PostgreSQL 16<br/>customer_db")]
        Redis[("Redis 7<br/>Idempotency & Rate Limits")]
        Kafka[["Apache Kafka<br/>Event Bus"]]
    end

    Web --> GW
    GW -.-> KC
    GW -.-> Redis
    GW --> Acc & Txn & Cust
    Acc & Txn & Cust & Notif -.-> Eureka

    Acc --> PG_Acc
    Txn --> PG_Txn
    Txn --> Redis
    Cust --> PG_Cust

    Txn --> Kafka
    Acc --> Kafka
    Kafka --> Notif
```

---

## Microservices & Port Allocation

| Service | Port | Data Store | Responsibilities | Status |
| :--- | :---: | :--- | :--- | :---: |
| **`service-registry`** | `8761` | — | Netflix Eureka server for dynamic service discovery | ✅ Implemented |
| **`account-service`** | `8081` | `account_db` (PostgreSQL) | Account lifecycle, double-entry ledger, row-level locking, statements | 🚧 In Progress |
| **`api-gateway`** | `8080` | Redis | Single entry point, dynamic `lb://` routing, JWT auth, rate limiting | 📋 Planned |
| **`transaction-service`** | `8082` | `transaction_db` + Redis | Internal & mock CEFTS transfers, idempotency keys, Saga orchestration | 📋 Planned |
| **`customer-service`** | `8083` | `customer_db` (PostgreSQL) | Customer onboarding, NIC/KYC verification, Maker-Checker approvals | 📋 Planned |
| **`notification-audit-service`** | `8084` | PostgreSQL / Kafka | Event-driven alerts and immutable compliance audit trails | 📋 Planned |

---

## Banking Engineering Patterns

* **Double-Entry Bookkeeping Ledger:** Every monetary change appends immutable `DEBIT` / `CREDIT` records to `ledger_entries` linked by a `transaction_reference`, paired with a fast-read balance snapshot on `accounts`.
* **Precision Financial Math:** Strict use of PostgreSQL `NUMERIC(19, 4)` and Java `BigDecimal` with **Banker's Rounding** (`RoundingMode.HALF_EVEN`)—zero floating-point arithmetic.
* **Concurrency & Double-Spend Protection:** Combines PostgreSQL **Pessimistic Row Locking** (`SELECT ... FOR UPDATE` via `@Lock(LockModeType.PESSIMISTIC_WRITE)`) with **Optimistic Locking** (`@Version`) and database-level `CHECK (balance >= 0)` constraints.
* **Strict Schema Governance:** Hibernate `ddl-auto: validate` enforced across services; all schema changes are versioned and checksum-verified via **Flyway** (`V1__init_account_and_ledger_schema.sql`).
* **Clean API Boundaries & Error Contracts:** Immutable Java 21 `record` DTOs with Jakarta Bean Validation and centralized `@RestControllerAdvice` exception handling returning uniform machine-readable error codes (`ACCOUNT_NOT_FOUND`, `INSUFFICIENT_FUNDS`, `INVALID_ACCOUNT_STATE`, `VALIDATION_FAILED`).
* **Cryptographic Identifiers:** UUID primary keys to prevent enumeration attacks and `SecureRandom`-backed account number generation.

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Backend Core** | Java 21, Spring Boot, Spring Cloud (Eureka, Gateway, OpenFeign), Spring Data JPA, Lombok |
| **Databases & Caching** | PostgreSQL 16 (Database-per-Service), Flyway Migrations, Redis 7 |
| **Messaging & Resilience** *(Planned)* | Apache Kafka, Resilience4j (Circuit Breaker, Retry, Timeouts), Transactional Outbox / Saga |
| **Security & Observability** *(Planned)* | Keycloak (OAuth2 / OIDC / RBAC), Micrometer, Zipkin, Prometheus, Grafana |
| **Infrastructure & Tooling** | Docker, Docker Compose, Maven, OpenAPI/Swagger, JUnit 5 + Testcontainers |
| **Frontend Portal** *(Planned)* | Next.js, React, TypeScript, Tailwind CSS |

---

## Repository Structure

```text
lankacore-banking-platform/
├── services/
│   ├── service-registry/          # Eureka Service Discovery (:8761)
│   └── account-service/           # Core Account & Double-Entry Ledger (:8081)
├── infrastructure/
│   ├── docker-compose.yml         # Local PostgreSQL 16 (:5433) & Redis 7 (:6380)
│   └── postgres/
│       └── init-databases.sql     # Automated Database-per-Service provisioning
├── frontend/                      # Customer & Staff Web Banking Portal (Planned)
├── docs/                          # Architecture diagrams, ERDs & Postman collections
└── README.md
```

---

## Local Development Setup

### Prerequisites
* **Java 21** (JDK 21+)
* **Maven 3.9+**
* **Docker Desktop** (with Docker Compose v2)

### 1. Clone the Repository
```bash
git clone [https://github.com/FHMNx/lankacore-banking-platform.git](https://github.com/FHMNx/lankacore-banking-platform.git)
cd lankacore-banking-platform
```

### 2. Start Local Infrastructure (PostgreSQL & Redis)
```bash
cd infrastructure
docker compose up -d
docker ps
```
> **Port Mapping:** Local containers are mapped to **`localhost:5433`** (PostgreSQL 16) and **`localhost:6380`** (Redis 7) to avoid conflicts with default host installations. On first boot, `init-databases.sql` automatically provisions `account_db`, `transaction_db`, and `customer_db`.

### 3. Boot the Microservices (in order)
1. Start **`service-registry`** (`services/service-registry`) — Eureka Dashboard available at `http://localhost:8761`.
2. Start **`account-service`** (`services/account-service`) — automatically applies Flyway `V1` migrations to `account_db`, validates JPA entities, and registers with Eureka on port `8081`.

---

## Development Roadmap

- [x] **Phase 0 — Monorepo & Infrastructure:** Git workflow, Eureka Service Registry, Dockerized PostgreSQL 16 & Redis 7 with isolated schemas
- [ ] **Phase 1 — Core Account & Payment Engine:**
  - [x] `account-service` Flyway `V1` schema, immutable ledger entities, pessimistic locking repositories, DTOs, global error handler, and service layer
  - [ ] `account-service` REST controllers & atomic double-entry debit/credit posting
  - [ ] `api-gateway` dynamic routing & Redis rate limiting
  - [ ] `transaction-service` with Redis idempotency keys & internal transfers
- [ ] **Phase 2 — Security & Banking Governance:** Keycloak OAuth2/JWT integration, `customer-service` KYC onboarding, and Maker-Checker approval workflow
- [ ] **Phase 3 — Event-Driven & Fault Tolerance:** Apache Kafka event streaming, `notification-audit-service`, mock external CEFTS switch, Resilience4j circuit breakers, and Saga rollbacks
- [ ] **Phase 4 — Observability, Testing & Web UI:** Zipkin tracing, Prometheus/Grafana dashboards, Testcontainers integration tests, and Next.js Customer & Staff Web Portal

---

## Author

**Abdullah Fahman** ([@FHMNx](https://github.com/FHMNx))  
*BSc (Hons) Software Engineering Undergraduate — Building resilient backend & enterprise fintech systems.*
