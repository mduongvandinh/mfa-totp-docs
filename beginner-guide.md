# MFA TOTP: Hướng Dẫn Từ Zero Đến Hero

## Cuộc Thảo Luận Giữa 5 Chuyên Gia AI - Phần 2: Beginner Friendly

> **Mục tiêu:** Giúp người mới hiểu MFA TOTP một cách dễ dàng nhất, với các ví dụ thực tế và database design chi tiết.

---

## Giới Thiệu Panel Chuyên Gia

```
┌─────────────────────────────────────────────────────────────────────┐
│                        PANEL CHUYÊN GIA                             │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  👨‍🏫 Prof. David Kim        │  Educator - Giải thích đơn giản     │
│  👩‍💻 Sarah Chen             │  Full-stack Dev - Hands-on coding    │
│  🗄️ Michael Torres          │  DBA Expert - Database design        │
│  🔍 Dr. Emma Watson          │  QA Lead - Issues & Edge cases       │
│  🏢 James Park               │  Solution Architect - Use cases      │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

# PHẦN 1: HIỂU TOTP TỪ CON SỐ 0

## 1.1 Giải Thích Như Đang Nói Với Trẻ 5 Tuổi

**Prof. David Kim:** *Trước khi đi vào kỹ thuật, hãy để tôi giải thích TOTP bằng một câu chuyện đơn giản:*

```
╔══════════════════════════════════════════════════════════════════════╗
║                    CÂU CHUYỆN: "MẬT KHẨU BÍ MẬT"                     ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║  Tưởng tượng bạn và người bạn thân có một BÍ MẬT CHUNG:             ║
║                                                                      ║
║  "Con mèo nhà tôi tên là FLUFFY"                                    ║
║                                                                      ║
║  Mỗi khi gặp nhau, các bạn dùng bí mật này + THỜI GIAN HIỆN TẠI    ║
║  để tạo ra MẬT KHẨU MỚI:                                            ║
║                                                                      ║
║  ┌─────────────────────────────────────────────────────────────┐    ║
║  │                                                             │    ║
║  │   Bí mật: FLUFFY                                            │    ║
║  │        +                                                    │    ║
║  │   Thời gian: 10:30 sáng                                     │    ║
║  │        =                                                    │    ║
║  │   Mật khẩu: 847291                                          │    ║
║  │                                                             │    ║
║  │   30 giây sau (10:31), mật khẩu đổi thành: 156483          │    ║
║  │                                                             │    ║
║  └─────────────────────────────────────────────────────────────┘    ║
║                                                                      ║
║  Nếu ai đó KHÔNG BIẾT bí mật "FLUFFY", họ KHÔNG THỂ đoán được       ║
║  mật khẩu, dù có biết thời gian!                                    ║
║                                                                      ║
║  ĐÓ CHÍNH LÀ TOTP! 🎉                                               ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

**Sarah Chen:** *Wow, giờ tôi hiểu rồi! Vậy trong thực tế:*

```
┌─────────────────────────────────────────────────────────────────────┐
│                    TOTP TRONG THỰC TẾ                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│   "FLUFFY"           =    Secret Key (ví dụ: JBSWY3DPEHPK3PXP)     │
│   "Thời gian"        =    Unix Timestamp (số giây từ 1/1/1970)     │
│   "Mật khẩu"         =    6 chữ số (ví dụ: 847291)                 │
│   "Công thức tạo"    =    HMAC-SHA1 algorithm                      │
│   "Người bạn thân"   =    Server của ứng dụng                      │
│   "Bạn"              =    Google Authenticator / Authy trên điện thoại │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 1.2 Flow Hoạt Động - Từng Bước Một

**Prof. David Kim:** *Hãy xem TOTP hoạt động như thế nào trong thực tế:*

### Bước 1: Đăng ký TOTP (Chỉ làm 1 lần)

```
┌─────────────────────────────────────────────────────────────────────┐
│                 BƯỚC 1: THIẾT LẬP BAN ĐẦU                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│   NGƯỜI DÙNG                              SERVER                    │
│       │                                      │                      │
│       │  1. "Tôi muốn bật 2FA"              │                      │
│       │─────────────────────────────────────►│                      │
│       │                                      │                      │
│       │                          2. Server tạo Secret Key           │
│       │                             JBSWY3DPEHPK3PXP                │
│       │                                      │                      │
│       │  3. Gửi Secret qua QR Code          │                      │
│       │◄─────────────────────────────────────│                      │
│       │                                      │                      │
│       │    ┌──────────────┐                  │                      │
│       │    │ ▄▄▄▄▄ ▄▄▄▄▄ │  ← QR Code       │                      │
│       │    │ █ ▄▄▄ █▀█▀█ │    chứa Secret   │                      │
│       │    │ █ ███ █▄▄▄█ │                   │                      │
│       │    │ ▀▀▀▀▀ ▀▀▀▀▀ │                   │                      │
│       │    └──────────────┘                  │                      │
│       │                                      │                      │
│   4. Scan QR bằng                            │                      │
│      Google Authenticator                    │                      │
│       │                                      │                      │
│   5. App lưu Secret                   6. Server lưu Secret          │
│      vào điện thoại                      vào Database               │
│       │                                      │                      │
│       ▼                                      ▼                      │
│   ┌─────────┐                         ┌─────────┐                   │
│   │ 📱 App  │                         │ 🗄️ DB   │                   │
│   │ Secret: │                         │ Secret: │                   │
│   │ JBSWY.. │                         │ JBSWY.. │                   │
│   └─────────┘                         └─────────┘                   │
│                                                                     │
│   BÂY GIỜ CẢ HAI BÊN CÓ CHUNG MỘT SECRET! ✅                       │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Bước 2: Đăng nhập với TOTP (Mỗi lần login)

```
┌─────────────────────────────────────────────────────────────────────┐
│                 BƯỚC 2: XÁC THỰC KHI ĐĂNG NHẬP                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│   ĐIỆN THOẠI                USER                SERVER              │
│       │                       │                    │                │
│       │                       │  1. Nhập email     │                │
│       │                       │     + password     │                │
│       │                       │───────────────────►│                │
│       │                       │                    │                │
│       │                       │  2. "Nhập mã TOTP" │                │
│       │                       │◄───────────────────│                │
│       │                       │                    │                │
│       │   3. Mở app,          │                    │                │
│       │      xem mã           │                    │                │
│       │◄──────────────────────│                    │                │
│       │                       │                    │                │
│   ┌───┴───┐                   │                    │                │
│   │ 📱    │                   │                    │                │
│   │847291 │ ← Mã hiện tại     │                    │                │
│   │ 25s ⏱ │   còn 25 giây     │                    │                │
│   └───┬───┘                   │                    │                │
│       │                       │                    │                │
│       │   4. Nhập "847291"    │                    │                │
│       │──────────────────────►│                    │                │
│       │                       │  5. Gửi mã         │                │
│       │                       │───────────────────►│                │
│       │                       │                    │                │
│       │                       │         6. Server tự tính mã        │
│       │                       │            từ Secret + Time         │
│       │                       │            = 847291 ✓               │
│       │                       │                    │                │
│       │                       │  7. "Đăng nhập     │                │
│       │                       │      thành công!"  │                │
│       │                       │◄───────────────────│                │
│       │                       │                    │                │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 1.3 Tại Sao Cần TOTP? - Giải Thích Bằng Ví Dụ

**Prof. David Kim:** *Hãy xem tại sao password đơn thuần không đủ:*

```
╔══════════════════════════════════════════════════════════════════════╗
║                 KỊCH BẢN: HACKER ĐÁNH CẮP PASSWORD                   ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║  KHÔNG CÓ TOTP:                                                     ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │                                                                │ ║
║  │  Hacker có password của bạn (từ data breach)                   │ ║
║  │       │                                                        │ ║
║  │       ▼                                                        │ ║
║  │  Hacker đăng nhập tài khoản của bạn                           │ ║
║  │       │                                                        │ ║
║  │       ▼                                                        │ ║
║  │  💀 TÀI KHOẢN BỊ CHIẾM ĐOẠT!                                  │ ║
║  │                                                                │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  CÓ TOTP:                                                           ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │                                                                │ ║
║  │  Hacker có password của bạn                                    │ ║
║  │       │                                                        │ ║
║  │       ▼                                                        │ ║
║  │  Hacker thử đăng nhập                                          │ ║
║  │       │                                                        │ ║
║  │       ▼                                                        │ ║
║  │  Server: "Nhập mã 6 số từ app"                                │ ║
║  │       │                                                        │ ║
║  │       ▼                                                        │ ║
║  │  Hacker: "Tôi không có điện thoại của nạn nhân!" 😭           │ ║
║  │       │                                                        │ ║
║  │       ▼                                                        │ ║
║  │  🛡️ TÀI KHOẢN AN TOÀN!                                        │ ║
║  │                                                                │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

