---
name: appstore-review-checker
description: >
  Analyzes iOS/macOS app source code against Apple's App Store Review Guidelines and generates a
  comprehensive compliance report with automated checks + manual developer checklist. Use this skill
  whenever the user mentions: "App Store review", "Apple guidelines", "App Store compliance",
  "Apple rejection", "pre-submission check", "will Apple reject", "App Store checklist", "review
  audit", "submission readiness", "guideline compliance", or anything related to preparing an iOS app
  for App Store submission. Also trigger when analyzing any Xcode project, Swift/SwiftUI codebase,
  or iOS app and the user asks about compliance, readiness, or potential rejection reasons. Even if
  the user just says "check my app" or "review my code" in the context of an iOS project, use this
  skill. This skill is essential before any App Store submission.
---

# App Store Review Checker

Perform a deep compliance audit of an iOS/macOS app against Apple's App Store Review Guidelines.

## Workflow

### Step 1 — Run the full scan

Run the scan script with ONE Bash call. Replace `$PROJECT_DIR` with the actual project path:

```bash
bash ~/.claude/skills/appstore-review-checker/scan.sh "$PROJECT_DIR"
```

### Step 2 — Analyze results and generate report

After the scan completes, analyze all output and generate the report using the format below.
Use `references/all-checks.md` for detailed criteria if needed.

### Interpretation guide

**Feature Detection:** `HAS_*` with file path = present. Blank = absent — skip related checks.
**Safety (1.x):** "adult" in medical context is fine. Only flag genuinely objectionable content.
**Performance (2.x):** Beta/test labels outside `#if DEBUG` = FAIL. Force try = WARNING.
**Business (3.x):** Missing manage-subscriptions = FAIL. Missing restore purchases = FAIL.
Missing EULA/Terms = FAIL. Top rejection reasons.
**Design (4.x):** Views < 3 = WARNING. Third-party login without SIWA = FAIL.
**Legal (5.x):** No privacy policy = FAIL. No privacy manifest = WARNING. AI without disclosure
= WARNING. Tracking without ATT = FAIL.
**Permissions:** API count > 0 but no matching NS*UsageDescription = FAIL.
**Entitlements:** DECLARED > 0 + CODE_USAGE = 0 = unused (FAIL). CODE > 0 + DECLARED = 0 = missing (FAIL).

### ASC Field Reference (use to populate "Fix in ASC" lines — do not print this table)

| Issue | ASC Location |
|-------|-------------|
| Privacy policy URL | **ASC > App Information > App Privacy Policy URL** |
| Privacy labels | **ASC > App Privacy > Manage** |
| Support URL | **ASC > App Information > Support URL** |
| EULA/Terms | **ASC > App Information > License Agreement** |
| Age rating | **ASC > [Version] > Age Rating** |
| Category | **ASC > App Information > Category** |
| Demo account | **ASC > [Version] > App Review Information > Sign-in Information** |
| Review notes | **ASC > [Version] > App Review Information > Notes** |
| Screenshots | **ASC > [Version] > [Platform] > App Previews and Screenshots** |
| Contact info | **ASC > [Version] > App Review Information > Contact Information** |
| Export compliance | **ASC > [Version] > General > Export Compliance** or `ITSAppUsesNonExemptEncryption` in Info.plist |
| Missing entitlement | **Xcode > Target > Signing & Capabilities > + Capability** |
| Unused entitlement | **Xcode > Target > Signing & Capabilities** (remove it) |
| Missing purpose string | Add `NS*UsageDescription` to **Info.plist** |
| Account deletion | Implement in app, declare in **ASC > App Privacy > Data Linked to You** |
| Subscription terms | In-app paywall AND **ASC > [Version] > Subscription Groups** |

### Report format

```markdown
# App Store Review Compliance Report

**App:** {project name}  **Date:** {scan date}  **Score:** {passed}/{total applicable} ({percentage}%)

## Summary

| Status | Count |
|--------|-------|
| ❌ Blockers | {n} |
| ⚠️ Warnings | {n} |
| ✅ Passed | {n} |

{Do NOT show N/A checks — exclude entirely from report and score.}

{blockers > 0:} > **🚫 NOT READY** — fix {n} blocker(s) before submitting.
{blockers == 0, warnings > 0:} > **⚡ CONDITIONALLY READY** — review {n} warning(s).
{all clear:} > **✅ READY FOR SUBMISSION** — complete the manual checklist below.

## ❌ Blockers (must fix)

### B{n}. {Check name} — Guideline {number}
**Found:** `{file}:{line}` — {description}
**Risk:** {why Apple rejects this}
**Code fix:** {exact fix}
**📍 Fix in ASC:** {path from table above, or "N/A — code only"}

## ⚠️ Warnings (review before submitting)

| # | Check | Guideline | Found | Suggested fix |
|---|-------|-----------|-------|---------------|
| W1 | {name} | {n.n.n} | `{file}:{line}` — {what} | {fix + ASC path} |

## ✅ Passed
**Safety:** {list} | **Performance:** {list} | **Business:** {list}
**Design:** {list} | **Legal:** {list}
**Entitlements:** {list} | **Purpose Strings:** {list}

## 🔐 Entitlements & Permissions Matrix
{Only if findings exist}
| Capability | Entitlement | Code API | Purpose String | Status |
|-----------|-------------|----------|---------------|--------|

## 📋 Manual Checklist
{ONLY items that apply. Skip sections if feature not detected. CRITICAL first.}

### Pre-Submission
- [ ] ⚠️ {CRITICAL items from blockers/warnings}

### App Store Connect Metadata
- [ ] Screenshots match current build (2.3.1)
- [ ] App description accurate (2.3)
- [ ] Keywords relevant (2.3.7)
- [ ] Category correct (2.3.8)
- [ ] Age rating accurate (2.3.6)

### Review Preparation
- [ ] Demo account in Review Notes if login required (2.1)
- [ ] Backend services live during review (2.1)
- [ ] Non-obvious features explained in Review Notes (2.1)

### Business & Payments {skip if no IAP}
- [ ] Subscription terms visible BEFORE purchase (3.1.2)
- [ ] EULA + Privacy Policy in App Store description (3.1.2)
- [ ] Free trial messaging unambiguous (3.1.2)

### Privacy & Data
- [ ] Privacy Policy URL works in ASC AND in-app (5.1.1)
- [ ] Privacy labels in ASC match actual behavior (5.1.1)

### Account & Identity {skip if no auth}
- [ ] Account deletion easy to find (5.1.1v)
- [ ] Sign in with Apple equally prominent (4.8)

### Design & UX
- [ ] iPad UI adapted (2.4.1)
- [ ] Dark Mode works (4.0)

### Legal
- [ ] Export compliance answered (5.0)
- [ ] Support URL valid (2.1)
- [ ] Contact info in ASC (2.1)
- [ ] GDPR/regional compliance (5.1)

> ⚙️ Heuristic-based — cannot guarantee Apple approval.
> 📚 [Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Account Deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app/) · [Privacy](https://developer.apple.com/app-store/app-privacy-details/) · [SIWA](https://developer.apple.com/sign-in-with-apple/) · [HIG](https://developer.apple.com/design/human-interface-guidelines/)
```

### Presentation rules
1. Blockers get full cards with code fix + ASC path.
2. Warnings in a compact table.
3. Passed checks compressed — one line per section.
4. Manual Checklist filtered — only relevant features. CRITICAL first.
5. Never print raw grep output. Synthesize into human-readable text.
6. File refs use `FileName.swift:42` (filename only).
7. Keep report under 200 lines.
