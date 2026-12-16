# SecureFlow – Intelligent DevSecOps CI/CD Automation Platform

## 1. Project Overview
SecureFlow automates application build, testing and deployment using Jenkins, GitHub, Docker and Nginx.

## 2. Architecture
Developer → GitHub → Jenkins Pipeline → Docker Build → Health Tests → Deployment Script → Blue/Green Containers → Nginx → User

## 3. Technology Stack
- Git and GitHub
- Jenkins
- Docker
- Python and Flask
- Nginx
- Linux Ubuntu
- Bash scripting

## 4. CI/CD Pipeline
1. Checkout source code from GitHub.
2. Build Blue and Green Docker images.
3. Run application health tests.
4. Deploy the inactive environment.
5. Verify application health.
6. Switch Nginx traffic.
7. Preserve the previous container until deployment succeeds.

## 5. Blue-Green Deployment
Blue and Green are separate application environments. Nginx routes user traffic to the active environment. The deployment script checks the candidate before switching traffic.

## 6. Rollback and Recovery
The deployment script restores the previous container when final health checks or traffic switching fail. Existing backup containers are protected from deletion.

## 7. Security Controls
- Jenkins deployment permissions are restricted through sudoers.
- Docker images are built separately for both environments.
- Application health checks are performed before traffic switching.
- Sensitive environment files are excluded through .gitignore.
- Security scanning tools and security gates require separate implementation and evidence.

## 8. Database Migration
PostgreSQL and Alembic migration implementation is pending. The Expand-Migrate-Contract approach is proposed:
1. Expand schema compatibly.
2. Migrate existing data.
3. Validate the migration.
4. Contract by removing obsolete schema only after verification.

## 9. Compliance and Governance
RBI and PCI DSS v4.0 alignment requires documented access controls, audit logs, change management, data protection and separation of duties. Formal compliance certification is not claimed.

## 10. Performance
The project target is commit-to-production within 120 minutes. Actual pipeline duration must be measured and recorded using Jenkins build timestamps.

## 11. Testing Evidence
- Blue and Green image builds.
- Blue and Green application health checks.
- Successful Jenkins deployment.
- Nginx traffic switching.
- Rollback after simulated deployment failure.
- Existing-backup protection test.
- Live application response verification.

## 12. Project Planning
Phase 1: Application and Docker setup.
Phase 2: Jenkins CI pipeline.
Phase 3: Blue-Green deployment automation.
Phase 4: Health checks and rollback.
Phase 5: Security, database and compliance enhancements.
Phase 6: Documentation and final validation.

## 13. Current Limitations
Canary deployment, SAST, dependency scanning, Trivy security gates and PostgreSQL/Alembic migrations require implementation and testing before they can be considered complete.