# PHẦN 2: THIẾT KẾ DATABASE CHI TIẾT

## 2.1 Database Schema Discussion

**Michael Torres (DBA Expert):** *Giờ hãy nói về database design. Tôi sẽ giải thích từng table và tại sao cần chúng.*

### Schema Overview

```
╔══════════════════════════════════════════════════════════════════════╗
║                    DATABASE SCHEMA OVERVIEW                          ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║                         ┌─────────────┐                              ║
║                         │   users     │                              ║
║                         │─────────────│                              ║
║                         │ id (PK)     │                              ║
║                         │ email       │                              ║
║                         │ password    │                              ║
║                         │ totp_enabled│                              ║
║                         └──────┬──────┘                              ║
║                                │                                     ║
║           ┌────────────────────┼────────────────────┐                ║
║           │                    │                    │                ║
║           ▼                    ▼                    ▼                ║
║   ┌───────────────┐   ┌───────────────┐   ┌───────────────┐          ║
║   │ totp_secrets  │   │ backup_codes  │   │ totp_attempts │          ║
║   │───────────────│   │───────────────│   │───────────────│          ║
║   │ user_id (FK)  │   │ user_id (FK)  │   │ user_id (FK)  │          ║
║   │ secret_enc    │   │ code_hash     │   │ attempt_time  │          ║
║   │ algorithm     │   │ used          │   │ success       │          ║
║   │ digits        │   │ used_at       │   │ ip_address    │          ║
║   └───────────────┘   └───────────────┘   └───────────────┘          ║
║                                                                      ║
║                                │                                     ║
║                                ▼                                     ║
║                       ┌───────────────┐                              ║
║                       │ used_tokens   │                              ║
║                       │───────────────│                              ║
║                       │ user_id (FK)  │                              ║
║                       │ token_hash    │                              ║
║                       │ used_at       │                              ║
║                       └───────────────┘                              ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

### 2.2 Chi Tiết Từng Table

**Michael Torres:** *Hãy đi vào chi tiết từng table:*

#### Table 1: users (Bảng chính)

```sql
-- ═══════════════════════════════════════════════════════════════════
-- TABLE: users
-- Mục đích: Lưu thông tin cơ bản của user và trạng thái TOTP
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE users (
    -- Primary Key
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Basic Info
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    full_name       VARCHAR(100),

    -- TOTP Status
    totp_enabled    BOOLEAN DEFAULT FALSE,      -- Đã bật TOTP chưa?
    totp_verified   BOOLEAN DEFAULT FALSE,      -- Đã verify lần đầu chưa?
    totp_enabled_at TIMESTAMP,                  -- Bật TOTP lúc nào?

    -- Timestamps
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Indexes
    INDEX idx_users_email (email),
    INDEX idx_users_totp (totp_enabled)
);

-- ┌─────────────────────────────────────────────────────────────────┐
-- │  GIẢI THÍCH:                                                    │
-- │                                                                 │
-- │  • totp_enabled: TRUE khi user đã setup và verify TOTP         │
-- │  • totp_verified: Phân biệt "đang setup" vs "đã hoàn tất"      │
-- │  • totp_enabled_at: Để audit và support                        │
-- └─────────────────────────────────────────────────────────────────┘
```

#### Table 2: totp_secrets (Bảng bí mật)

```sql
-- ═══════════════════════════════════════════════════════════════════
-- TABLE: totp_secrets
-- Mục đích: Lưu Secret Key đã mã hóa
-- ĐÂY LÀ TABLE QUAN TRỌNG NHẤT - CẦN BẢO MẬT CAO!
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE totp_secrets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Encrypted Secret Data (NEVER store plain text!)
    secret_encrypted    TEXT NOT NULL,          -- Secret đã mã hóa AES-256
    encryption_iv       VARCHAR(32) NOT NULL,   -- Initialization Vector
    encryption_tag      VARCHAR(32) NOT NULL,   -- Auth tag for AES-GCM

    -- TOTP Configuration
    algorithm       VARCHAR(10) DEFAULT 'SHA1', -- SHA1, SHA256, SHA512
    digits          INTEGER DEFAULT 6,          -- Số chữ số (6 hoặc 8)
    period          INTEGER DEFAULT 30,         -- Thời gian mỗi mã (giây)

    -- Status
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    UNIQUE(user_id),  -- Mỗi user chỉ có 1 secret active
    INDEX idx_totp_user (user_id)
);

-- ┌─────────────────────────────────────────────────────────────────┐
-- │  TẠI SAO CẦN MÃ HÓA SECRET?                                    │
-- │                                                                 │
-- │  Nếu hacker truy cập database và lấy được secret:              │
-- │                                                                 │
-- │  ❌ Plain text: Hacker có thể generate TOTP codes!             │
-- │  ✅ Encrypted: Hacker chỉ thấy gibberish, vô dụng!             │
-- │                                                                 │
-- │  Ví dụ:                                                        │
-- │  • Plain: JBSWY3DPEHPK3PXP                                     │
-- │  • Encrypted: a7f3b2c1d4e5f6... (không thể đọc)               │
-- └─────────────────────────────────────────────────────────────────┘
```

**Sarah Chen:** *Tôi muốn hỏi - tại sao lưu algorithm, digits, period riêng?*

**Michael Torres:** *Câu hỏi hay! Vì không phải app nào cũng dùng cùng config:*

```
┌─────────────────────────────────────────────────────────────────────┐
│                    TOTP CONFIGURATIONS                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  App               Algorithm    Digits    Period                    │
│  ────────────────────────────────────────────────                   │
│  Google Auth       SHA1         6         30s       ← Phổ biến nhất │
│  Microsoft Auth    SHA1         6         30s                       │
│  Authy             SHA1         6/7       30s                       │
│  GitHub            SHA1         6         30s                       │
│  AWS               SHA1         6         30s                       │
│  Steam Guard       SHA1         5         30s       ← Khác biệt!    │
│  Some Banks        SHA256       8         60s       ← High security │
│                                                                     │
│  → Lưu config để hỗ trợ nhiều use cases khác nhau!                 │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

#### Table 3: backup_codes (Mã dự phòng)

```sql
-- ═══════════════════════════════════════════════════════════════════
-- TABLE: backup_codes
-- Mục đích: Mã dự phòng khi mất điện thoại
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE backup_codes (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Code Storage (HASHED, not encrypted!)
    code_hash       VARCHAR(64) NOT NULL,       -- SHA256 hash of code

    -- Usage Tracking
    is_used         BOOLEAN DEFAULT FALSE,
    used_at         TIMESTAMP,
    used_ip         INET,

    -- Metadata
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    batch_id        UUID,                       -- Group codes by generation batch

    -- Indexes
    INDEX idx_backup_user (user_id),
    INDEX idx_backup_unused (user_id, is_used) WHERE is_used = FALSE
);

-- ┌─────────────────────────────────────────────────────────────────┐
-- │  TẠI SAO HASH THAY VÌ ENCRYPT?                                 │
-- │                                                                 │
-- │  • Backup codes là ONE-TIME USE                                 │
-- │  • Không cần decrypt để so sánh                                 │
-- │  • Hash nhanh hơn và đủ an toàn                                 │
-- │                                                                 │
-- │  Flow:                                                          │
-- │  1. User nhập code: "ABC123XYZ"                                │
-- │  2. Server hash: SHA256("ABC123XYZ") = "a1b2c3..."            │
-- │  3. So sánh hash với database                                  │
-- │  4. Nếu match → Mark as used                                   │
-- └─────────────────────────────────────────────────────────────────┘

-- Ví dụ data:
-- ┌──────────┬────────────────────┬─────────┬─────────────────────┐
-- │ user_id  │ code_hash          │ is_used │ used_at             │
-- ├──────────┼────────────────────┼─────────┼─────────────────────┤
-- │ user-123 │ a1b2c3d4e5f6...   │ FALSE   │ NULL                │
-- │ user-123 │ f6e5d4c3b2a1...   │ TRUE    │ 2024-01-15 10:30:00 │
-- │ user-123 │ 1a2b3c4d5e6f...   │ FALSE   │ NULL                │
-- └──────────┴────────────────────┴─────────┴─────────────────────┘
```

