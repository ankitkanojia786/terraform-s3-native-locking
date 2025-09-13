# Manual Pipeline Setup (No GitHub Token Required)

## 🎯 **Option 3: Manual Pipeline Triggers**

### **Step 1: Deploy Infrastructure + Pipeline**
```bash
# Create S3 state bucket
aws s3 mb s3://ankit-my-terraform-state-bucket --region us-east-1
aws s3api put-bucket-versioning --bucket ankit-my-terraform-state-bucket --versioning-configuration Status=Enabled

# Deploy everything
terraform init
terraform apply
```

### **Step 2: Upload Source Code to Pipeline**
```bash
# Create source zip file
zip -r source.zip . -x "*.terraform*" "*.tfstate*" "*.zip"

# Get pipeline artifacts bucket name
ARTIFACTS_BUCKET=$(terraform output -raw pipeline_artifacts_bucket)

# Upload source code
aws s3 cp source.zip s3://$ARTIFACTS_BUCKET/source.zip
```

### **Step 3: Trigger Pipeline Manually**
```bash
# Get pipeline name
PIPELINE_NAME=$(terraform output -raw codepipeline_name)

# Start pipeline execution
aws codepipeline start-pipeline-execution --name $PIPELINE_NAME

# Monitor pipeline status
aws codepipeline get-pipeline-state --name $PIPELINE_NAME
```

## 🧪 **Testing S3 Native Locking**

### **Test 1: Basic Pipeline Execution**
```bash
# Start pipeline
aws codepipeline start-pipeline-execution --name s3-native-test-pipeline

# Monitor locks during execution
watch -n 5 'aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock'
```

### **Test 2: Concurrent Operations**
```bash
# Terminal 1: Start pipeline
aws codepipeline start-pipeline-execution --name s3-native-test-pipeline

# Terminal 2: Try local terraform (should be blocked)
terraform plan
```

### **Test 3: Manual Approval Testing**
```bash
# Start pipeline and let it reach approval stage
aws codepipeline start-pipeline-execution --name s3-native-test-pipeline

# Check pipeline status
aws codepipeline get-pipeline-state --name s3-native-test-pipeline

# Approve manually via AWS Console or CLI
aws codepipeline put-approval-result \
  --pipeline-name s3-native-test-pipeline \
  --stage-name Approval \
  --action-name ManualApproval \
  --result summary="Approved for testing",status=Approved \
  --token $(aws codepipeline get-pipeline-state --name s3-native-test-pipeline --query 'stageStates[?stageName==`Approval`].actionStates[0].latestExecution.token' --output text)
```

## 📊 **Monitoring Commands**

### **Pipeline Status**
```bash
# Check pipeline status
aws codepipeline get-pipeline-state --name s3-native-test-pipeline

# Get pipeline execution history
aws codepipeline list-pipeline-executions --pipeline-name s3-native-test-pipeline

# View CodeBuild logs
aws logs tail /aws/codebuild/s3-native-test-terraform-plan --follow
```

### **S3 Lock Monitoring**
```bash
# Check for active locks
aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock

# Monitor lock creation/deletion
watch -n 2 'echo "=== $(date) ===" && aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock || echo "No locks found"'

# View lock content (if exists)
aws s3 cp s3://ankit-my-terraform-state-bucket/state/terraform.tfstate.tflock - 2>/dev/null | jq . || echo "No lock file"
```

## 🔄 **Update and Re-test Workflow**

### **When You Make Changes:**
```bash
# 1. Update source code
# Edit your .tf files

# 2. Create new source zip
zip -r source.zip . -x "*.terraform*" "*.tfstate*" "*.zip"

# 3. Upload to pipeline
aws s3 cp source.zip s3://$(terraform output -raw pipeline_artifacts_bucket)/source.zip

# 4. Trigger pipeline
aws codepipeline start-pipeline-execution --name $(terraform output -raw codepipeline_name)
```

## 🎯 **Test Scenarios to Execute**

### **Scenario 1: Single Pipeline Run**
- ✅ Upload source code
- ✅ Trigger pipeline manually
- ✅ Verify `.tflock` appears during plan/apply
- ✅ Check infrastructure deployment

### **Scenario 2: Concurrent Pipeline + Local**
- ✅ Start pipeline
- ✅ Run `terraform plan` locally during pipeline
- ✅ Verify local operation blocked

### **Scenario 3: Pipeline Failure Recovery**
- ✅ Introduce terraform error
- ✅ Trigger pipeline
- ✅ Verify lock cleanup after failure

### **Scenario 4: Manual Approval Workflow**
- ✅ Let pipeline reach approval stage
- ✅ Wait 30 minutes
- ✅ Approve and continue
- ✅ Verify no lock issues during wait

## 📋 **Quick Commands Reference**

```bash
# Deploy infrastructure
terraform apply

# Upload source and trigger pipeline
zip -r source.zip . -x "*.terraform*" "*.tfstate*" "*.zip"
aws s3 cp source.zip s3://$(terraform output -raw pipeline_artifacts_bucket)/source.zip
aws codepipeline start-pipeline-execution --name $(terraform output -raw codepipeline_name)

# Monitor locks
watch -n 5 'aws s3 ls s3://ankit-my-terraform-state-bucket/ --recursive | grep .tflock'

# Check pipeline status
aws codepipeline get-pipeline-state --name $(terraform output -raw codepipeline_name)
```

## 🚨 **Troubleshooting**

### **Pipeline Won't Start**
- Check source.zip exists in artifacts bucket
- Verify IAM permissions for CodePipeline role

### **Lock Issues**
- Remove stuck locks: `aws s3 rm s3://ankit-my-terraform-state-bucket/state/terraform.tfstate.tflock`
- Check CodeBuild logs for errors

### **Infrastructure Issues**
- Start with smaller resources: `terraform apply -target=aws_vpc.main`
- Check AWS service limits

**Ready to test S3 native locking with manual pipeline triggers!**