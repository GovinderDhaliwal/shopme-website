# deploy.ps1
# Deploys the Shopme static website to S3 via CloudFormation, then
# invalidates the CloudFront cache so updates are immediately visible.
#
# Prerequisites:
#   - AWS CLI installed and configured (aws configure)
#   - IAM permissions: cloudformation:*, s3:*, cloudfront:CreateInvalidation,
#                      wafv2:* (required to create/update the WAF Web ACL)
#
# Region requirement:
#   This stack MUST be deployed to us-east-1. The WAF Web ACL uses
#   Scope: CLOUDFRONT, which AWS only accepts via the us-east-1 control plane.
#   Deploying to any other region will fail with a WAFv2 scoping error.
#
# Usage:
#   .\deploy.ps1 -BucketName my-shopme-website-2026
#   .\deploy.ps1 -BucketName my-shopme-website-2026 -StackName shopme-website

param(
    [Parameter(Mandatory = $true)]
    [string]$BucketName,

    [Parameter(Mandatory = $true)]
    [string]$ImagesBucketName,

    # Cross-Region Replication destination bucket names (secondary region).
    [Parameter(Mandatory = $true)]
    [string]$DestinationBucketName,

    [Parameter(Mandatory = $true)]
    [string]$DestinationImagesBucketName,

    [Parameter(Mandatory = $false)]
    [string]$StackName = "shopme-website",

    [Parameter(Mandatory = $false)]
    [string]$DrStackName = "shopme-website-dr",

    # Must remain us-east-1 — WAF Web ACLs with Scope: CLOUDFRONT are a global
    # resource that AWS only accepts through the us-east-1 regional endpoint.
    [Parameter(Mandatory = $false)]
    [string]$Region = "us-east-1",

    # Secondary region for the disaster-recovery destination buckets.
    # Must differ from $Region (Cross-Region Replication requires two regions).
    [Parameter(Mandatory = $false)]
    [string]$SecondaryRegion = "us-west-2"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ScriptDir      = Split-Path -Parent $MyInvocation.MyCommand.Path
$TemplateFile   = Join-Path $ScriptDir "cloudformation.yaml"
$DrTemplateFile = Join-Path $ScriptDir "cloudformation-dr.yaml"

$WebsiteFiles = @(
    "index.html",
    "cart.html",
    "product.html",
    "styles.css",
    "app.js"
)

$MimeTypes = @{
    ".html" = "text/html"
    ".css"  = "text/css"
    ".js"   = "application/javascript"
    ".json" = "application/json"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
    ".txt"  = "text/plain"
}

function Write-Step { param([string]$Msg) Write-Host "`n==> $Msg" -ForegroundColor Cyan }
function Write-Ok   { param([string]$Msg) Write-Host "    [OK] $Msg" -ForegroundColor Green }
function Write-Fail { param([string]$Msg) Write-Host "    [FAIL] $Msg" -ForegroundColor Red; exit 1 }

# --- 1. Check AWS CLI ---
Write-Step "Checking AWS CLI..."
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    Write-Fail "AWS CLI not found. Install it from https://aws.amazon.com/cli/"
}
Write-Ok "AWS CLI found: $(aws --version 2>&1)"

# --- 2. Enforce us-east-1 (WAF Scope: CLOUDFRONT requirement) ---
Write-Step "Validating deployment region..."
if ($Region -ne "us-east-1") {
    Write-Fail ("Region '$Region' is not supported. The WAF Web ACL uses " +
                "Scope: CLOUDFRONT, which AWS only accepts in us-east-1. " +
                "Re-run without -Region or with -Region us-east-1.")
}
Write-Ok "Region: $Region (required for WAF Scope: CLOUDFRONT)"

# Cross-Region Replication needs two DISTINCT regions.
if ($SecondaryRegion -eq $Region) {
    Write-Fail ("SecondaryRegion '$SecondaryRegion' must differ from the primary " +
                "region '$Region'. Cross-Region Replication requires two regions.")
}
Write-Ok "Secondary (DR) region: $SecondaryRegion"