#### Table 4: totp_attempts (Log đăng nhập)

```sql
-- ═══════════════════════════════════════════════════════════════════
-- TABLE: totp_attempts
-- Mục đích: Ghi log mọi lần verify TOTP (security audit + rate limit)
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE totp_attempts (
    id              BIGSERIAL PRIMARY KEY,
    user_id         UUID NOT NULL REFERENCES users(id),

    -- Attempt Details
    attempt_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    success         BOOLEAN NOT NULL,
    failure_reason  VARCHAR(50),                -- 'invalid_code', 'expired', 'replay'

    -- Client Info (cho security analysis)
    ip_address      INET,
    user_agent      TEXT,
    device_fingerprint VARCHAR(64),

    -- TOTP Specific
    time_drift      INTEGER,                    -- Độ lệch time step (-1, 0, +1)
    code_type       VARCHAR(20) DEFAULT 'totp', -- 'totp' hoặc 'backup'

    -- Indexes for queries
    INDEX idx_attempts_user_time (user_id, attempt_time DESC),
    INDEX idx_attempts_ip (ip_address, attempt_time DESC),
    INDEX idx_attempts_failed (user_id, success) WHERE success = FALSE
);

-- ┌─────────────────────────────────────────────────────────────────┐
-- │  TẠI SAO CẦN LOG NÀY?                                          │
-- │                                                                 │
-- │  1. RATE LIMITING:                                              │
-- │     SELECT COUNT(*) FROM totp_attempts                         │
-- │     WHERE user_id = ? AND attempt_time > NOW() - INTERVAL '5m' │
-- │     → Nếu > 5 → Block!                                         │
-- │                                                                 │
-- │  2. SECURITY ALERTS:                                           │
-- │     • Nhiều failed attempts → Có thể đang bị tấn công         │
-- │     • Login từ IP lạ → Cảnh báo user                          │
-- │     • Login từ nhiều locations cùng lúc → Impossible travel   │
-- │                                                                 │
-- │  3. DEBUGGING:                                                  │
-- │     • User report "mã không hoạt động"                        │
-- │     • Xem log → time_drift = -2 → Đồng hồ điện thoại sai!     │
-- └─────────────────────────────────────────────────────────────────┘
```

#### Table 5: used_tokens (Chống replay attack)

```sql
-- ═══════════════════════════════════════════════════════════════════
-- TABLE: used_tokens
-- Mục đích: Ngăn chặn việc dùng lại cùng một mã TOTP
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE used_tokens (
    user_id         UUID NOT NULL REFERENCES users(id),
    token_hash      VARCHAR(64) NOT NULL,       -- SHA256(user_id + token)
    used_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at      TIMESTAMP NOT NULL,         -- Auto cleanup sau thời gian này

    PRIMARY KEY (user_id, token_hash),
    INDEX idx_used_expires (expires_at)
);

-- ┌─────────────────────────────────────────────────────────────────┐
-- │  REPLAY ATTACK LÀ GÌ?                                          │
-- │                                                                 │
-- │  Kịch bản:                                                      │
-- │  1. User nhập TOTP: 847291                                     │
-- │  2. Hacker intercept (bắt được) mã này                         │
-- │  3. Hacker thử dùng lại mã 847291 (vẫn còn trong 30s window)   │
-- │                                                                 │
-- │  KHÔNG CÓ used_tokens:                                          │
-- │  → Hacker đăng nhập thành công! 😱                             │
-- │                                                                 │
-- │  CÓ used_tokens:                                                │
-- │  → Server check: "Mã này đã dùng rồi!" → REJECT! 🛡️           │
-- └─────────────────────────────────────────────────────────────────┘

-- Auto cleanup expired tokens (chạy mỗi 5 phút)
CREATE OR REPLACE FUNCTION cleanup_used_tokens()
RETURNS void AS $$
BEGIN
    DELETE FROM used_tokens WHERE expires_at < CURRENT_TIMESTAMP;
END;
$$ LANGUAGE plpgsql;
```

---

### 2.3 Database Schema - Pending Setup

**Michael Torres:** *Còn một table quan trọng cho quá trình setup:*

```sql
-- ═══════════════════════════════════════════════════════════════════
-- TABLE: totp_pending_setup
-- Mục đích: Lưu tạm secret trong quá trình setup (chưa verify)
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE totp_pending_setup (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Temporary Secret (encrypted)
    secret_encrypted    TEXT NOT NULL,
    encryption_iv       VARCHAR(32) NOT NULL,
    encryption_tag      VARCHAR(32) NOT NULL,

    -- Expiration
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at      TIMESTAMP NOT NULL,         -- Thường 10-15 phút

    -- Constraints
    UNIQUE(user_id),
    INDEX idx_pending_expires (expires_at)
);

-- ┌─────────────────────────────────────────────────────────────────┐
-- │  TẠI SAO CẦN TABLE RIÊNG CHO PENDING SETUP?                    │
-- │                                                                 │
-- │  Flow Setup:                                                    │
-- │  1. User click "Enable 2FA"                                    │
-- │  2. Server generate secret → Lưu vào pending_setup             │
-- │  3. User scan QR, nhập mã verify                               │
-- │     ├─ SUCCESS: Move secret từ pending → totp_secrets          │
-- │     └─ FAIL/TIMEOUT: Xóa pending, user phải scan QR mới        │
-- │                                                                 │
-- │  Lý do tách riêng:                                              │
-- │  • Không làm "bẩn" totp_secrets với data chưa verify           │
-- │  • Dễ dàng cleanup pending setup đã hết hạn                    │
-- │  • User có thể cancel setup mà không ảnh hưởng gì              │
-- └─────────────────────────────────────────────────────────────────┘
```

---

### 2.4 Complete SQL Schema

**Michael Torres:** *Đây là complete schema có thể copy-paste:*

