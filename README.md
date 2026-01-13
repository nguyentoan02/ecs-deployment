# ECS Application

A full-stack web application for managing authors and books, deployed on AWS using ECS (Elastic Container Service). The system consists of a React frontend, Express.js backend API, MySQL database, and comprehensive AWS infrastructure managed with Terraform.

## System Architecture

The application is built with a microservices-oriented architecture:

-  **Frontend**: React + TypeScript application with Vite build tool
-  **Backend**: Express.js REST API with MySQL database
-  **Infrastructure**: AWS cloud infrastructure with Terraform
   -  VPC with public and private subnets
   -  ECS Fargate for container orchestration
   -  RDS MySQL for database
   -  Application Load Balancer (ALB) for traffic routing
   -  ECR for container image storage
   -  Secrets Manager for secure configuration
   -  ACM for SSL/TLS certificates

## Project Structure

```
ecs/
├── frontend/          # React + TypeScript frontend application
├── backend/           # Express.js REST API
├── infra/             # Terraform infrastructure as code
└── README.md          # This file
```

## Components

### Frontend

The frontend is a React application built with TypeScript and Vite. It provides a user interface for managing authors and books with features such as:

-  Author management (CRUD operations)
-  Book management (CRUD operations)
-  Responsive design with Tailwind CSS
-  Modern UI components with Ant Design

See `frontend/README.md` for detailed frontend documentation.

### Backend

The backend is a Node.js Express API that provides RESTful endpoints for managing authors and books. Key features:

-  RESTful API design
-  MySQL database with connection pooling
-  Structured logging with Pino
-  Health check endpoints
-  Docker containerization
-  Error handling middleware

See `backend/README.md` for detailed backend documentation.

### Infrastructure

The infrastructure is defined using Terraform and deploys all AWS resources needed to run the application:

-  VPC networking with public and private subnets
-  RDS MySQL database in private subnets
-  ECS Fargate cluster and service
-  Application Load Balancer with SSL termination
-  ECR repository for Docker images
-  Security groups for network isolation
-  Secrets Manager for secure credential storage

See `infra/README.md` for detailed infrastructure documentation.

## Getting Started

### Prerequisites

-  Node.js 20+ and npm
-  Docker and Docker Compose (for local development)
-  MySQL 8.0+ (for local development)
-  AWS CLI configured with credentials
-  Terraform >= 1.0
-  Git

### Local Development Setup

#### 1. Backend Setup

```bash
cd backend
npm install
cp .env.example .env  # Configure your database credentials
npm run dev
```

The backend API will be available at `http://localhost:3200`

#### 2. Frontend Setup

```bash
cd frontend
npm install
npm run dev
```

The frontend will be available at `http://localhost:5173`

#### 3. Database Setup

Create the database and run migrations:

```bash
mysql -u root -p < backend/db.sql
```

### Production Deployment

#### 1. Build and Push Docker Image

```bash
cd backend
docker build -t your-ecr-repo/backend:latest .
docker push your-ecr-repo/backend:latest
```

#### 2. Deploy Infrastructure

```bash
cd infra
./setup.sh
```

Or manually:

```bash
cd infra/infrastructure
terraform init -backend-config=../global/backend.hcl
terraform plan -var-file=../envs/prod.tfvars
terraform apply -var-file=../envs/prod.tfvars
```

#### 3. Configure Frontend

Update the frontend API endpoint to point to your ALB DNS name, then build and deploy:

```bash
cd frontend
npm run build
# Deploy the dist/ folder to your hosting service (S3 + CloudFront, etc.)
```

## API Endpoints

### Authors

-  `GET /api/authors` - List all authors
-  `POST /api/authors` - Create a new author
-  `PUT /api/authors/:id` - Update an author
-  `DELETE /api/authors/:id` - Delete an author

### Books

-  `GET /api/books` - List all books
-  `POST /api/books` - Create a new book
-  `PUT /api/books/:id` - Update a book
-  `DELETE /api/books/:id` - Delete a book

### Health Check

-  `GET /health` - Health check endpoint

## Database Schema

The application uses a MySQL database with two main tables:

-  **author**: Stores author information (id, name, birthday, bio, timestamps)
-  **book**: Stores book information (id, title, releaseDate, description, pages, authorId, timestamps)

Books have a foreign key relationship to authors.

## Environment Variables

### Backend

-  `PORT`: Server port (default: 3200)
-  `DB_HOST`: Database host
-  `DB_PORT`: Database port (default: 3306)
-  `DB_USER`: Database username
-  `DB_PASSWORD`: Database password
-  `DB_NAME`: Database name
-  `DB_CONN_LIMIT`: Connection pool limit (default: 10)

### Infrastructure

See `infra/README.md` for infrastructure configuration variables.

## Security

-  Database credentials stored in AWS Secrets Manager
-  HTTPS enforced via Application Load Balancer
-  Security groups restrict network access
-  ECS tasks run in private subnets
-  IAM roles follow least privilege principle
-  Non-root user in Docker containers

## Monitoring and Logging

-  Application logs via Pino structured logging
-  CloudWatch Logs for ECS container logs
-  Health check endpoint for load balancer monitoring
-  RDS monitoring via CloudWatch metrics

## Scaling

The infrastructure supports horizontal scaling:

-  ECS service can be configured with auto-scaling policies
-  Application Load Balancer distributes traffic across multiple tasks
-  RDS supports read replicas for read scaling
-  Connection pooling in the backend handles concurrent requests

## Cost Optimization

-  Use Fargate Spot for non-production workloads
-  Right-size RDS instances based on actual usage
-  Implement ECR lifecycle policies to clean up old images
-  Use CloudWatch alarms to monitor costs

## Maintenance

### Updating the Application

1. Build and push new Docker image to ECR
2. Update ECS service to use new image
3. ECS will perform rolling deployment

### Updating Infrastructure

1. Modify Terraform configuration
2. Run `terraform plan` to review changes
3. Run `terraform apply` to deploy changes

### Database Backups

RDS automated backups are configured. Manual snapshots can be created via AWS Console or CLI.

## Troubleshooting

### Backend Issues

-  Check ECS task logs in CloudWatch
-  Verify database connectivity from ECS tasks
-  Check security group rules
-  Verify Secrets Manager permissions

### Infrastructure Issues

-  Review Terraform state for resource status
-  Check AWS service quotas
-  Verify IAM permissions
-  Review CloudWatch logs and metrics

### Database Issues

-  Check RDS instance status in AWS Console
-  Review database logs
-  Verify security group allows traffic from ECS
-  Check connection pool settings

## Development Workflow

1. Make changes to frontend or backend code
2. Test locally with `npm run dev`
3. Build Docker image for backend changes
4. Push to ECR
5. Update ECS service (or use CI/CD pipeline)
6. Deploy frontend to hosting service

## CI/CD Integration

The infrastructure outputs values that can be used in CI/CD pipelines:

-  `execution_role_arn`: For ECS task execution
-  `database_secret_arn`: For accessing database credentials
-  `alb_dns_name`: For frontend API endpoint configuration

## Support and Documentation

-  Backend documentation: `backend/README.md`
-  Infrastructure documentation: `infra/README.md`
-  Frontend documentation: `frontend/README.md`
