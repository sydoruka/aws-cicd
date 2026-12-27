## Project Overview

A small multi-service web app that is deployed to AWS via Terraform. 
The app itself is a page that checks whether it can reach a PostgreSQL database and a Redis cache, as the correctly working infrastructure is the aim of the project. 


## AWS Architecture

![Architecture Diagram](/images/Architecture.png)

**Request path.** Route 53 resolves the domain to an Application Load Balancer, which terminates HTTPS using an ACM certificate. It forwards requests to one of two EC2 instances, each in its own public subnet. PostgreSQL (RDS) and Redis (ElastiCache) sit in private subnets and accept connections only from inside the VPC.

**Deploy path.** Each service has its own GitHub Actions workflow for updates in ECR and deployment to EC2 instances.