```sql
-- ═══════════════════════════════════════════════════════════════════
--                    COMPLETE TOTP DATABASE SCHEMA
--                         PostgreSQL Version
-- ═══════════════════════════════════════════════════════════════════

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ───────────────────────────────────────────────────────────────────
-- TABLE 1: users
-- ───────────────────────────────────────────────────────────────────
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    full_name       VARCHAR(100),

    -- TOTP Status
    totp_enabled    BOOLEAN DEFAULT FALSE,
    totp_verified   BOOLEAN DEFAULT FALSE,
    totp_enabled_at TIMESTAMP,

    -- Timestamps
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);

-- ───────────────────────────────────────────────────────────────────
-- TABLE 2: totp_secrets
-- ───────────────────────────────────────────────────────────────────
CREATE TABLE totp_secrets (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    secret_encrypted    TEXT NOT NULL,
    encryption_iv       VARCHAR(32) NOT NULL,
    encryption_tag      VARCHAR(32) NOT NULL,

    algorithm           VARCHAR(10) DEFAULT 'SHA1',
    digits              INTEGER DEFAULT 6 CHECK (digits IN (6, 8)),
    period              INTEGER DEFAULT 30 CHECK (period IN (30, 60)),

    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT unique_user_secret UNIQUE(user_id)
);

CREATE INDEX idx_totp_secrets_user ON totp_secrets(user_id);

-- ───────────────────────────────────────────────────────────────────
-- TABLE 3: totp_pending_setup
-- ───────────────────────────────────────────────────────────────────
CREATE TABLE totp_pending_setup (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    secret_encrypted    TEXT NOT NULL,
    encryption_iv       VARCHAR(32) NOT NULL,
    encryption_tag      VARCHAR(32) NOT NULL,

    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at          TIMESTAMP NOT NULL DEFAULT (CURRENT_TIMESTAMP + INTERVAL '15 minutes'),

    CONSTRAINT unique_user_pending UNIQUE(user_id)
);

CREATE INDEX idx_pending_expires ON totp_pending_setup(expires_at);

-- ───────────────────────────────────────────────────────────────────
-- TABLE 4: backup_codes
-- ───────────────────────────────────────────────────────────────────
CREATE TABLE backup_codes (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    code_hash       VARCHAR(64) NOT NULL,
    is_used         BOOLEAN DEFAULT FALSE,
    used_at         TIMESTAMP,
    used_ip         INET,

    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    batch_id        UUID NOT NULL
);

CREATE INDEX idx_backup_user ON backup_codes(user_id);
CREATE INDEX idx_backup_unused ON backup_codes(user_id) WHERE is_used = FALSE;

-- ───────────────────────────────────────────────────────────────────
-- TABLE 5: totp_attempts
-- ───────────────────────────────────────────────────────────────────
CREATE TABLE totp_attempts (
    id              BIGSERIAL PRIMARY KEY,
    user_id         UUID NOT NULL REFERENCES users(id),

    attempt_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    success         BOOLEAN NOT NULL,
    failure_reason  VARCHAR(50),

    ip_address      INET,
    user_agent      TEXT,

    time_drift      INTEGER,
    code_type       VARCHAR(20) DEFAULT 'totp'
);

CREATE INDEX idx_attempts_user_time ON totp_attempts(user_id, attempt_time DESC);
CREATE INDEX idx_attempts_failed ON totp_attempts(user_id) WHERE success = FALSE;

-- ───────────────────────────────────────────────────────────────────
-- TABLE 6: used_tokens (Replay Prevention)
-- ───────────────────────────────────────────────────────────────────
CREATE TABLE used_tokens (
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash      VARCHAR(64) NOT NULL,
    used_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at      TIMESTAMP NOT NULL DEFAULT (CURRENT_TIMESTAMP + INTERVAL '2 minutes'),

    PRIMARY KEY (user_id, token_hash)
);

CREATE INDEX idx_used_tokens_expires ON used_tokens(expires_at);

-- ───────────────────────────────────────────────────────────────────
-- CLEANUP FUNCTIONS
-- ───────────────────────────────────────────────────────────────────

-- Cleanup expired pending setups
CREATE OR REPLACE FUNCTION cleanup_expired_pending()
RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM totp_pending_setup WHERE expires_at < CURRENT_TIMESTAMP;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;

-- Cleanup used tokens
CREATE OR REPLACE FUNCTION cleanup_used_tokens()
RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM used_tokens WHERE expires_at < CURRENT_TIMESTAMP;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;

-- ───────────────────────────────────────────────────────────────────
-- TRIGGER: Auto-update updated_at
-- ───────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();
```

---

# PHẦN 3: CÁC VẤN ĐỀ THƯỜNG GẶP (ISSUES)

## 3.1 Issues Discussion

**Dr. Emma Watson (QA Lead):** *Từ kinh nghiệm testing, đây là những issues phổ biến nhất:*

```
╔══════════════════════════════════════════════════════════════════════╗
║                    TOP 10 ISSUES THƯỜNG GẶP                          ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║   #  │ Issue                    │ Severity │ Frequency              ║
║  ────┼──────────────────────────┼──────────┼─────────────────────── ║
║   1  │ Time Sync Problem        │ HIGH     │ ████████░░ 80%         ║
║   2  │ Lost Phone Recovery      │ HIGH     │ ███████░░░ 70%         ║
║   3  │ QR Code Scan Fails       │ MEDIUM   │ ██████░░░░ 60%         ║
║   4  │ Code "Always Invalid"    │ HIGH     │ █████░░░░░ 50%         ║
║   5  │ Rate Limit Lockout       │ MEDIUM   │ ████░░░░░░ 40%         ║
║   6  │ Multiple Device Sync     │ MEDIUM   │ ████░░░░░░ 40%         ║
║   7  │ Backup Codes Exhausted   │ HIGH     │ ███░░░░░░░ 30%         ║
║   8  │ App Migration Issues     │ MEDIUM   │ ███░░░░░░░ 30%         ║
║   9  │ Server Time Drift        │ HIGH     │ ██░░░░░░░░ 20%         ║
║  10  │ Secret Key Exposure      │ CRITICAL │ █░░░░░░░░░ 10%         ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

### Issue #1: Time Synchronization Problem

**Dr. Emma Watson:** *Đây là issue phổ biến nhất!*

```
┌─────────────────────────────────────────────────────────────────────┐
│              ISSUE #1: TIME SYNC PROBLEM                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  TRIỆU CHỨNG:                                                       │
│  └─ User: "Mã tôi nhập đúng mà sao báo sai hoài!"                  │
│                                                                     │
│  NGUYÊN NHÂN:                                                       │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │   Server Time: 10:30:00      Phone Time: 10:32:15          │   │
│  │        │                           │                        │   │
│  │        ▼                           ▼                        │   │
│  │   TOTP = 847291              TOTP = 156483                 │   │
│  │                                                             │   │
│  │   Chênh lệch 2 phút = 4 time steps = MÃ HOÀN TOÀN KHÁC!   │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  GIẢI PHÁP:                                                         │
│                                                                     │
│  1. CLIENT-SIDE (Hướng dẫn user):                                  │
│     ├─ Bật "Automatic date & time" trên điện thoại                 │
│     ├─ Sync time với network: Settings > Date & Time > Auto       │
│     └─ Google Auth: Settings > Time correction for codes > Sync   │
│                                                                     │
│  2. SERVER-SIDE (Code):                                            │
│     ├─ Cho phép window = 1 (±30 giây)                             │
│     ├─ Log time_drift để debug                                     │
│     └─ Alert nếu nhiều user cùng báo lỗi (có thể server sai)      │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

```javascript
// CODE: Handle time sync với window tolerance

function verifyTOTPWithDrift(token, secret) {
    const now = Math.floor(Date.now() / 1000);

    // Check 3 windows: -1, 0, +1 (tổng 90 giây tolerance)
    for (let drift = -1; drift <= 1; drift++) {
        const checkTime = now + (drift * 30);
        const expectedToken = generateTOTP(secret, checkTime);

        if (timingSafeEqual(token, expectedToken)) {
            return {
                valid: true,
                drift: drift,  // Log này để debug!
                message: drift !== 0
                    ? `Valid but time drift detected: ${drift * 30}s`
                    : 'Valid'
            };
        }
    }

    return { valid: false, drift: null };
}
```

---

### Issue #2: Lost Phone Recovery

**Dr. Emma Watson:** *Issue này gây frustration lớn nhất cho users:*

```
┌─────────────────────────────────────────────────────────────────────┐
│              ISSUE #2: MẤT ĐIỆN THOẠI                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  KỊCH BẢN:                                                          │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  User: "Điện thoại tôi bị mất/hỏng, giờ không đăng nhập    │   │
│  │         được vì không có mã TOTP!"                          │   │
│  │                                                             │   │
│  │  😱 User bị khóa khỏi chính tài khoản của mình!            │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  GIẢI PHÁP - MULTIPLE RECOVERY OPTIONS:                            │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Option 1: BACKUP CODES (Recommended)                       │   │
│  │  ├─ Cung cấp 10 mã 8-ký tự khi setup                       │   │
│  │  ├─ User lưu ở nơi an toàn (print ra giấy, password manager)│   │
│  │  └─ Mỗi mã chỉ dùng được 1 lần                             │   │
│  │                                                             │   │
│  │  Option 2: RECOVERY EMAIL/PHONE                             │   │
│  │  ├─ Gửi link reset qua email backup                        │   │
│  │  ├─ Yêu cầu verify identity (security questions)           │   │
│  │  └─ Cooldown period (24h) để phòng social engineering      │   │
│  │                                                             │   │
│  │  Option 3: SUPPORT INTERVENTION                             │   │
│  │  ├─ User liên hệ support                                   │   │
│  │  ├─ Verify identity qua ID/documents                       │   │
│  │  └─ Manual disable TOTP                                    │   │
│  │                                                             │   │
│  │  Option 4: TRUSTED DEVICE                                   │   │
│  │  ├─ Nếu user còn session active trên device khác           │   │
│  │  ├─ Cho phép disable TOTP từ trusted session               │   │
│  │  └─ Require re-auth với password                           │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

```javascript
// CODE: Backup codes implementation

