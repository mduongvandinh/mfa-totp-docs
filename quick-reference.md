# Quick Reference

> Tham chiếu nhanh các thông tin quan trọng về TOTP

---

## TOTP Formula

```
╔══════════════════════════════════════════════════════════════════╗
║                         TOTP FORMULA                             ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║   TOTP = HMAC-SHA1(Secret, Counter) mod 10^digits               ║
║                                                                  ║
║   Counter = floor(UnixTime / Period)                            ║
║                                                                  ║
║   Default Values:                                                ║
║   • Period = 30 seconds                                          ║
║   • Digits = 6                                                   ║
║   • Algorithm = SHA1                                             ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
```

---

## OTPAuth URI Format

```
otpauth://totp/{issuer}:{account}?
    secret={base32_secret}&
    issuer={issuer}&
    algorithm={SHA1|SHA256|SHA512}&
    digits={6|8}&
    period={30|60}
```

**Example:**
```
otpauth://totp/MyApp:user@example.com?
    secret=JBSWY3DPEHPK3PXP&
    issuer=MyApp&
    algorithm=SHA1&
    digits=6&
    period=30
```

---

## Security Checklist

| Item | Recommended |
|------|-------------|
| Secret encryption | AES-256-GCM |
| Rate limit | 5 attempts / 5 min |
| Lockout | After 10 failures |
| Time window | ±1 step (90s total) |
| Backup codes | 10 codes |
| Token comparison | Timing-safe |
| Replay prevention | Track used tokens |

---

## Common Configurations

| App | Algorithm | Digits | Period |
|-----|-----------|--------|--------|
| Google Authenticator | SHA1 | 6 | 30s |
| Microsoft Authenticator | SHA1 | 6 | 30s |
| Authy | SHA1 | 6-7 | 30s |
| GitHub | SHA1 | 6 | 30s |
| AWS | SHA1 | 6 | 30s |
| Steam Guard | SHA1 | 5 | 30s |
| Banks (high security) | SHA256 | 8 | 60s |

---

## API Endpoints Template

```
POST /auth/totp/setup
  → Returns: { qrCode, secret, instructions }

POST /auth/totp/verify-setup
  Body: { token }
  → Returns: { success, backupCodes }

POST /auth/totp/verify
  Body: { pendingAuthToken, totpToken }
  → Returns: { success, accessToken }

POST /auth/totp/disable
  Body: { token, password }
  → Returns: { success }
```

---

## Database Tables

```
┌─────────────────┐
│     users       │
├─────────────────┤
│ totp_enabled    │
│ totp_verified   │
│ totp_enabled_at │
└────────┬────────┘
         │
    ┌────┴────┬──────────┬──────────┐
    ▼         ▼          ▼          ▼
┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐
│secrets │ │backup  │ │attempts│ │used    │
│        │ │codes   │ │        │ │tokens  │
└────────┘ └────────┘ └────────┘ └────────┘
```

---

## Popular Libraries

| Language | Library | Notes |
|----------|---------|-------|
| Node.js | otplib | Full featured |
| Node.js | speakeasy | Popular |
| Python | pyotp | Lightweight |
| Python | django-otp | Django integration |
| Java | java-otp | Lightweight |
| Go | pquerna/otp | RFC compliant |
| Rust | totp-rs | Type-safe |
| C#/.NET | Otp.NET | RFC compliant |

---

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| Invalid code | Wrong code entered | Retry with new code |
| Code expired | >30s since generation | Wait for new code |
| Too many attempts | Rate limit hit | Wait 5 minutes |
| Token already used | Replay attempt | Wait for new code |
| Time sync error | Clock drift | Sync device time |

---

## Troubleshooting

```
┌─────────────────────────────────────────────────────────────┐
│                 TROUBLESHOOTING GUIDE                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  "Code always invalid"                                      │
│  ├─ Check device time sync                                  │
│  ├─ Verify correct account in app                          │
│  └─ Try backup code                                        │
│                                                             │
│  "QR code won't scan"                                       │
│  ├─ Use manual entry option                                │
│  ├─ Increase screen brightness                             │
│  └─ Try different authenticator app                        │
│                                                             │
│  "Lost phone"                                               │
│  ├─ Use backup codes                                       │
│  ├─ Contact support with ID verification                   │
│  └─ Use trusted device if available                        │
│                                                             │
│  "Rate limit locked"                                        │
│  ├─ Wait for lockout to expire                            │
│  ├─ Use backup code (bypasses rate limit)                 │
│  └─ Contact support if urgent                              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

<div class="chapter-nav">
    <a href="#/beginner-guide">← Beginner Guide</a>
    <a href="#/checklist">Checklist →</a>
</div>
