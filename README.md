# Lensa.in

Full-stack eyewear e-commerce web application built with **Java 17**, **Jakarta Servlet 6**, **JSP**, **Maven**, and **MySQL**, featuring a **Simple Additive Weighting (SAW)** recommendation engine and an interactive **Virtual Try-On Studio**.

## Key Features

- **Product Catalog & 5-Criteria Smart Search** — 50 curated products (46 eyewear models across Luxury & Ultra Limited editions plus 4 accessories) with search by name, frame shape, color, gender, and usage, along with filtering, sorting, and product variants.
- **Decision Support System (SAW Method)** — Transparent eyewear recommendation assistant using Simple Additive Weighting across 4 criteria with normalized decision matrix breakdowns.
- **Virtual Try-On Studio** — 46 eyewear models supporting live camera AI face tracking, 4 face-shape simulations, custom photo upload, position/scale/tilt/tint controls, and PNG snapshot export.
- **Authentication & Order Workflow** — BCrypt password hashing (`jBCrypt`), session shopping cart, saved addresses, atomic stock deduction at checkout, bank transfer payment proof upload, and detailed order history.
- **Admin Dashboard** — Product CRUD with persistent external image storage, stock management, product archiving, payment proof verification, and full order/payment lifecycle management (automatic stock restoration on cancellation).
- **Production-Ready Architecture** — HikariCP connection pooling, protected private views under `WEB-INF/views`, JUnit 5 test suite, and Docker / Render deployment support.

## Tech Stack

| Layer | Technology |
| --- | --- |
| Backend | Java 17, Jakarta Servlet 6, JSP |
| Database & Pooling | MySQL 8+, HikariCP, JDBC |
| Security | jBCrypt, Prepared Statements, Protected Views |
| Build & Test | Apache Maven, JUnit 5 |
| Deployment | Apache Tomcat 10.1+, Docker |

## Getting Started

### Prerequisites

- Java 17+
- Apache Maven 3.9+
- MySQL 8+
- Jakarta Servlet 6 compatible container (e.g., Apache Tomcat 10.1+)

### Local Setup

1. **Initialize the database**

   ```bash
   mysql -u root -p < database/schema.sql
   # Optional: manually seed initial catalog (also auto-seeded on first access)
   mysql -u root -p < database/seed-products.sql
   ```

2. **Configure environment variables** (optional — defaults to local MySQL `127.0.0.1:3306/lensa_in_db`)

   ```bash
   export LENSAIN_DB_URL="jdbc:mysql://127.0.0.1:3306/lensa_in_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Jakarta"
   export LENSAIN_DB_USER="root"
   export LENSAIN_DB_PASSWORD=""
   export LENSAIN_UPLOAD_DIR="$HOME/.lensain-data/uploads"
   ```

3. **Run tests and build WAR**

   ```bash
   mvn test
   mvn package
   ```

4. **Deploy** `target/LensaIn.war` to Apache Tomcat 10.1+ (or deploy with Docker using the included `Dockerfile` — see [DEPLOY.md](DEPLOY.md)).

5. **Promote an Admin Account**
   Register an account via the web UI (default `admin@gmail.com`), then run `database/promote-admin.sql` against `lensa_in_db` and log back in.

## Project Structure

```text
├── database/          # SQL schemas, catalog seed, and admin promotion script
├── docker/            # Container entrypoint scripts
├── src/
│   ├── main/java/     # Controllers (Servlets), DAOs, Models, Services, Utilities
│   ├── main/webapp/   # JSP views, static assets, Virtual Try-On scripts
│   └── test/          # JUnit 5 unit tests
├── Dockerfile
├── DEPLOY.md
└── pom.xml
```