class BackupCodeService {
    // Generate 10 backup codes khi setup TOTP
    async generateBackupCodes(userId) {
        const codes = [];
        const hashedCodes = [];
        const batchId = uuidv4();

        for (let i = 0; i < 10; i++) {
            // Generate 8-character alphanumeric code
            const code = crypto.randomBytes(4).toString('hex').toUpperCase();
            // Format: XXXX-XXXX for readability
            const formattedCode = `${code.slice(0, 4)}-${code.slice(4)}`;

            codes.push(formattedCode);
            hashedCodes.push({
                user_id: userId,
                code_hash: crypto.createHash('sha256')
                    .update(formattedCode.replace('-', ''))
                    .digest('hex'),
                batch_id: batchId
            });
        }

        // Delete old codes, insert new
        await db.transaction(async (trx) => {
            await trx('backup_codes').where({ user_id: userId }).del();
            await trx('backup_codes').insert(hashedCodes);
        });

        // Return plain codes (CHỈ SHOW 1 LẦN DUY NHẤT!)
        return {
            codes: codes,
            warning: 'Save these codes securely. They will NOT be shown again!'
        };
    }

    // Verify backup code
    async verifyBackupCode(userId, inputCode) {
        const normalizedCode = inputCode.replace('-', '').toUpperCase();
        const codeHash = crypto.createHash('sha256')
            .update(normalizedCode)
            .digest('hex');

        const result = await db('backup_codes')
            .where({
                user_id: userId,
                code_hash: codeHash,
                is_used: false
            })
            .first();

        if (!result) {
            return { valid: false };
        }

        // Mark as used
        await db('backup_codes')
            .where({ id: result.id })
            .update({
                is_used: true,
                used_at: new Date(),
                used_ip: this.clientIp
            });

        // Check remaining codes
        const remainingCount = await db('backup_codes')
            .where({ user_id: userId, is_used: false })
            .count('id as count')
            .first();

        return {
            valid: true,
            remainingCodes: remainingCount.count,
            warning: remainingCount.count <= 2
                ? 'You have few backup codes left. Consider generating new ones.'
                : null
        };
    }
}
```

---

### Issue #3-5: Common Issues Quick Reference

**Dr. Emma Watson:** *Các issues phổ biến khác:*

```
╔══════════════════════════════════════════════════════════════════════╗
║                    ISSUES #3-5: QUICK REFERENCE                      ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ ISSUE #3: QR CODE SCAN FAILS                                   │ ║
║  ├────────────────────────────────────────────────────────────────┤ ║
║  │ Symptoms:                                                      │ ║
║  │ • Camera không focus được                                      │ ║
║  │ • App báo "Invalid QR code"                                   │ ║
║  │ • QR code quá nhỏ/bị vỡ                                       │ ║
║  │                                                                │ ║
║  │ Solutions:                                                     │ ║
║  │ • Cung cấp option "Enter key manually"                        │ ║
║  │ • Tăng kích thước QR code (min 200x200px)                     │ ║
║  │ • Thêm error correction level cao (QR Level H)                │ ║
║  │ • Cho phép download QR code dưới dạng image                   │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ ISSUE #4: CODE "ALWAYS INVALID"                                │ ║
║  ├────────────────────────────────────────────────────────────────┤ ║
║  │ Symptoms:                                                      │ ║
║  │ • Mọi mã đều báo sai                                          │ ║
║  │ • Kể cả refresh mã mới vẫn sai                                │ ║
║  │                                                                │ ║
║  │ Root Causes:                                                   │ ║
║  │ • Secret bị corrupt trong database                            │ ║
║  │ • User scan QR của app khác                                   │ ║
║  │ • Encryption key bị thay đổi (không decrypt được secret)      │ ║
║  │ • Algorithm mismatch (server SHA256, app default SHA1)        │ ║
║  │                                                                │ ║
║  │ Solutions:                                                     │ ║
║  │ • Verify secret integrity với checksum                        │ ║
║  │ • Hiển thị issuer name rõ ràng trong QR                       │ ║
║  │ • Log algorithm + digits trong attempts table                 │ ║
║  │ • Cung cấp "Reset TOTP" option với identity verification     │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ ISSUE #5: RATE LIMIT LOCKOUT                                   │ ║
║  ├────────────────────────────────────────────────────────────────┤ ║
║  │ Symptoms:                                                      │ ║
║  │ • "Too many attempts, try again later"                        │ ║
║  │ • User bực bội vì đang gấp                                    │ ║
║  │                                                                │ ║
║  │ Balance Security vs UX:                                        │ ║
║  │                                                                │ ║
║  │   TOO STRICT          │    RECOMMENDED    │   TOO LOOSE        │ ║
║  │   3 attempts/10min    │    5 attempts/5min│   Unlimited        │ ║
║  │   → Frustrating!      │    → Balanced     │   → Insecure!      │ ║
║  │                                                                │ ║
║  │ Smart Rate Limiting:                                           │ ║
║  │ • Progressive delay: 0s → 5s → 15s → 30s → lockout           │ ║
║  │ • Show countdown: "Try again in 45 seconds"                   │ ║
║  │ • Allow backup code to bypass rate limit (1 per lockout)      │ ║
║  │ • Different limits per IP vs per user                         │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

### Issue #6: Multiple Device Sync

**Sarah Chen:** *Đây là confusion phổ biến với users:*

```
┌─────────────────────────────────────────────────────────────────────┐
│              ISSUE #6: MULTIPLE DEVICE SYNC                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  USER CONFUSION:                                                    │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  "Tôi có 2 điện thoại. Scan QR ở phone 1, phone 2 có       │   │
│  │   thể dùng không? Mã có giống nhau không?"                  │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  CÁCH HOẠT ĐỘNG:                                                    │
│                                                                     │
│  SCENARIO A: Scan cùng QR trên nhiều devices                       │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │   Phone 1: Scan QR → Secret = JBSWY3D...                   │   │
│  │   Phone 2: Scan QR → Secret = JBSWY3D... (SAME!)           │   │
│  │                                                             │   │
│  │   Kết quả: CẢ HAI generate CÙNG MÃ! ✓                      │   │
│  │   (Miễn là scan TRƯỚC KHI verify setup)                    │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  SCENARIO B: Muốn thêm device sau khi đã setup                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │   ❌ QR code đã hết hạn sau khi verify                      │   │
│  │   ❌ Không có cách lấy lại secret (security!)               │   │
│  │                                                             │   │
│  │   Options:                                                  │   │
│  │   1. Export từ app (nếu app hỗ trợ - Authy, 1Password)     │   │
│  │   2. Disable rồi setup lại (scan QR trên tất cả devices)   │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  BEST PRACTICE - HƯỚNG DẪN USER:                                   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Khi setup 2FA:                                             │   │
│  │                                                             │   │
│  │  1. Scan QR trên TẤT CẢ devices bạn muốn dùng             │   │
│  │     TRƯỚC KHI nhấn "Verify"                                │   │
│  │                                                             │   │
│  │  2. Hoặc dùng app có sync như:                             │   │
│  │     • Authy (cloud sync)                                   │   │
│  │     • 1Password (vault sync)                               │   │
│  │     • Microsoft Authenticator (cloud backup)               │   │
│  │                                                             │   │
│  │  3. LUÔN lưu backup codes!                                 │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

# PHẦN 4: USE CASES KHÁC NHAU

## 4.1 Use Cases Overview

**James Park (Solution Architect):** *TOTP được implement khác nhau tùy theo use case:*

```
╔══════════════════════════════════════════════════════════════════════╗
║                         USE CASES MAP                                ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║                        ┌─────────────────┐                           ║
║                        │   TOTP Usage    │                           ║
║                        └────────┬────────┘                           ║
║                                 │                                    ║
║        ┌────────────────────────┼────────────────────────┐          ║
║        │                        │                        │          ║
║        ▼                        ▼                        ▼          ║
║  ┌───────────┐          ┌───────────┐          ┌───────────┐        ║
║  │ Consumer  │          │Enterprise │          │ Developer │        ║
║  │   Apps    │          │   Apps    │          │   Tools   │        ║
║  └─────┬─────┘          └─────┬─────┘          └─────┬─────┘        ║
║        │                      │                      │              ║
║        ▼                      ▼                      ▼              ║
║  • Social Media         • Corporate SSO       • GitHub/GitLab       ║
║  • E-commerce           • Banking             • AWS/GCP/Azure       ║
║  • Gaming               • Healthcare          • CI/CD Systems       ║
║  • Email                • Government          • API Access          ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

