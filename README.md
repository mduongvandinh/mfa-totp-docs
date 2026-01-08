# MFA TOTP Complete Guide

> **Multi-Factor Authentication với Time-based One-Time Password**
>
> Tài liệu chuyên sâu từ A-Z, được xây dựng qua cuộc thảo luận giữa các chuyên gia AI

---

## Giới Thiệu

**TOTP (Time-based One-Time Password)** là phương thức xác thực hai yếu tố phổ biến nhất hiện nay, được sử dụng bởi Google Authenticator, Microsoft Authenticator, Authy và hàng triệu ứng dụng khác.

Tài liệu này cung cấp hướng dẫn **toàn diện** về TOTP:

```
┌─────────────────────────────────────────────────────────────────┐
│                    NỘI DUNG CHÍNH                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  📚 LÝ THUYẾT          │  💻 THỰC HÀNH                         │
│  ├─ TOTP là gì?        │  ├─ Database Schema                   │
│  ├─ Cơ chế hoạt động   │  ├─ Server Implementation             │
│  ├─ HMAC-SHA1 deep dive│  ├─ API Design                        │
│  └─ RFC 6238 analysis  │  └─ Testing Strategy                  │
│                        │                                        │
│  🔐 SECURITY           │  🏢 USE CASES                          │
│  ├─ Attack Vectors     │  ├─ Consumer Apps                     │
│  ├─ Mitigations        │  ├─ Enterprise/Banking                │
│  └─ Best Practices     │  └─ Developer Tools                   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Panel Chuyên Gia

Tài liệu được xây dựng thông qua **kỹ thuật Power Tips nâng cao**:

<div class="expert-panel">

<div class="expert-card">
    <div class="avatar">👨‍🔬</div>
    <div class="name">Dr. Alice Chen</div>
    <div class="role">Security Architect</div>
</div>

<div class="expert-card">
    <div class="avatar">👨‍🏫</div>
    <div class="name">Prof. Boris Volkov</div>
    <div class="role">Cryptographer</div>
</div>

<div class="expert-card">
    <div class="avatar">👩‍💻</div>
    <div class="name">Maria Santos</div>
    <div class="role">DevSecOps Lead</div>
</div>

<div class="expert-card">
    <div class="avatar">🕵️</div>
    <div class="name">Dr. James Wright</div>
    <div class="role">Devil's Advocate</div>
</div>

<div class="expert-card">
    <div class="avatar">👨‍🎨</div>
    <div class="name">Sensei Tanaka</div>
    <div class="role">UX Security Expert</div>
</div>

</div>

### Kỹ Thuật Sử Dụng

| Kỹ thuật | Mô tả | Áp dụng |
|----------|-------|---------|
| **Role-play** | Mỗi expert có chuyên môn riêng | Đa góc nhìn |
| **Devil's Advocate** | Phản biện, tìm lỗ hổng | Security analysis |
| **Teach-back** | Giải thích lại để verify | Đảm bảo chính xác |

---

## Tài Liệu Chính

<div class="learning-paths">

<div class="path-card beginner">
    <div class="path-icon">📖</div>
    <div class="path-title">Expert Analysis</div>
    <div class="path-desc">Phân tích chuyên sâu từ góc nhìn của 5 chuyên gia: Lý thuyết TOTP, HMAC-SHA1, Server implementation, Database schema, Attack vectors</div>
    <div class="path-chapters"><a href="#/expert-analysis">Xem tài liệu →</a></div>
</div>

<div class="path-card intermediate">
    <div class="path-icon">🌱</div>
    <div class="path-title">Beginner Guide</div>
    <div class="path-desc">Hướng dẫn cho người mới: Giải thích TOTP đơn giản, Database design (6 tables), Top 10 issues, 4 use cases thực tế</div>
    <div class="path-chapters"><a href="#/beginner-guide">Xem tài liệu →</a></div>
</div>

<div class="path-card advanced">
    <div class="path-icon">📋</div>
    <div class="path-title">Quick Reference</div>
    <div class="path-desc">Tham chiếu nhanh: TOTP formula, OTPAuth URI format, Security checklist, Common configurations, API templates</div>
    <div class="path-chapters"><a href="#/quick-reference">Xem tài liệu →</a></div>
</div>

</div>

---

## Quick Reference

```
╔══════════════════════════════════════════════════════════════════╗
║                    TOTP QUICK REFERENCE                          ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║  FORMULA:                                                        ║
║  TOTP = HMAC-SHA1(secret, floor(time/30)) mod 10^6              ║
║                                                                  ║
║  DEFAULT CONFIG:                                                 ║
║  • Algorithm: SHA1    • Digits: 6    • Period: 30s              ║
║                                                                  ║
║  QR CODE FORMAT:                                                 ║
║  otpauth://totp/{issuer}:{account}?secret={base32}&...          ║
║                                                                  ║
║  SECURITY CHECKLIST:                                             ║
║  ✓ Encrypt secret at rest (AES-256-GCM)                         ║
║  ✓ Rate limit (5 attempts/5 min)                                ║
║  ✓ Prevent replay attacks                                       ║
║  ✓ Timing-safe comparison                                       ║
║  ✓ Provide backup codes (10 codes)                              ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
```

---

## Tài Liệu Tham Khảo

- [RFC 6238 - TOTP Standard](https://datatracker.ietf.org/doc/html/rfc6238)
- [RFC 4226 - HOTP Standard](https://datatracker.ietf.org/doc/html/rfc4226)
- [NIST SP 800-63B - Digital Identity Guidelines](https://pages.nist.gov/800-63-3/sp800-63b.html)
- [OWASP MFA Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Multifactor_Authentication_Cheat_Sheet.html)

---

<div class="chapter-nav">
    <span></span>
    <a href="#/quick-start">Bắt đầu nhanh →</a>
</div>

---

*Tài liệu được tạo thông qua kỹ thuật Role-play, Devil's Advocate, và Teach-back*

*Version: 1.0 | Last Updated: January 2025*
