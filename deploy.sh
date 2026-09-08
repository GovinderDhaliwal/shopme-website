#!/usr/bin/env bash
# deploy.sh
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
#   chmod +x deploy.sh
#   ./deploy.sh -b my-shopme-website-2026
#   ./deploy.sh -b my-shopme-website-2026 -s shopme-website

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_FILE="$SCRIPT_DIR/cloudformation.yaml"

# Defaults
STACK_NAME="shopme-website"
REGION="us-east-1"
BUCKET_NAME=""

# Website files to upload
WEBSITE_FILES=(index.html cart.html product.html styles.css app.js)

# MIME types
declare -A MIME_TYPES=(
  [html]="text/html"
  [css]="text/css"
  [js]="application/javascript"
  [json]="application/json"
  [png]="image/png"
  [jpg]="image/jpeg"
  [svg]="image/svg+xml"
  [ico]="image/x-icon"
  [txt]="text/plain"
)

step() { echo -e "\n\033[36m==> $1\033[0m"; }
ok()   { echo -e "    \033[32m[OK]\033[0m $1"; }
fail() { echo -e "    \033[31m[FAIL]\033[0m $1"; exit 1; }

usage() {
  echo "Usage: $0 -b <bucket-name> [-s <stack-name>]"
  echo "  -b  S3 bucket name (required, must be globally unique)"
  echo "  -s  CloudFormation stack name (default: shopme-website)"
  echo ""
  echo "  Note: Region is fixed to us-east-1 (required for WAF Scope: CLOUDFRONT)."
  exit 1
}

# ── Parse arguments ───────────────────────────────────────────────────────────
while getopts ":b:s:h" opt; do
  case $opt in
    b) BUCKET_NAME="$OPTARG" ;;
    s) STACK_NAME="$OPTARG" ;;
    h) usage ;;
    *) usage ;;
  esac
done

[[ -z "$BUCKET_NAME" ]] && { echo "Error: -b <bucket-name> is required."; usage; }

# ── 1. Check AWS CLI ──────────────────────────────────────────────────────────
step "Checking AWS CLI..."
command -v aws &>/dev/null || fail "AWS CLI not found. Install from https://aws.amazon.com/cli/"
ok "AWS CLI found: $(aws --version 2>&1)"

# ── 2. Enforce us-east-1 (WAF Scope: CLOUDFRONT requirement) ─────────────────
step "Validating deployment region..."
if [[ "$REGION" != "us-east-1" ]]; then
  fail "Region '$REGION' is not supported. The WAF Web ACL uses Scope: CLOUDFRONT, which AWS only accepts in us-east-1."
fi
ok "Region: $REGION (required for WAF Scope: CLOUDFRONT)"

# ── 3. Deploy / update the CloudFormation stack ───────────────────────────────
step "Deploying CloudFormation stack '$STACK_NAME'..."
aws cloudformation deploy \
  --template-file "$TEMPLATE_FILE" \
  --stack-name "$STACK_NAME" \
  --parameter-overrides BucketName="$BUCKET_NAME" \
  --region "$REGION" \
  --no-fail-on-empty-changeset
ok "Stack deployed successfully."

# ── 4. Upload website files ───────────────────────────────────────────────────
step "Uploading website files to s3://$BUCKET_NAME ..."

for FILE in "${WEBSITE_FILES[@]}"; do
  LOCAL_PATH="$SCRIPT_DIR/$FILE"
  if [[ ! -f "$LOCAL_PATH" ]]; then
    echo "    [SKIP] $FILE (not found)"
    continue
  fi

  EXT="${FILE##*.}"
  MIME="${MIME_TYPES[$EXT]:-application/octet-stream}"

  aws s3 cp "$LOCAL_PATH" "s3://$BUCKET_NAME/$FILE" \
    --content-type "$MIME" \
    --region "$REGION"

  ok "$FILE  ($MIME)"
done

# ── 5. Invalidate CloudFront cache ────────────────────────────────────────────
step "Fetching CloudFront distribution ID from stack outputs..."
DISTRIBUTION_ID=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='CloudFrontDistributionId'].OutputValue" \
  --output text 2>/dev/null || true)

if [[ -n "$DISTRIBUTION_ID" && "$DISTRIBUTION_ID" != "None" ]]; then
  ok "Distribution ID: $DISTRIBUTION_ID"
  step "Invalidating CloudFront cache (/*) ..."
  if aws cloudfront create-invalidation \
      --distribution-id "$DISTRIBUTION_ID" \
      --paths "/*"; then
    ok "Cache invalidation submitted. Changes will be live within ~60 seconds."
  else
    echo -e "    \033[33m[WARN]\033[0m Cache invalidation failed. Run manually:"
    echo    "           aws cloudfront create-invalidation --distribution-id $DISTRIBUTION_ID --paths '/*'"
  fi
else
  echo "    [SKIP] Distribution ID not found — skipping cache invalidation."
fi

# ── 6. Print deployment summary ───────────────────────────────────────────────
CLOUDFRONT_URL=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='CloudFrontURL'].OutputValue" \
  --output text 2>/dev/null || true)

WEB_ACL_ARN=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='WebACLArn'].OutputValue" \
  --output text 2>/dev/null || true)

DASHBOARD_URL=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='DashboardURL'].OutputValue" \
  --output text 2>/dev/null || true)

echo ""
echo -e "\033[32mDeployment complete!\033[0m"

if [[ -n "$CLOUDFRONT_URL" && "$CLOUDFRONT_URL" != "None" ]]; then
  echo -e "   Website URL  : \033[33m$CLOUDFRONT_URL\033[0m"
else
  echo    "   Website URL  : Check the CloudFormation console for the CloudFrontURL output."
fi

if [[ -n "$WEB_ACL_ARN" && "$WEB_ACL_ARN" != "None" ]]; then
  echo -e "   WAF Web ACL  : \033[33m$WEB_ACL_ARN\033[0m"
else
  echo    "   WAF Web ACL  : Check the CloudFormation console for the WebACLArn output."
fi

if [[ -n "$DASHBOARD_URL" && "$DASHBOARD_URL" != "None" ]]; then
  echo -e "   Dashboard    : \033[33m$DASHBOARD_URL\033[0m"
else
  echo    "   Dashboard    : Check the CloudFormation console for the DashboardURL output."
fi

echo    "   Note: CloudFront distributions take 5-10 min to fully provision on first deploy."