### Use Case 1: Consumer App (E-commerce)

**James Park:** *Đây là use case phổ biến nhất:*

```
┌─────────────────────────────────────────────────────────────────────┐
│           USE CASE 1: E-COMMERCE PLATFORM                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  CONTEXT:                                                           │
│  • Shopee, Lazada, Tiki type platforms                             │
│  • Millions of users, varying tech literacy                        │
│  • Need to protect payment info                                    │
│                                                                     │
│  REQUIREMENTS:                                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │ • TOTP optional (không bắt buộc)                            │   │
│  │ • Super easy setup (1-click enable)                         │   │
│  │ • Multiple recovery options                                 │   │
│  │ • Remember device for 30 days                               │   │
│  │ • Only require 2FA for sensitive actions                    │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  IMPLEMENTATION FLOW:                                               │
│                                                                     │
│  Normal Login:                                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  [Email] [Password] → Login                                 │   │
│  │                 ↓                                           │   │
│  │  If trusted device → Skip 2FA                               │   │
│  │  If new device → Request 2FA                                │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Sensitive Actions (ALWAYS require 2FA):                           │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  • Change password                                          │   │
│  │  • Change email/phone                                       │   │
│  │  • Add payment method                                       │   │
│  │  • Withdraw balance                                         │   │
│  │  • Large transactions (> $500)                             │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

```javascript
// CODE: E-commerce 2FA middleware

const require2FA = (options = {}) => {
    return async (req, res, next) => {
        const user = req.user;

        // Check if user has 2FA enabled
        if (!user.totp_enabled) {
            return next(); // No 2FA, continue
        }

        // Check trusted device
        const deviceToken = req.cookies['trusted_device'];
        if (deviceToken && await isValidTrustedDevice(user.id, deviceToken)) {
            // Skip 2FA for trusted device (not on sensitive actions)
            if (!options.alwaysRequire) {
                return next();
            }
        }

        // Check if already verified in this session
        if (req.session.totp_verified_at) {
            const verifiedAgo = Date.now() - req.session.totp_verified_at;

            // For sensitive actions, require re-verification if > 5 minutes
            if (options.alwaysRequire && verifiedAgo > 5 * 60 * 1000) {
                return res.status(403).json({
                    error: 'TOTP_REQUIRED',
                    message: 'Please verify your identity to continue'
                });
            }

            // For normal actions, valid for 1 hour
            if (verifiedAgo < 60 * 60 * 1000) {
                return next();
            }
        }

        // Require 2FA verification
        return res.status(403).json({
            error: 'TOTP_REQUIRED',
            message: 'Please enter your 2FA code'
        });
    };
};

// Usage
app.post('/api/change-password', require2FA({ alwaysRequire: true }), changePassword);
app.post('/api/withdraw', require2FA({ alwaysRequire: true }), withdrawBalance);
app.get('/api/orders', require2FA(), getOrders);  // Skip on trusted device
```

---

### Use Case 2: Enterprise App (Banking)

**James Park:** *Banking có yêu cầu nghiêm ngặt hơn nhiều:*

```
┌─────────────────────────────────────────────────────────────────────┐
│           USE CASE 2: BANKING APPLICATION                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  CONTEXT:                                                           │
│  • Financial institution                                            │
│  • Regulatory compliance (PCI-DSS, SOX)                            │
│  • High-value transactions                                          │
│                                                                     │
│  REQUIREMENTS:                                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │ • 2FA MANDATORY for all users                               │   │
│  │ • 8-digit TOTP (more secure than 6)                        │   │
│  │ • SHA256 algorithm (stronger than SHA1)                    │   │
│  │ • No "remember device" option                              │   │
│  │ • 2FA required for EVERY transaction                       │   │
│  │ • Hardware token option for high-value accounts            │   │
│  │ • Comprehensive audit logging                               │   │
│  │ • Session timeout: 5 minutes                                │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ENHANCED SECURITY MEASURES:                                        │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Transaction Signing:                                       │   │
│  │  ┌───────────────────────────────────────────────────────┐ │   │
│  │  │                                                       │ │   │
│  │  │  Transfer $5,000 to Account XXX-XXX?                 │ │   │
│  │  │                                                       │ │   │
│  │  │  Transaction Code: TXN-847291                        │ │   │
│  │  │                                                       │ │   │
│  │  │  Enter TOTP to confirm: [________]                   │ │   │
│  │  │                                                       │ │   │
│  │  │  ⚠️ Your TOTP code authorizes THIS specific         │ │   │
│  │  │     transaction only.                                │ │   │
│  │  │                                                       │ │   │
│  │  └───────────────────────────────────────────────────────┘ │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ADDITIONAL VERIFICATION LAYERS:                                    │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Transaction Amount    │    Required Verification          │   │
│  │  ──────────────────────┼──────────────────────────────────  │   │
│  │  < $1,000              │    TOTP only                       │   │
│  │  $1,000 - $10,000      │    TOTP + SMS confirmation        │   │
│  │  > $10,000             │    TOTP + SMS + Phone callback    │   │
│  │  > $50,000             │    TOTP + In-branch verification  │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

```javascript
// CODE: Banking-grade TOTP configuration

const bankingTOTPConfig = {
    // Stronger settings
    algorithm: 'SHA256',        // SHA256 instead of SHA1
    digits: 8,                  // 8 digits instead of 6
    period: 30,
    window: 0,                  // NO tolerance (strict timing)

    // Strict rate limiting
    rateLimit: {
        maxAttempts: 3,         // Only 3 tries
        lockoutDuration: 30 * 60 * 1000,  // 30 minute lockout
        requireCaptchaAfter: 1  // CAPTCHA after 1 failed attempt
    },

    // Session settings
    session: {
        maxAge: 5 * 60 * 1000,  // 5 minute session
        requireReauthForTx: true // Re-verify for each transaction
    },

    // Audit requirements
    audit: {
        logAllAttempts: true,
        logIPAndDevice: true,
        alertOnAnomalies: true,
        retentionDays: 2555     // 7 years (regulatory)
    }
};

// Transaction signing with TOTP
async function signTransaction(userId, transactionData, totpCode) {
    // Generate transaction-specific challenge
    const txnChallenge = crypto.createHash('sha256')
        .update(JSON.stringify({
            userId,
            amount: transactionData.amount,
            recipient: transactionData.recipient,
            timestamp: Math.floor(Date.now() / 30000) * 30000
        }))
        .digest('hex')
        .substring(0, 8);

    // Verify TOTP
    const isValid = await verifyTOTP(userId, totpCode, {
        ...bankingTOTPConfig,
        // Log transaction context
        auditContext: {
            transactionId: transactionData.id,
            amount: transactionData.amount,
            recipient: transactionData.recipient
        }
    });

    if (!isValid) {
        throw new Error('Invalid TOTP code');
    }

    // Create signed transaction record
    return {
        ...transactionData,
        signedAt: new Date(),
        signedWith: 'TOTP',
        challenge: txnChallenge
    };
}
```

