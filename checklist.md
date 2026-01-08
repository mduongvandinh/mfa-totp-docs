# Implementation Checklist

> Checklist đầy đủ để deploy TOTP cho production

---

## Phase 1: Preparation

- [ ] Chọn TOTP library phù hợp với tech stack
- [ ] Setup encryption key management (env vars hoặc KMS)
- [ ] Design database schema
- [ ] Plan recovery flow (backup codes + support process)
- [ ] Define security requirements (rate limit, lockout policy)

---

## Phase 2: Database Setup

### Users Table
- [ ] Add `totp_enabled` boolean column
- [ ] Add `totp_verified` boolean column
- [ ] Add `totp_enabled_at` timestamp column

### TOTP Secrets Table
- [ ] Create table with encrypted secret storage
- [ ] Include `encryption_iv` and `encryption_tag`
- [ ] Store `algorithm`, `digits`, `period` config
- [ ] Add unique constraint per user

### Backup Codes Table
- [ ] Store hashed codes (SHA256)
- [ ] Track `is_used` status
- [ ] Log `used_at` and `used_ip`
- [ ] Group by `batch_id`

### Attempts Log Table
- [ ] Log all verification attempts
- [ ] Store `success`, `failure_reason`
- [ ] Include `ip_address`, `user_agent`
- [ ] Record `time_drift` for debugging

### Used Tokens Table
- [ ] Track used tokens for replay prevention
- [ ] Auto-expire after 2x period (60s default)
- [ ] Create cleanup job

---

## Phase 3: API Endpoints

### Setup Flow
- [ ] `POST /auth/totp/setup` - Generate secret & QR
- [ ] `POST /auth/totp/verify-setup` - Verify & enable
- [ ] Return backup codes after successful setup

### Verification Flow
- [ ] `POST /auth/totp/verify` - Verify during login
- [ ] Support backup code verification
- [ ] Implement rate limiting

### Management Flow
- [ ] `POST /auth/totp/disable` - Disable with verification
- [ ] `POST /auth/totp/backup-codes/regenerate` - Generate new codes
- [ ] `GET /auth/totp/status` - Check TOTP status

---

## Phase 4: Security Hardening

### Secret Management
- [ ] Encrypt secrets at rest (AES-256-GCM)
- [ ] Store encryption keys in HSM/KMS
- [ ] Generate QR codes over HTTPS only
- [ ] Never log secrets

### Rate Limiting
- [ ] Max 5 attempts per 5 minutes
- [ ] Progressive delays (1s, 2s, 4s, 8s...)
- [ ] Account lockout after 10 failures
- [ ] IP-based rate limiting

### Replay Prevention
- [ ] Track used tokens
- [ ] Expire tokens after 60s
- [ ] Hash tokens before storage

### Timing Safety
- [ ] Use timing-safe comparison
- [ ] Use CSPRNG for secret generation
- [ ] Validate input format (6 digits only)

### Time Synchronization
- [ ] NTP daemon running
- [ ] Time drift monitoring
- [ ] Allow ±1 window tolerance
- [ ] Alert on >30s drift

---

## Phase 5: Backup & Recovery

- [ ] Generate 10 backup codes
- [ ] Store backup codes hashed
- [ ] One-time use enforcement
- [ ] Recovery flow requires identity verification
- [ ] Document recovery process

---

## Phase 6: User Experience

### Setup UX
- [ ] Clear instructions with benefits
- [ ] QR code + Manual entry option
- [ ] Verify setup immediately
- [ ] Show backup codes BEFORE completing
- [ ] Force acknowledgment: "I saved my backup codes"

### Login UX
- [ ] Show countdown timer
- [ ] Copy-paste friendly input
- [ ] Clear error messages
- [ ] "Lost phone?" link to backup codes
- [ ] Remember device option (if applicable)

### Accessibility
- [ ] Auto-submit on last digit (optional)
- [ ] Support paste from clipboard
- [ ] Screen reader friendly labels
- [ ] High contrast mode support

---

## Phase 7: Testing

### Unit Tests
- [ ] Secret generation (uniqueness, length)
- [ ] Token generation (format, consistency)
- [ ] Token verification (valid, invalid, window)
- [ ] Encryption/decryption
- [ ] Backup codes (generate, verify, use)

### Integration Tests
- [ ] Full setup flow
- [ ] Full login flow with TOTP
- [ ] Backup code recovery
- [ ] Rate limiting behavior
- [ ] Replay attack prevention

### Security Tests
- [ ] Timing attack resistance
- [ ] Brute force protection
- [ ] SQL injection (if applicable)
- [ ] Secret exposure in logs/errors

---

## Phase 8: Monitoring & Alerting

- [ ] Failed attempt metrics
- [ ] Success rate monitoring
- [ ] Anomaly detection (unusual patterns)
- [ ] Geographic impossible travel alerts
- [ ] Rate limit trigger alerts
- [ ] Time drift monitoring

---

## Phase 9: Documentation

- [ ] API documentation
- [ ] User guide for setup
- [ ] Recovery process guide
- [ ] Support team playbook
- [ ] Security considerations

---

## Quick Reference

```
┌─────────────────────────────────────────────────────────────┐
│                    TOTP FORMULA                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  TOTP = HMAC-SHA1(secret, floor(time/30)) mod 10^6         │
│                                                             │
│  Default Config:                                            │
│  • Algorithm: SHA1                                          │
│  • Digits: 6                                                │
│  • Period: 30 seconds                                       │
│  • Window: ±1 step                                          │
│                                                             │
│  Rate Limit:                                                │
│  • 5 attempts / 5 minutes                                   │
│  • Account lockout: 10 failures                            │
│                                                             │
│  Backup Codes:                                              │
│  • 10 codes per user                                        │
│  • 8 characters each                                        │
│  • One-time use                                             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

<div class="chapter-nav">
    <a href="#/quick-reference">← Quick Reference</a>
    <a href="#/glossary">Glossary →</a>
</div>
