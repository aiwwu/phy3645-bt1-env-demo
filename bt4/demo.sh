#!/usr/bin/env bash
set -euo pipefail
: "${BUCKET:?Set BUCKET}"
mountpoint -q local_folder
remote="s3://$BUCKET/aws_folder/abc.txt"
aws s3 ls "s3://$BUCKET/aws_folder/"
ls -la local_folder
if [[ -n $(ls -A local_folder) ]]; then
  printf 'Use an empty folder for the demo.\n' >&2
  exit 1
fi
cp abc.txt local_folder/abc.txt
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
for ((i=0;i<60;i++)); do
  if aws s3 cp "$remote" "$tmp" --only-show-errors 2>/dev/null && cmp -s abc.txt "$tmp"; then
    aws s3 ls "$remote"
    sha256sum abc.txt "$tmp"
    printf 'PASS: uploaded object matches local file\n'
    exit 0
  fi
  sleep 2
done
printf 'FAIL: upload not verified\n' >&2
exit 1