---

### Use Case 3: Developer Tools (GitHub-style)

**James Park:** *Developer tools có requirements đặc biệt:*

```
┌─────────────────────────────────────────────────────────────────────┐
│           USE CASE 3: DEVELOPER PLATFORM (GITHUB)                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  CONTEXT:                                                           │
│  • Source code hosting                                              │
│  • API access via tokens                                            │
│  • CLI tools need authentication                                    │
│  • Open source maintainers (high-value targets)                    │
│                                                                     │
│  UNIQUE CHALLENGES:                                                 │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  1. API Access: Cannot use interactive TOTP                 │   │
│  │     → Solution: Personal Access Tokens (PAT)                │   │
│  │                                                             │   │
│  │  2. CLI Tools: No UI for TOTP input                         │   │
│  │     → Solution: Device authorization flow                   │   │
│  │                                                             │   │
│  │  3. CI/CD Pipelines: Automated, no human present            │   │
│  │     → Solution: Machine tokens (no 2FA)                    │   │
│  │                                                             │   │
│  │  4. SSH Keys: Different auth mechanism                       │   │
│  │     → Solution: SSH key + TOTP for web console             │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  2FA ENFORCEMENT STRATEGY:                                          │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Access Type          │    2FA Required?                    │   │
│  │  ─────────────────────┼────────────────────────────────────  │   │
│  │  Web Login            │    YES                              │   │
│  │  API with PAT         │    NO (PAT created with 2FA)       │   │
│  │  Git over HTTPS       │    NO (uses PAT)                   │   │
│  │  Git over SSH         │    NO (SSH key auth)               │   │
│  │  OAuth App            │    YES (on authorization)          │   │
│  │  CLI Login            │    YES (device flow)               │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ORGANIZATION ENFORCEMENT:                                          │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Organization Settings:                                     │   │
│  │                                                             │   │
│  │  [✓] Require 2FA for all members                           │   │
│  │  [✓] Require 2FA for outside collaborators                 │   │
│  │  [ ] Allow SMS as 2FA method (not recommended)             │   │
│  │  [✓] Require FIDO security key for admins                  │   │
│  │                                                             │   │
│  │  Grace period: [7 days] for new members to enable 2FA      │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

```javascript
// CODE: Developer platform token management

class DeveloperTokenService {
    /**
     * Create Personal Access Token
     * Requires 2FA verification at creation time
     */
    async createPAT(userId, tokenData, totpCode) {
        // Verify 2FA before creating token
        const isValid = await this.totpService.verify(userId, totpCode);
        if (!isValid) {
            throw new AuthError('2FA verification required to create token');
        }

        // Generate token
        const token = crypto.randomBytes(32).toString('hex');
        const tokenHash = await bcrypt.hash(token, 10);

        await this.db('personal_access_tokens').insert({
            user_id: userId,
            name: tokenData.name,
            token_hash: tokenHash,
            scopes: JSON.stringify(tokenData.scopes),
            expires_at: tokenData.expiresAt,
            created_with_2fa: true,  // Record that 2FA was used
            last_used_at: null
        });

        // Return token (ONLY SHOWN ONCE!)
        return {
            token: `ghp_${token}`,  // Prefix for identification
            warning: 'Copy this token now. It will not be shown again.'
        };
    }

    /**
     * CLI Device Authorization Flow
     * For: gh auth login
     */
    async initiateDeviceAuth(clientId) {
        const deviceCode = crypto.randomBytes(16).toString('hex');
        const userCode = this.generateUserCode(); // e.g., "ABCD-1234"

        await this.db('device_auth_requests').insert({
            device_code: deviceCode,
            user_code: userCode,
            client_id: clientId,
            expires_at: new Date(Date.now() + 15 * 60 * 1000), // 15 min
            status: 'pending'
        });

        return {
            device_code: deviceCode,
            user_code: userCode,
            verification_uri: 'https://example.com/device',
            verification_uri_complete: `https://example.com/device?code=${userCode}`,
            expires_in: 900,
            interval: 5  // Poll every 5 seconds
        };
    }

    /**
     * User authorizes device (in browser, with 2FA)
     */
    async authorizeDevice(userId, userCode, totpCode) {
        // Find pending request
        const request = await this.db('device_auth_requests')
            .where({ user_code: userCode, status: 'pending' })
            .where('expires_at', '>', new Date())
            .first();

        if (!request) {
            throw new Error('Invalid or expired code');
        }

        // Verify 2FA
        const user = await this.db('users').where({ id: userId }).first();
        if (user.totp_enabled) {
            const isValid = await this.totpService.verify(userId, totpCode);
            if (!isValid) {
                throw new AuthError('Invalid 2FA code');
            }
        }

        // Generate access token for device
        const accessToken = await this.createAccessToken(userId, request.client_id);

        // Update request
        await this.db('device_auth_requests')
            .where({ device_code: request.device_code })
            .update({
                status: 'authorized',
                user_id: userId,
                access_token: accessToken
            });

        return { success: true };
    }
}
```

---

### Use Case 4: API-Only Services

**James Park:** *API services có approach khác:*

```
┌─────────────────────────────────────────────────────────────────────┐
│           USE CASE 4: API-ONLY SERVICE (AWS-STYLE)                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  CONTEXT:                                                           │
│  • Cloud infrastructure (AWS, GCP, Azure)                          │
│  • Programmatic access                                              │
│  • Admin console with high privileges                               │
│                                                                     │
│  MULTI-LAYER SECURITY:                                              │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Layer 1: Root Account                                      │   │
│  │  ├─ TOTP mandatory                                         │   │
│  │  ├─ Hardware MFA required for destructive actions          │   │
│  │  └─ Used only for account-level settings                   │   │
│  │                                                             │   │
│  │  Layer 2: IAM Users (humans)                                │   │
│  │  ├─ TOTP optional but strongly recommended                 │   │
│  │  ├─ Can be enforced via IAM policy                        │   │
│  │  └─ Console access requires 2FA                            │   │
│  │                                                             │   │
│  │  Layer 3: Service Accounts (machines)                       │   │
│  │  ├─ No TOTP (automated)                                    │   │
│  │  ├─ Access Key + Secret Key                                │   │
│  │  ├─ IP restrictions                                        │   │
│  │  └─ Least privilege permissions                            │   │
│  │                                                             │   │
│  │  Layer 4: Temporary Credentials (STS)                       │   │
│  │  ├─ Short-lived tokens (1-12 hours)                        │   │
│  │  ├─ Require MFA to assume role                             │   │
│  │  └─ Session policies                                       │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  MFA-PROTECTED API CALLS:                                           │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  // IAM Policy requiring MFA                                │   │
│  │  {                                                          │   │
│  │    "Effect": "Deny",                                        │   │
│  │    "Action": [                                              │   │
│  │      "ec2:TerminateInstances",                             │   │
│  │      "rds:DeleteDBInstance",                               │   │
│  │      "s3:DeleteBucket"                                     │   │
│  │    ],                                                       │   │
│  │    "Resource": "*",                                         │   │
│  │    "Condition": {                                           │   │
│  │      "BoolIfExists": {                                      │   │
│  │        "aws:MultiFactorAuthPresent": "false"               │   │
│  │      }                                                      │   │
│  │    }                                                        │   │
│  │  }                                                          │   │
│  │                                                             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