# --- 3. Deploy the DR (destination) stack FIRST in the secondary region ---
# The main stack's replication role references these destination buckets, so
# they must exist before the main stack is created.
Write-Step "Deploying DR stack '$DrStackName' in $SecondaryRegion..."
aws cloudformation deploy `
    --template-file $DrTemplateFile `
    --stack-name $DrStackName `
    --parameter-overrides DestinationBucketName=$DestinationBucketName DestinationImagesBucketName=$DestinationImagesBucketName `
    --region $SecondaryRegion `
    --no-fail-on-empty-changeset

if ($LASTEXITCODE -ne 0) { Write-Fail "DR stack deployment failed." }
Write-Ok "DR stack deployed successfully."

# --- 4. Deploy / update the main CloudFormation stack ---
# CAPABILITY_NAMED_IAM is required because the stack creates a named IAM role
# (the S3 replication role).
Write-Step "Deploying CloudFormation stack '$StackName'..."
aws cloudformation deploy `
    --template-file $TemplateFile `
    --stack-name $StackName `
    --parameter-overrides BucketName=$BucketName ImagesBucketName=$ImagesBucketName DestinationBucketName=$DestinationBucketName DestinationImagesBucketName=$DestinationImagesBucketName `
    --capabilities CAPABILITY_NAMED_IAM `
    --region $Region `
    --no-fail-on-empty-changeset

if ($LASTEXITCODE -ne 0) { Write-Fail "CloudFormation deployment failed." }
Write-Ok "Stack deployed successfully."

# --- 5. Upload website files ---
Write-Step "Uploading website files to s3://$BucketName ..."

foreach ($File in $WebsiteFiles) {
    $LocalPath = Join-Path $ScriptDir $File
    if (-not (Test-Path $LocalPath)) {
        Write-Host "    [SKIP] $File (not found)" -ForegroundColor Yellow
        continue
    }

    $Ext      = [System.IO.Path]::GetExtension($File).ToLower()
    $MimeType = if ($MimeTypes.ContainsKey($Ext)) { $MimeTypes[$Ext] } else { "application/octet-stream" }

    aws s3 cp $LocalPath "s3://$BucketName/$File" `
        --content-type $MimeType `
        --region $Region

    if ($LASTEXITCODE -eq 0) {
        Write-Ok "$File  ($MimeType)"
    } else {
        Write-Fail "Failed to upload $File"
    }
}

# --- 6. Invalidate CloudFront cache ---
Write-Step "Fetching CloudFront distribution ID from stack outputs..."
$DistributionId = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $Region `
    --query "Stacks[0].Outputs[?OutputKey=='CloudFrontDistributionId'].OutputValue" `
    --output text

if ($DistributionId -and $DistributionId -ne "None") {
    Write-Ok "Distribution ID: $DistributionId"
    Write-Step "Invalidating CloudFront cache (/*) ..."
    aws cloudfront create-invalidation `
        --distribution-id $DistributionId `
        --paths "/*"
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "Cache invalidation submitted. Changes will be live within ~60 seconds."
    } else {
        Write-Host "    [WARN] Cache invalidation failed. Run manually:" -ForegroundColor Yellow
        Write-Host "           aws cloudfront create-invalidation --distribution-id $DistributionId --paths '/*'" -ForegroundColor Yellow
    }
} else {
    Write-Host "    [SKIP] Distribution ID not found - skipping cache invalidation." -ForegroundColor Yellow
}

# --- 7. Print deployment summary ---
$CloudFrontURL = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $Region `
    --query "Stacks[0].Outputs[?OutputKey=='CloudFrontURL'].OutputValue" `
    --output text

$WebACLArn = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $Region `
    --query "Stacks[0].Outputs[?OutputKey=='WebACLArn'].OutputValue" `
    --output text

$DashboardURL = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $Region `
    --query "Stacks[0].Outputs[?OutputKey=='DashboardURL'].OutputValue" `
    --output text

Write-Host ""
Write-Host "Deployment complete!" -ForegroundColor Green
if ($CloudFrontURL -and $CloudFrontURL -ne "None") {
    Write-Host "   Website URL  : $CloudFrontURL" -ForegroundColor Yellow
} else {
    Write-Host "   Check the CloudFormation console for the CloudFrontURL output." -ForegroundColor Yellow
}
if ($WebACLArn -and $WebACLArn -ne "None") {
    Write-Host "   WAF Web ACL  : $WebACLArn" -ForegroundColor Yellow
} else {
    Write-Host "   WAF Web ACL  : Check the CloudFormation console for the WebACLArn output." -ForegroundColor Yellow
}
if ($DashboardURL -and $DashboardURL -ne "None") {
    Write-Host "   Dashboard    : $DashboardURL" -ForegroundColor Yellow
} else {
    Write-Host "   Dashboard    : Check the CloudFormation console for the DashboardURL output." -ForegroundColor Yellow
}
Write-Host "   Note: CloudFront distributions take 5-10 min to fully provision on first deploy." -ForegroundColor DarkGray
