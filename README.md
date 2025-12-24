# Infrastructure deployment exercise

## Current file structure
├── main.tf                       # Providers and core configuration<br>
├── variables.tf                  # All input variables<br>
├── locals.tf                     # Common tags and shared values<br>
├── data.tf                       # Data sources <br>
│<br>
├── network.tf                    # VPC, subnets, NAT, IGW, routing tables<br>
├── ec2.tf                        # ALB, security groups, launch template, Auto Scaling Group<br>
├── rds.tf                        # RDS security group, subnet group, MySQL instance<br>
├── secrets.tf                    # SSH key and RDS password in AWS Secrets Manager<br>
├── iam.tf                        # IAM roles and instance profiles<br>
├── vpc-flow-logs.tf              # VPC Flow Logs configured for S3<br>
│<br>
├── backend/                      # Remote backend state setup<br>
│   ├── create-backend.tf         # Creates S3 bucket and DynamoDB table<br>
│   └── output.tf                 # Outputs backend resource names<br>
│<br>
├── user-data/                    # EC2 instance bootstrap<br>
│   ├── script.sh.tpl             # User data script template<br>
│   └── index.html.tpl            # HTML template for the web server<br>
│<br>
├── images/                       # Architecture diagrams<br>
│   └── diagram.png               # Infrastructure diagram<br>
│<br>
├── .gitignore                    # Excludes state files and secrets<br>
└── README.md                     # ReadMe file<br>

# Deployment Steps
## 1. Create the Remote Backend
Before deploying the main infrastructure, you must create the secure remote backend for Terraform state.

### Navigate to the backend directory and initialize
```bash
cd backend/
terraform init
terraform apply
```
### Note the outputs: state_bucket_name and lock_table_name

## 2. Configure the Main Terraform Backend
Update the backend block in main.tf with the bucket and DynamoDB table names generated in the previous step.

## 3. Deploy the Main Infrastructure

### Return to the root directory and initialize with the new backend
```bash
cd ..
terraform init
```

### Review the execution plan
```bash
terraform plan
```

### Apply the configuration to create all resources
```bash
terraform apply
```



# SSH Key Access
The SSH private key for EC2 instance access is automatically generated and securely stored in AWS Secrets Manager.

### Where to Find It:
Secret Name: ${var.name}-ssh-key1 (e.g., myapp-ssh-key1)
Location: AWS Secrets Manager in your AWS console

## How to Use It:
1. Retrieve the key from Secrets Manager:
```bash
aws secretsmanager get-secret-value --secret-id "myapp-ssh-key1" \
  --query SecretString --output text > my-key.pem
  ```

2. Set proper permissions:
```bash
chmod 400 my-key.pem
```

3. SSH to your EC2 instances:
```bash
ssh -i my-key.pem ec2-user@<your-instance-private-ip>
```

Note: The key is only stored in the encrypted Secrets Manager and Terraform state - it's not saved locally by default.
---

# How Would Future Applications Obtain The Load Balancer's DNS name

## SSM Parameter Store (Runtime Access)
Store the DNS name in Parameter Store for applications to retrieve at runtime.

### First, add to your Terraform:
```hcl
# In your Terraform configuration (e.g., outputs.tf or main.tf)
resource "aws_ssm_parameter" "alb_endpoint" {
  name        = "/${var.environment}/app/alb/dns_name"
  description = "Load Balancer DNS endpoint"
  type        = "String"
  value       = aws_lb.app_lb.dns_name
  
  tags = {
    ManagedBy = "terraform"
  }
}
```

### Then your application retrieves it:
```python
# Python example
import boto3

client = boto3.client('ssm')
response = client.get_parameter(Name='/production/app/alb/dns_name')
endpoint = response['Parameter']['Value']
# Use endpoint in your application
```

### **Required IAM Permission:**
Your application orchestrator needs this in its IAM role:
```json
{
  "Effect": "Allow",
  "Action": "ssm:GetParameter",
  "Resource": "arn:aws:ssm:*:*:parameter/production/app/alb/dns_name"
}
```

---

# Assumptions
1. Account level EBS encryption is turned on.
2. The focus is on functionality and not production grade redundancies.
3. The user and/or tester has administrator access to the AWS console where this will be deployed.
4. Basic network isolation (VPC, subnets, security groups) provides sufficient security for this exercise.
5. The infrastructure is temporary and will be destroyed after testing, so persistent data backups and long-term logging are not required.
6. There are no conflicting pre-existing S3 bucket that would block creation.
7. There are no AWS Config rules or compliance requirements that will flag the lack of SSL/TLS on the ALB.

---

# Production CD Pipeline Considerations

These are the production-ready considerations for building a secure, reliable, and observable Continuous Delivery pipeline on AWS.

## 1. HTTPS and Certificates for the ALB
- Replace HTTP with HTTPS on the Application Load Balancer
- Use AWS Certificate Manager (ACM) to provision and manage TLS/SSL certificates
- Configure HTTPS listeners and redirect HTTP → HTTPS to enforce encryption



## 2. Domain Join for EC2 Instances
- Join EC2 instances to a domain using Active Directory or AWS Directory Service
- Replace SSH key authentication with domain-based authentication
- Centralize identity and access control for operational consistency and security



## 3. Backup and Snapshot Policies
- **RDS Database**
  - Enable automated backups
  - Set retention to 35 days
- **EBS Volumes**
  - Schedule automated periodic snapshots for critical volumes
- **Disaster Recovery**
  - Implement cross-region replication for mission-critical systems



## 4. Observability and Monitoring
- **Functional Availability**
  - Route 53 health checks
  - CloudWatch alarms
- **Security Monitoring**
  - VPC Flow Logs
  - GuardDuty
  - AWS Security Hub
- **Performance Monitoring**
  - CloudWatch metrics for ALB, EC2, and RDS



## 5. Quality Gates in the Pipeline
Pipeline Stages:
1. Validate          → terraform validate
2. Plan              → terraform plan -out=tfplan
3. Security Scan     → tfsec / checkov
4. Compliance Check  → OPA policies
5. Apply to Staging  → Auto-deploy
6. Manual Approval   → Required for production
7. Apply to Prod     → terraform apply tfplan
8. Post-Deploy       → Health checks & smoke tests

## 6. Modular Terraform Structure
modules/<br>
├── networking/<br>
├── compute/<br>
├── database/<br>
├── security/<br>
└── monitoring/<br>
<br>
environments/<br>
├── dev/<br>
├── staging/<br>
└── prod/<br>

## 7. Secrets Management and CD Permissions

- Store sensitive pipeline credentials securely using CI/CD secret stores
- Assign least-privilege IAM roles for deployment processes
- Allow pipeline IAM role access to:
- AWS Secrets Manager for deployment variables
- S3 and DynamoDB for Terraform state backend

## 8. Safe Production Promotion

- Use immutable tfplan artifacts carried from approval stage to production
- Schedule production deployments within defined maintenance windows