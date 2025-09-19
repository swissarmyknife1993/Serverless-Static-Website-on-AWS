# Serverless Static Website on AWS

This project demonstrates how to deploy a secure, fast, and cost-effective static website using modern Infrastructure as Code practices. The entire infrastructure is provisioned on AWS using Terraform.

The website is hosted in an S3 bucket and served to users globally through Amazon CloudFront, which provides low-latency content delivery and a free SSL certificate for HTTPS.

**Live Site URL:** [dw1pgguf8y30oi.cloudfront.net](https://dw1pgguf8y30oi.cloudfront.net)

---

## Architecture

This project follows a standard serverless web hosting architecture on AWS:

* **Amazon S3 (Simple Storage Service):** An S3 bucket is configured to host the static website files (`index.html`, `style.css`, etc.).
* **Amazon CloudFront:** A CloudFront distribution acts as the Content Delivery Network (CDN). It caches the website content at edge locations around the world, ensuring fast load times for all users. It also provides a secure HTTPS connection.
* **Origin Access Identity (OAI):** To enhance security, the S3 bucket is made private. Users cannot access the website files directly. They can only access the content through CloudFront, thanks to an Origin Access Identity.

## Core Concepts Demonstrated
* Serverless Hosting
* Content Delivery Network (CDN)
* Infrastructure as Code (IaC)
* Security Best Practices