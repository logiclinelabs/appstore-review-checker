# App Store Review Checker

A [Claude Code](https://claude.ai/claude-code) skill that analyzes iOS/macOS app source code against [Apple's App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) and generates a comprehensive compliance report — before you submit.

Built by [LogicLine Labs](https://www.logiclinelabs.com) after getting rejected one too many times.

---

## What It Does

Scans your Xcode project and produces a compliance report with:

- **Blockers** — Issues that will get your app rejected, with exact file locations and fixes
- **Warnings** — Potential problems to review before submitting
- **Passed checks** — What you're already doing right
- **Entitlements matrix** — Cross-reference of declared capabilities vs. actual code usage
- **Manual checklist** — Pre-submission tasks organized by category

## Quick Start

### Install

```bash
claude install-skill github.com/logiclinelabs/appstore-review-checker
```

### Use

Open your iOS project in Claude Code and say:

> "Check my app for App Store compliance"

Or any variation: "Will Apple reject this?", "App Store review check", "Pre-submission audit", etc.

The skill runs automatically — no manual commands needed.

---

## What It Checks

The scanner validates against all 6 sections of Apple's guidelines:

| Section | What It Catches |
|---------|----------------|
| **1.x Safety** | Objectionable content, COPPA compliance, kids app rules |
| **2.x Performance** | Debug URLs in production, beta labels outside `#if DEBUG`, `try!` crash risks, thread blocking |
| **3.x Business** | Third-party payment SDKs (Stripe, PayPal), missing subscription terms, missing restore purchases, missing EULA/Terms |
| **4.x Design** | Low view count, excessive WebViews, missing accessibility, third-party login without Sign in with Apple |
| **5.x Legal** | Missing privacy policy, no account deletion, tracking SDKs without ATT, AI features without disclosure, missing medical disclaimers |
| **6.x Additional** | Deprecated APIs (`UIWebView`, `UIAlertView`), missing support contact, competing platform mentions, missing rate/review prompt |

Plus:
- **14 permission APIs** — Camera, Microphone, Photos, Contacts, Calendars, Bluetooth, Motion, Face ID, HealthKit, Location, NFC, Siri, Local Network, Speech
- **Entitlement cross-reference** — Detects declared-but-unused and used-but-undeclared capabilities
- **Usage description audit** — Ensures every permission API has a matching `NS*UsageDescription` in Info.plist

---

## How It Works

Two-step process:

### Step 1: Scan

A bash script (`scan.sh`) runs `grep` patterns across your Swift files, Info.plist, entitlements, and xcprivacy manifests. No external dependencies — just bash and grep.

**What it scans:**
- `.swift` files for feature detection (auth, IAP, HealthKit, AI, subscriptions, etc.)
- `.entitlements` for declared capabilities
- `Info.plist` for permissions and metadata
- `.xcprivacy` for privacy manifests

**What it skips:** `build/`, `Pods/`, `SourcePackages/`

### Step 2: Analyze

Claude interprets the scan output using heuristic rules:

| Finding | Interpretation | Action |
|---------|---------------|--------|
| `HAS_AUTH=./path/file.swift` | Auth feature detected | Check SIWA, account deletion |
| `HAS_AUTH=` (blank) | No auth | Skip related checks |
| `FORCE_TRY=5` | 5 force-try statements | WARNING — crash risk |
| `ENTITLEMENTS: DECLARED=1, CODE_USAGE=0` | Declared but unused | **BLOCKER** — remove it |
| `ENTITLEMENTS: DECLARED=0, CODE_USAGE=1` | Used but not declared | **BLOCKER** — add entitlement |
| Tracking SDK + No ATT | Missing permission | **BLOCKER** |
| Third-party login + No SIWA | Missing Apple login | **BLOCKER** (4.8) |
| Subscriptions + No manage link | Missing control | **BLOCKER** (3.1.2) |

---

## Report Format

The output is a structured Markdown report:

```
# App Store Review Compliance Report

**App:** MyApp  **Date:** 2026-04-02  **Score:** 18/22 (82%)

## Summary
| ❌ Blockers | ⚠️ Warnings | ✅ Passed |
|-------------|-------------|----------|
| 2           | 2           | 18       |

> 🚫 NOT READY — fix 2 blocker(s) before submitting.

## ❌ Blockers (must fix)

### B1. Missing Account Deletion — Guideline 5.1.1(v)
**Found:** `AuthManager.swift:23` — createUser detected, no deleteAccount
**Risk:** Apple requires account deletion for all apps with account creation
**Code fix:** Add account deletion flow in Settings
**📍 Fix in ASC:** ASC > App Privacy > Data Linked to You

## ⚠️ Warnings
| # | Check | Guideline | Found | Fix |
|---|-------|-----------|-------|-----|
| W1 | Force try | 2.5 | 3 instances | Replace with do/catch |

## ✅ Passed
**Safety:** No objectionable content | **Performance:** No debug URLs
**Business:** Restore purchases ✓, Terms ✓ | **Design:** SIWA ✓
**Legal:** Privacy policy ✓, ATT ✓ | **Entitlements:** All matched

## 📋 Manual Checklist
- [ ] Screenshots match current build
- [ ] Demo account in Review Notes
- [ ] Privacy labels match actual behavior
```

The report also tells you exactly **where to fix things in App Store Connect** — not just in code.

---

## Manual Installation

If you prefer not to use `claude install-skill`:

```bash
mkdir -p ~/.claude/skills/appstore-review-checker
# Copy SKILL.md and scan.sh to that directory
```

Or clone this repo:

```bash
git clone https://github.com/logiclinelabs/appstore-review-checker.git ~/.claude/skills/appstore-review-checker
```

---

## Trigger Keywords

The skill activates automatically when you say things like:

- "Check my app for App Store review"
- "Will Apple reject this?"
- "App Store compliance check"
- "Pre-submission audit"
- "Review my iOS app"
- "Check guideline compliance"

---

## Official Sources

This skill checks against guidelines published at:

- [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [Account Deletion Requirements](https://developer.apple.com/support/offering-account-deletion-in-your-app/)
- [App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/)
- [Sign in with Apple](https://developer.apple.com/sign-in-with-apple/)

---

## Disclaimer

This tool is **not affiliated with, endorsed by, or associated with Apple Inc.** in any way.

It is a heuristic-based scanner that checks for common rejection patterns based on Apple's publicly available guidelines. It **cannot guarantee App Store approval** — Apple's review process involves human reviewers who may flag issues beyond what automated scanning can detect.

Use this as a pre-submission safety net, not a guarantee.

---

## About

Built by [LogicLine Labs](https://www.logiclinelabs.com) — a software development studio with 9 published apps on the App Store. We built this tool because we got tired of preventable rejections. Now we run it on every app before we submit.

## License

MIT
