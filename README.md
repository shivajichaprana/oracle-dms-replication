# Oracle to S3 DMS Replication

[![Terraform](https://img.shields.io/badge/Terraform-1.0%2B-blue)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-DMS-orange)](https://aws.amazon.com/dms/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Terraform configuration to replicate Oracle databases to AWS S3 using Database Migration Service (DMS). Perfect for data lakes, analytics, and backup scenarios.

## 🚀 Features

- **Production Ready**: Enterprise-grade security and validation
- **Existing Infrastructure**: Works with your current Oracle setup
- **Secure by Default**: S3 encryption and access controls
- **Validated Inputs**: Comprehensive input validation
- **Monitoring**: CloudWatch logging included

## 📋 Prerequisites

- AWS CLI configured with appropriate permissions
- Terraform >= 1.0
- Existing VPC with at least 2 subnets in different AZs
- Oracle database with DMS user configured

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Oracle Server  │───▶│   AWS DMS       │───▶│   S3 Bucket     │
│  (Existing)     │    │  Replication    │    │  (Created)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🔐 Required Oracle Permissions

Create a DMS user in your Oracle database with these **read-only** permissions:

```sql
-- Connect to Oracle as SYS or privileged user
-- For Pluggable Database (12c+), connect to the PDB

-- Create DMS user
CREATE USER dms_user IDENTIFIED BY <secure_password>;

-- System Privileges (Read-Only)
GRANT CREATE SESSION TO dms_user;
GRANT SELECT ANY DICTIONARY TO dms_user;
GRANT SELECT ANY TABLE TO dms_user;
GRANT LOGMINING TO dms_user;  -- Oracle 12c+

-- Roles (Read-Only)
GRANT CONNECT TO dms_user;
GRANT SELECT_CATALOG_ROLE TO dms_user;

-- Object Privileges (Read-Only)
GRANT EXECUTE ON DBMS_LOGMNR TO dms_user;
GRANT SELECT ON <schema>.<table> TO dms_user;  -- For each table to replicate
```

> ⚠️ **Note**: These permissions are production-safe and provide read-only access only.

## 🚀 Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/oracle-dms-replication.git
   cd oracle-dms-replication
   ```

2. **Configure variables**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Deploy infrastructure**
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## ⚙️ Configuration

### Required Variables

| Variable | Description | Example |
|----------|-------------|----------|
| `vpc_id` | Existing VPC ID | `vpc-12345678` |
| `oracle_server_ip` | Oracle server IP address | `10.0.1.100` |
| `oracle_password` | DMS user password | `SecurePass123` |

### Optional Variables

| Variable | Description | Default |
|----------|-------------|----------|
| `aws_region` | AWS region | `us-east-1` |
| `oracle_database_name` | Oracle service name | `XEPDB1` |
| `dms_instance_class` | DMS instance type | `dms.c5.large` |

## 📋 Prerequisites

- AWS CLI configured with DMS permissions
- Terraform >= 1.0 installed
- Existing VPC with ≥ 2 subnets in different AZs
- Oracle database (11g+) with:
  - DMS user configured with required permissions
  - Oracle listener running on port 1521
  - Network connectivity from DMS subnets

## 🧪 Testing & Validation

1. **Test DMS endpoints**
   ```bash
   aws dms test-connection \
     --replication-instance-arn $(terraform output -raw dms_replication_instance_arn) \
     --endpoint-arn $(terraform output -raw oracle_source_endpoint_arn)
   ```

2. **Start replication task**
   ```bash
   aws dms start-replication-task \
     --replication-task-arn $(terraform output -raw replication_task_arn) \
     --start-replication-task-type start-replication
   ```

3. **Monitor progress**
   - Check CloudWatch logs: `/aws/dms/oracle-dms-instance`
   - Verify data in S3 bucket

## 📊 Outputs

After deployment, Terraform provides these outputs:

- `dms_replication_instance_arn` - DMS instance ARN
- `oracle_source_endpoint_arn` - Oracle endpoint ARN
- `s3_target_endpoint_arn` - S3 endpoint ARN
- `s3_target_bucket` - S3 bucket name
- `replication_task_arn` - Replication task ARN

## 🛡️ Security Features

- ✅ S3 bucket encryption (AES-256)
- ✅ S3 public access blocked
- ✅ IAM least privilege access
- ✅ VPC-only DMS instance
- ✅ Input validation for all variables

## 💰 Cost Optimization

- DMS instance runs only when needed
- S3 storage with lifecycle policies
- CloudWatch logs with 7-day retention
- Use `terraform destroy` to clean up resources

## 🔧 Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| Endpoint test fails | Check Oracle listener and network connectivity |
| Permission denied | Verify DMS user has required Oracle permissions |
| Subnet error | Ensure VPC has ≥ 2 subnets in different AZs |
| Task fails | Check CloudWatch logs for detailed error messages |

## 🤝 Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## 📜 License

This project is licensed under the MIT License - see [LICENSE](LICENSE) for details.

## ⭐ Support

If this project helped you, please give it a star! For issues or questions, please use GitHub Issues.