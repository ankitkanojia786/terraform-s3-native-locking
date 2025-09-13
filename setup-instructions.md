# Setup Instructions for S3 Native Locking Test

## 🚀 **Quick Setup Guide**

### **Step 1: GitHub Personal Access Token**
1. Go to GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Click "Generate new token (classic)"
3. Select scopes: `repo`, `admin:repo_hook`
4. Copy the token (starts with `ghp_`)

### **Step 2: Configure Terraform Variables**
```bash
# Copy example file
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars and set:
github_token = "ghp_your_actual_token_here"
```

### **Step 3: Create S3 State Bucket**
```bash
# Create bucket for Terraform state
aws s3 mb s3://ankit-my-terraform-state-bucket --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket ankit-my-terraform-state-bucket \
  --versioning-configuration Status=Enabled
```

### **Step 4: Deploy Infrastructure**
```bash
# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Deploy everything (infrastructure + pipeline)
terraform apply
```

### **Step 5: Push Code to GitHub**
```bash
# Initialize git (if not done)
git init

# Add all files
git add .

# Commit
git commit -m "S3 native locking test setup"

# Add remote (your repository)
git remote add origin https://github.com/ankitkanojia786/terraform-s3-native-locking.git

# Push to GitHub
git push -u origin main
```

## 🧪 **Testing S3 Native Locking**

### **Automatic Testing (via Pipeline)**
1. **Push changes** to GitHub → Pipeline triggers automatically
2. **Monitor pipeline** in AWS Console → CodePipeline
3. **Check locks** during execution:
   ```bash
   aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock
   ```

### **Manual Testing (Local)**
```bash
# Run concurrent test script
chmod +x concurrent-test.sh
./concurrent-test.sh

# Monitor locks manually
watch -n 2 'aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock'
```

## 📊 **What Gets Created**

### **Infrastructure (25+ Resources)**
- VPC with public/private subnets
- ECS cluster
- RDS MySQL database
- Application Load Balancer
- S3 buckets with versioning
- Security groups
- CloudWatch logs

### **CI/CD Pipeline**
- CodePipeline with 4 stages
- CodeBuild projects (plan/apply)
- S3 bucket for artifacts
- IAM roles with permissions

## 🔍 **Monitoring Commands**

### **Check Pipeline Status**
```bash
# Pipeline status
aws codepipeline get-pipeline-state --name s3-native-test-pipeline

# Build logs
aws logs tail /aws/codebuild/s3-native-test-terraform-plan --follow
```

### **Monitor S3 Native Locks**
```bash
# Check for active locks
aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock

# View lock content
aws s3 cp s3://ankit-my-terraform-state-bucket/state/terraform.tfstate.tflock - 2>/dev/null || echo "No lock"

# Monitor state file versions
aws s3api list-object-versions --bucket ankit-my-terraform-state-bucket --prefix state/
```

## 🎯 **Test Scenarios to Execute**

### **1. Basic Pipeline Test**
- Push code → Verify pipeline triggers
- Check `.tflock` appears during plan/apply
- Confirm infrastructure deploys successfully

### **2. Concurrent Operations Test**
- Start pipeline
- Run local `terraform plan` during pipeline
- Verify local operation is blocked

### **3. Manual Approval Test**
- Let pipeline reach approval stage
- Wait 30 minutes at approval
- Approve and verify apply continues

### **4. Pipeline Failure Test**
- Introduce terraform error
- Trigger pipeline
- Verify lock cleanup after failure

## 🚨 **Troubleshooting**

### **Common Issues**
1. **GitHub Token Error**: Check token permissions (repo, admin:repo_hook)
2. **S3 Bucket Error**: Ensure bucket exists and versioning enabled
3. **IAM Permissions**: CodeBuild role needs EC2, ECS, RDS permissions
4. **Lock Conflicts**: Use cleanup commands if locks get stuck

### **Cleanup Commands**
```bash
# Remove stuck locks
aws s3 rm s3://ankit-my-terraform-state-bucket/state/terraform.tfstate.tflock

# Destroy infrastructure
terraform destroy

# Delete S3 buckets (if needed)
aws s3 rb s3://ankit-my-terraform-state-bucket --force
```

## 📋 **Success Criteria**
- ✅ Pipeline deploys infrastructure successfully
- ✅ `.tflock` files appear/disappear during operations
- ✅ Concurrent operations properly blocked
- ✅ Manual approval workflow works
- ✅ Lock cleanup after failures

**Ready to test S3 native locking in production-like environment!**