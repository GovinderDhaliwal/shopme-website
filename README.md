# Serverless Global E-Commerce Website on AWS

## Introduction

This project was built to create a **cost-effective and secure e-commerce website** that showcases a product catalog with **high-resolution images** and delivers **fast loading times for global customers**.

Many traditional e-commerce solutions rely on server-based architectures that are expensive to scale, difficult to secure, and slow for international users. The goal of this project was to demonstrate how a **fully serverless, cloud-native architecture** can solve these challenges while maintaining performance, security, and reliability.

---

## Architecture & Tech Stack

### Architecture Overview

![Architecture](architecture.drawio)

### AWS Services Used

| Service | Purpose |
|---|---|
| **Amazon CloudFront** | Global content delivery network for low-latency access |
| **Amazon S3** | Static website hosting and product image storage |
| **AWS WAF** | Protection against malicious web traffic (SQL injection) |
| **AWS IAM** | S3 replication role for cross-region access |
| **Amazon CloudWatch** | Request metrics and monitoring dashboard |
| **GitHub Actions** | CI/CD pipeline for automated deployments |

### Request Flow

1. Users open the website in their browser.
2. CloudFront checks for cached content at the nearest edge location.
3. If cached, content is delivered immediately. If not, CloudFront retrieves it from S3 and caches it.
4. WAF inspects and filters every request before content is served (SQL injection protection).
5. S3 serves the static website files and high-resolution product images via Origin Access Control (OAC).
6. CloudWatch collects request metrics and publishes them to a monitoring dashboard.

### Key Architecture Benefits

- Serverless and fully managed — no servers to provision or patch
- Highly available and fault tolerant
- Globally distributed for fast performance via CloudFront edge locations
- Secure by default: HTTPS-only, WAF-protected, all S3 access via OAC (SigV4)
- Cost-efficient pay-as-you-go pricing
- **Disaster recovery** with S3 Cross-Region Replication to `us-west-2`
- **Automated CI/CD** via GitHub Actions on every push to `main`

---

## Infrastructure Details

### Primary Region — `us-east-1` (N. Virginia)
- Website S3 bucket with static hosting and versioning
- Images S3 bucket with versioning and lifecycle rules
- CloudFront distribution with OAC for both buckets
- WAF Web ACL (AWS Managed SQL injection rule set)
- S3 lifecycle rules: 60 days → Standard-IA, 180 days → Glacier
- IAM replication role

### Secondary Region — `us-west-2` (Oregon) — Disaster Recovery
- Website DR bucket (replication destination)
- Images DR bucket (replication destination)
- S3 Cross-Region Replication keeps both regions in sync automatically

> **Note:** The stack must be deployed in `us-east-1`. The WAF Web ACL uses `Scope: CLOUDFRONT`, which AWS only accepts through the us-east-1 control plane.

---

## Deployment Instructions

This project is deployed using **AWS CloudFormation** to make the setup simple and repeatable.

### Prerequisites

- An AWS account
- AWS CLI installed and configured (`aws configure`)
- PowerShell (Windows) or Bash
- IAM permissions: `cloudformation:*`, `s3:*`, `cloudfront:*`, `wafv2:*`, `iam:*`

### Deployment Steps

**1. Clone the Repository**

```bash
git clone https://github.com/Govinder-1992/shopme-website.git
cd shopme-website
```

**2. Deploy Both Stacks**

The deploy script handles everything: DR stack first, then the main stack, file uploads, and CloudFront invalidation.

```powershell
.\deploy.ps1 `
  -BucketName my-shopme-website-2026 `
  -ImagesBucketName my-shopme-images-2026 `
  -DestinationBucketName my-shopme-website-dr-2026 `
  -DestinationImagesBucketName my-shopme-images-dr-2026
```

**3. Upload Product Images**

```powershell
aws s3 sync images/ s3://my-shopme-images-2026/images/ --region us-east-1
```

**4. Get the Website URL**

```powershell
aws cloudformation describe-stacks `
  --stack-name shopme-website `
  --region us-east-1 `
  --query "Stacks[0].Outputs[?OutputKey=='CloudFrontURL'].OutputValue" `
  --output text
```

**5. Access the Website**

Open the CloudFront URL in your browser. Your e-commerce website is now live and globally accessible.

---

## CI/CD Pipeline

Every push to the `main` branch automatically:
1. Uploads updated HTML, CSS, and JS files to S3
2. Syncs the `images/` folder to the images bucket
3. Invalidates the CloudFront cache so changes are live within ~60 seconds

### Required GitHub Secrets

| Secret | Description |
|---|---|
| `AWS_ACCESS_KEY_ID` | IAM user access key |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key |
| `S3_BUCKET_NAME` | Primary website bucket name |
| `IMAGES_BUCKET_NAME` | Primary images bucket name |

---

## Verifying the Deployment

**Check stack status:**
```powershell
aws cloudformation describe-stacks --stack-name shopme-website --region us-east-1 --query "Stacks[0].StackStatus" --output text
aws cloudformation describe-stacks --stack-name shopme-website-dr --region us-west-2 --query "Stacks[0].StackStatus" --output text
```

**Check replication status:**
```powershell
aws s3api head-object --bucket my-shopme-images-2026 --key images/nike-airmax-1.jpg --region us-east-1 --query "ReplicationStatus"
```

**Check lifecycle rules:**
```powershell
aws s3api get-bucket-lifecycle-configuration --bucket my-shopme-images-2026 --region us-east-1
```

---

## Results

### Live Demo
👉 **[https://d2j983v37x7j2l.cloudfront.net](https://d2j983v37x7j2l.cloudfront.net)**

### Website Screenshot

![Shopme Website](screenshot.png)

- Fully functional e-commerce static website
- Fast page load times for global users via CloudFront edge caching
- Secure HTTPS access with web traffic protection
- Optimized delivery of high-resolution product images
- Automated deployments via GitHub Actions
- Disaster recovery with cross-region replication to `us-west-2`

---

## Impact & Value

### Technical Impact

- Improved performance using global CDN caching
- Reduced infrastructure complexity with a serverless design
- Enhanced security using WAF and SSL/TLS encryption
- Lower operational costs with managed AWS services

### Business Value

- Better user experience for global customers
- Increased reliability and uptime with DR failover capability
- Cost savings from eliminating server maintenance
- Scalable architecture ready for traffic spikes

### Key Learnings

- Designing production-ready cloud architectures
- Implementing secure, high-performance content delivery
- Configuring S3 Cross-Region Replication for disaster recovery
- Automating deployments with GitHub Actions and AWS CloudFormation
- Optimizing cost and performance using AWS best practices

---

⭐ If you found this project helpful, feel free to star the repository!
