# empty-bucket.ps1
# Fully empties a versioned S3 bucket by deleting every object version and
# every delete marker individually. Uses direct --key/--version-id args, so
# there is no file encoding (BOM) issue with the AWS CLI.
#
# Usage:
#   .\empty-bucket.ps1 -BucketName my-bucket -Region us-east-1

param(
    [Parameter(Mandatory = $true)] [string]$BucketName,
    [Parameter(Mandatory = $true)] [string]$Region
)

$ErrorActionPreference = "Stop"

Write-Host "Emptying bucket: $BucketName ($Region)"

# --- Delete all object versions ---
$versions = aws s3api list-object-versions `
    --bucket $BucketName --region $Region `
    --query "Versions[].{Key:Key,VersionId:VersionId}" `
    --output json | ConvertFrom-Json

if ($versions) {
    foreach ($v in $versions) {
        aws s3api delete-object --bucket $BucketName --region $Region `
            --key $v.Key --version-id $v.VersionId | Out-Null
    }
    Write-Host "    Deleted $($versions.Count) object versions"
} else {
    Write-Host "    No object versions"
}

# --- Delete all delete markers ---
$markers = aws s3api list-object-versions `
    --bucket $BucketName --region $Region `
    --query "DeleteMarkers[].{Key:Key,VersionId:VersionId}" `
    --output json | ConvertFrom-Json

if ($markers) {
    foreach ($m in $markers) {
        aws s3api delete-object --bucket $BucketName --region $Region `
            --key $m.Key --version-id $m.VersionId | Out-Null
    }
    Write-Host "    Deleted $($markers.Count) delete markers"
} else {
    Write-Host "    No delete markers"
}

Write-Host "Done: $BucketName is empty."