```javascript
// CODE: MFA-protected API endpoint

class CloudAPIService {
    /**
     * Get temporary credentials with MFA
     */
    async assumeRoleWithMFA(params) {
        const { userId, roleArn, totpCode, durationSeconds = 3600 } = params;

        // Get user's MFA device
        const mfaDevice = await this.db('mfa_devices')
            .where({ user_id: userId, is_active: true })
            .first();

        if (!mfaDevice) {
            throw new Error('MFA not enabled for this user');
        }

        // Verify TOTP
        const secret = await this.decryptSecret(mfaDevice.secret_encrypted);
        const isValid = authenticator.verify({ token: totpCode, secret });

        if (!isValid) {
            throw new AuthError('Invalid MFA code');
        }

        // Generate temporary credentials
        const tempCredentials = {
            accessKeyId: `ASIA${crypto.randomBytes(8).toString('hex').toUpperCase()}`,
            secretAccessKey: crypto.randomBytes(32).toString('base64'),
            sessionToken: crypto.randomBytes(64).toString('base64'),
            expiration: new Date(Date.now() + durationSeconds * 1000)
        };

        // Store session
        await this.db('temporary_sessions').insert({
            user_id: userId,
            role_arn: roleArn,
            access_key_id: tempCredentials.accessKeyId,
            session_token_hash: await bcrypt.hash(tempCredentials.sessionToken, 10),
            mfa_verified: true,
            expires_at: tempCredentials.expiration
        });

        return {
            credentials: tempCredentials,
            assumedRole: roleArn
        };
    }

    /**
     * Verify MFA before destructive action
     */
    async executeDestructiveAction(sessionToken, action, totpCode) {
        const session = await this.getSession(sessionToken);

        // Check if action requires MFA
        const requiresMFA = this.destructiveActions.includes(action.type);

        if (requiresMFA) {
            // Even with valid session, require fresh MFA for destructive actions
            const user = await this.db('users').where({ id: session.user_id }).first();
            const isValid = await this.verifyTOTP(user.id, totpCode);

            if (!isValid) {
                await this.logSecurityEvent({
                    type: 'DESTRUCTIVE_ACTION_MFA_FAILED',
                    userId: user.id,
                    action: action.type,
                    resource: action.resource
                });
                throw new AuthError('MFA verification required for this action');
            }
        }

        // Execute action
        return this.executeAction(action);
    }
}
```

---

## 4.2 Use Case Comparison Matrix

**James Park:** *Tổng hợp so sánh các use cases:*

```
╔══════════════════════════════════════════════════════════════════════════════════╗
║                         USE CASE COMPARISON MATRIX                               ║
╠══════════════════════════════════════════════════════════════════════════════════╣
║                                                                                  ║
║  Feature              │ Consumer  │ Banking   │ Developer │ Cloud API            ║
║  ─────────────────────┼───────────┼───────────┼───────────┼──────────────────    ║
║  2FA Mandatory        │ Optional  │ Required  │ Optional* │ Role-based           ║
║  Algorithm            │ SHA1      │ SHA256    │ SHA1      │ SHA1/SHA256          ║
║  Digits               │ 6         │ 8         │ 6         │ 6                    ║
║  Remember Device      │ 30 days   │ Never     │ 7 days    │ Session-based        ║
║  Session Timeout      │ 24 hours  │ 5 min     │ 2 hours   │ Configurable         ║
║  Backup Codes         │ Yes       │ Yes       │ Yes       │ Recovery keys        ║
║  Hardware Token       │ No        │ Optional  │ Optional  │ Required (root)      ║
║  API Access           │ N/A       │ Per-tx    │ PAT       │ MFA-session          ║
║  Rate Limit           │ 5/5min    │ 3/30min   │ 5/5min    │ 3/15min              ║
║                                                                                  ║
║  * Organization can enforce                                                      ║
║                                                                                  ║
╚══════════════════════════════════════════════════════════════════════════════════╝
```

---

# PHẦN 5: TỔNG KẾT

## 5.1 Checklist Cho Người Mới

**Prof. David Kim:** *Đây là checklist để implement TOTP từ đầu:*

```
╔══════════════════════════════════════════════════════════════════════╗
║              TOTP IMPLEMENTATION CHECKLIST FOR BEGINNERS             ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║  PHASE 1: PREPARATION                                               ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ □ Chọn library TOTP phù hợp với stack                         │ ║
║  │ □ Setup encryption key management (env vars hoặc KMS)          │ ║
║  │ □ Design database schema (copy từ guide này)                   │ ║
║  │ □ Plan recovery flow (backup codes + support process)          │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  PHASE 2: BASIC IMPLEMENTATION                                      ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ □ API: POST /totp/setup - Generate secret & QR                 │ ║
║  │ □ API: POST /totp/verify-setup - Verify & enable               │ ║
║  │ □ API: POST /totp/verify - Verify during login                 │ ║
║  │ □ API: POST /totp/disable - Disable with verification          │ ║
║  │ □ Generate & display backup codes                              │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  PHASE 3: SECURITY HARDENING                                        ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ □ Encrypt secrets in database (AES-256-GCM)                    │ ║
║  │ □ Implement rate limiting (5 attempts/5 min)                   │ ║
║  │ □ Add replay attack prevention                                 │ ║
║  │ □ Use timing-safe comparison                                   │ ║
║  │ □ Log all attempts for audit                                   │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  PHASE 4: UX POLISH                                                 ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ □ Clear setup instructions                                     │ ║
║  │ □ Manual entry option (not just QR)                           │ ║
║  │ □ Show countdown timer                                         │ ║
║  │ □ Helpful error messages                                       │ ║
║  │ □ Recovery flow documentation                                  │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  PHASE 5: TESTING                                                   ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │ □ Unit tests for TOTP generation/verification                  │ ║
║  │ □ Integration tests for full flow                              │ ║
║  │ □ Test time drift scenarios                                    │ ║
║  │ □ Test rate limiting                                           │ ║
║  │ □ Test backup code flow                                        │ ║
║  │ □ Security audit                                               │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

## 5.2 Quick Reference Card

```
╔══════════════════════════════════════════════════════════════════════╗
║                    TOTP QUICK REFERENCE CARD                         ║
╠══════════════════════════════════════════════════════════════════════╣
║                                                                      ║
║  FORMULA:                                                            ║
║  ┌────────────────────────────────────────────────────────────────┐ ║
║  │  TOTP = HMAC-SHA1(secret, floor(time/30)) mod 10^6            │ ║
║  └────────────────────────────────────────────────────────────────┘ ║
║                                                                      ║
║  DEFAULT CONFIG:                                                     ║
║  • Algorithm: SHA1                                                   ║
║  • Digits: 6                                                         ║
║  • Period: 30 seconds                                               ║
║  • Window: ±1 step (90 seconds total)                               ║
║                                                                      ║
║  QR CODE FORMAT:                                                     ║
║  otpauth://totp/{issuer}:{account}?                                 ║
║    secret={base32_secret}&                                          ║
║    issuer={issuer}&                                                 ║
║    algorithm={SHA1|SHA256|SHA512}&                                  ║
║    digits={6|8}&                                                    ║
║    period={30|60}                                                   ║
║                                                                      ║
║  SECURITY MUSTS:                                                     ║
║  • Encrypt secret at rest ✓                                         ║
║  • Rate limit attempts ✓                                            ║
║  • Prevent replay attacks ✓                                         ║
║  • Timing-safe comparison ✓                                         ║
║  • Provide backup codes ✓                                           ║
║                                                                      ║
║  COMMON MISTAKES:                                                    ║
║  • Storing secret in plain text ✗                                   ║
║  • No rate limiting ✗                                               ║
║  • String comparison (timing attack) ✗                              ║
║  • No recovery options ✗                                            ║
║  • Exposing secret in logs ✗                                        ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
```

---

## 5.3 Final Words From Panel

**Prof. David Kim:** *TOTP không phức tạp khi bạn hiểu concept cơ bản: shared secret + time = one-time code.*

**Sarah Chen:** *Bắt đầu với library có sẵn, đừng tự implement crypto. Focus vào security best practices.*

**Michael Torres:** *Database design quan trọng. Encrypt secrets, log attempts, plan for recovery.*

**Dr. Emma Watson:** *Test kỹ các edge cases: time drift, rate limit, backup codes. Users sẽ gặp tất cả.*

**James Park:** *Chọn implementation phù hợp với use case. Consumer app khác banking app khác developer tools.*

---

*Tài liệu được tạo để hỗ trợ developers mới tiếp cận MFA TOTP một cách dễ dàng và toàn diện.*

*Version: 1.0 | Complementary to: MFA_TOTP_Expert_Analysis.md*
