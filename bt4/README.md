# Bài thực hành 4 — Mount AWS S3 bằng rclone

## Mục tiêu
Mount prefix `aws_folder/` trong S3 bucket vào `local_folder/` trên máy cá nhân. Khi copy `abc.txt` vào thư mục đã mount, rclone tự tải object lên S3. S3 là object storage, không phải filesystem POSIX; rclone cung cấp lớp filesystem qua FUSE và cache ghi.

## Thiết lập
1. Đăng ký tài khoản tại https://aws.amazon.com/free/; kiểm tra điều kiện free tier, bật MFA và cảnh báo chi phí. Không dùng access key của root.
2. Tạo S3 bucket riêng, tên duy nhất toàn cầu, tại `ap-southeast-1`, giữ Block Public Access bật. Dùng IAM identity được cấp quyền trên bucket: `s3:ListBucket`, `s3:GetBucketLocation` và trên object: `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject`, `s3:AbortMultipartUpload`. Không đưa credentials lên GitHub.
3. Trên CachyOS/Arch, cài công cụ: `sudo pacman -S --needed rclone fuse3 aws-cli-v2`. Nếu tên gói AWS CLI khác trên hệ thống, dùng hướng dẫn cài chính thức của AWS.
4. Cấu hình AWS CLI bằng `aws configure` với IAM credentials hoặc `aws configure sso` và đăng nhập SSO. Kiểm tra bằng `aws sts get-caller-identity`. Nếu dùng profile riêng, export `AWS_PROFILE` tương ứng.

## Chạy thử
Tại thư mục bt4, trong terminal thứ nhất:

```bash
export BUCKET=ten-bucket-cua-ban
export AWS_REGION=ap-southeast-1
bash mount.sh
```

Giữ terminal này mở. Tại terminal thứ hai, cùng thư mục:

```bash
export BUCKET=ten-bucket-cua-ban
export AWS_REGION=ap-southeast-1
bash demo.sh
```

Có thể mở `local_folder` bằng trình quản lý file và kéo thả file thay cho lệnh cp. Script demo cần prefix ban đầu rỗng, tự copy file rồi tải bản từ S3 về để so sánh byte và SHA-256.

## Kết quả mong đợi (chưa đo trên AWS thật)

| Trạng thái | AWS: aws_folder | Local: local_folder |
|---|---|---|
| Before | Rỗng | Rỗng |
| After | abc.txt | abc.txt |

Mở S3 Console, chọn bucket và prefix `aws_folder/` để kiểm tra object. Chụp ảnh trước/sau và lưu kết quả terminal làm minh chứng. Do cache ghi, upload có thể mất vài giây. Chỉ unmount sau khi upload được xác nhận.

## Dọn dẹp

```bash
fusermount3 -u local_folder
aws s3 rm "s3://$BUCKET/aws_folder/abc.txt"
```

Xóa bucket trong console nếu không còn sử dụng. Free tier không đảm bảo mọi thao tác miễn phí; kiểm tra Billing.

## Tham khảo
- https://rclone.org/s3/
- https://rclone.org/commands/rclone_mount/
- https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-configure.html
