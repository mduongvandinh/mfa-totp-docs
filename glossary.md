# Glossary - Thuật Ngữ

> Các thuật ngữ quan trọng trong MFA TOTP

---

## A

### Algorithm
Thuật toán được sử dụng để tạo TOTP. Mặc định là SHA1, có thể dùng SHA256 hoặc SHA512.

### AES-256-GCM
Advanced Encryption Standard với mode Galois/Counter Mode. Thuật toán mã hóa đối xứng được sử dụng để bảo vệ secret keys trong database.

### Authentication
Quá trình xác minh danh tính của người dùng.

---

## B

### Backup Codes
Mã dự phòng (thường 10 mã) được cung cấp khi setup TOTP. Dùng khi mất điện thoại.

### Base32
Phương pháp encoding sử dụng 32 ký tự (A-Z, 2-7). Secret keys TOTP thường được encode bằng Base32.

### Brute Force
Phương pháp tấn công bằng cách thử tất cả các khả năng. Với TOTP 6 chữ số = 1,000,000 khả năng.

---

## C

### CSPRNG
Cryptographically Secure Pseudo-Random Number Generator. Bộ sinh số ngẫu nhiên an toàn về mật mã.

### Counter
Số đếm trong HOTP/TOTP. Trong TOTP, counter = floor(current_time / period).

---

## D

### Dynamic Truncation
Kỹ thuật cắt 20-byte HMAC output thành số có 6/8 chữ số.

### Drift
Độ lệch thời gian giữa server và client. Thường cho phép ±1 time step (±30 giây).

---

## F

### FIDO2
Fast Identity Online 2. Chuẩn xác thực mới, phishing-resistant, sử dụng hardware keys.

---

## H

### HMAC
Hash-based Message Authentication Code. Thuật toán tạo MAC sử dụng hash function.

### HMAC-SHA1
HMAC sử dụng SHA1 làm hash function. Là thuật toán mặc định trong TOTP.

### HOTP
HMAC-based One-Time Password. Tiền thân của TOTP, sử dụng counter thay vì time.

### HSM
Hardware Security Module. Thiết bị phần cứng chuyên dụng để lưu trữ và quản lý keys.

---

## K

### KMS
Key Management Service. Dịch vụ quản lý encryption keys (AWS KMS, Google Cloud KMS, etc.)

---

## M

### MFA
Multi-Factor Authentication. Xác thực đa yếu tố, kết hợp 2+ trong 3 yếu tố: know/have/are.

---

## O

### OTP
One-Time Password. Mật khẩu dùng một lần.

### OTPAuth URI
URI format để chia sẻ TOTP config qua QR code:
```
otpauth://totp/{issuer}:{account}?secret={base32}&...
```

---

## P

### Period
Khoảng thời gian mỗi mã TOTP hợp lệ. Mặc định 30 giây.

### Phishing
Tấn công lừa đảo để đánh cắp credentials. TOTP có thể bị bypass bởi real-time phishing.

---

## R

### Rate Limiting
Giới hạn số lần thử xác thực trong một khoảng thời gian. Thường 5 attempts/5 minutes.

### Replay Attack
Tấn công bằng cách sử dụng lại token đã capture được.

### RFC 4226
Request for Comments định nghĩa HOTP (HMAC-based OTP).

### RFC 6238
Request for Comments định nghĩa TOTP (Time-based OTP).

---

## S

### Secret Key
Khóa bí mật được chia sẻ giữa server và authenticator app. Thường 160-bit (20 bytes).

### SHA1/SHA256/SHA512
Secure Hash Algorithm. Các hash function sử dụng trong HMAC.

---

## T

### Time Step
Khoảng thời gian (period) để tính counter. Mặc định 30 giây.

### Time Window
Số time steps cho phép tolerance (thường ±1, tức 90 giây total).

### Timing Attack
Tấn công dựa trên thời gian xử lý khác nhau. Cần dùng timing-safe comparison.

### TOTP
Time-based One-Time Password. Mật khẩu một lần dựa trên thời gian.

### 2FA
Two-Factor Authentication. Xác thực hai yếu tố, subset của MFA.

---

## U

### Unix Timestamp
Số giây từ 00:00:00 UTC ngày 1/1/1970 (Unix epoch).

---

## W

### WebAuthn
Web Authentication API. Chuẩn W3C cho passwordless authentication, một phần của FIDO2.

### Window
Số time steps cho phép drift. Window = 1 nghĩa là check current ± 1 step.

---

<div class="chapter-nav">
    <a href="#/checklist">← Checklist</a>
    <a href="#/">Trang chủ →</a>
</div>
