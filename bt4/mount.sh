#!/usr/bin/env bash
set -euo pipefail
: "${BUCKET:?Set BUCKET}"
export RCLONE_CONFIG_AWS_TYPE=s3 RCLONE_CONFIG_AWS_PROVIDER=AWS RCLONE_CONFIG_AWS_ENV_AUTH=true
export RCLONE_CONFIG_AWS_REGION="${AWS_REGION:-ap-southeast-1}"
mkdir -p local_folder
exec rclone mount "aws:$BUCKET/aws_folder" local_folder --vfs-cache-mode writes --vfs-write-back 1s --dir-cache-time 10s
