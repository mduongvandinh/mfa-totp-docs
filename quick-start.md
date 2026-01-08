# Bắt Đầu Nhanh

> 5 phút để hiểu TOTP cơ bản

---

## TOTP Trong 30 Giây

```
┌─────────────────────────────────────────────────────────────────┐
│                    TOTP = Secret + Time                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   Secret Key (chia sẻ giữa server & app)                       │
│        +                                                        │
│   Current Time (đồng bộ)                                        │
│        =                                                        │
│   6-digit Code (thay đổi mỗi 30 giây)                          │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Flow Cơ Bản

### 1. Setup (Một lần)

```
User                    Server                  Phone App
  │                        │                        │
  │  "Bật 2FA"            │                        │
  │───────────────────────>│                        │
  │                        │                        │
  │                        │ Generate Secret        │
  │                        │ (JBSWY3DPEHPK3PXP)    │
  │                        │                        │
  │  QR Code chứa Secret   │                        │
  │<───────────────────────│                        │
  │                        │                        │
  │  Scan QR               │                        │
  │────────────────────────────────────────────────>│
  │                        │                        │
  │                        │        Lưu Secret      │
```

### 2. Login (Mỗi lần)

```
User                    Server                  Phone App
  │                        │                        │
  │  Email + Password      │                        │
  │───────────────────────>│                        │
  │                        │                        │
  │  "Nhập mã 6 số"       │                        │
  │<───────────────────────│                        │
  │                        │                        │
  │  Xem mã               │                        │
  │────────────────────────────────────────────────>│
  │                        │                        │
  │  847291               │        Hiển thị:        │
  │<───────────────────────────────────────────────│ 847291 (25s)
  │                        │                        │
  │  Nhập: 847291          │                        │
  │───────────────────────>│                        │
  │                        │                        │
  │                        │ Tự tính: 847291 ✓     │
  │                        │                        │
  │  "Đăng nhập OK!"      │                        │
  │<───────────────────────│                        │
```

---

## Công Thức TOTP

```javascript
// Pseudocode
TOTP = HMAC-SHA1(SecretKey, floor(CurrentTime / 30)) % 1000000
```

**Ví dụ:**
- Secret: `JBSWY3DPEHPK3PXP`
- Time: `1704067200` (Unix timestamp)
- Counter: `1704067200 / 30 = 56802240`
- HMAC-SHA1 → Dynamic Truncation → `847291`

---

## 5 Điều Cần Nhớ

| # | Điều | Giải thích |
|---|------|------------|
| 1 | **Secret phải bí mật** | Ai có secret có thể tạo code |
| 2 | **Time phải đồng bộ** | Lệch time = code sai |
| 3 | **30 giây mỗi code** | Sau 30s, code mới |
| 4 | **6 chữ số** | 1 triệu khả năng |
| 5 | **Rate limit** | Chống brute-force |

---

## Quick Code Example

```javascript
const { authenticator } = require('otplib');

// Generate secret
const secret = authenticator.generateSecret();
console.log('Secret:', secret);

// Generate TOTP
const token = authenticator.generate(secret);
console.log('Token:', token);

// Verify TOTP
const isValid = authenticator.verify({ token, secret });
console.log('Valid:', isValid);
```

---

## Tiếp Theo

<div class="learning-paths">

<div class="path-card beginner">
    <a href="#/beginner-guide">
        <div class="path-icon">🌱</div>
        <div class="path-title">Beginner Guide</div>
        <div class="path-desc">Hướng dẫn cho người mới</div>
    </a>
</div>

<div class="path-card intermediate">
    <a href="#/expert-analysis">
        <div class="path-icon">📖</div>
        <div class="path-title">Expert Analysis</div>
        <div class="path-desc">Phân tích chuyên sâu</div>
    </a>
</div>

<div class="path-card advanced">
    <a href="#/quick-reference">
        <div class="path-icon">📋</div>
        <div class="path-title">Quick Reference</div>
        <div class="path-desc">Tham chiếu nhanh</div>
    </a>
</div>

</div>

---

<div class="chapter-nav">
    <a href="#/">← Trang chủ</a>
    <a href="#/beginner-guide">Beginner Guide →</a>
</div>
