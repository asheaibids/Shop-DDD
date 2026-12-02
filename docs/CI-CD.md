# CI/CD setup for ShopDDD

```
feature branch ──push──▶ Pull Request ──▶ CI: SwiftLint + Unit tests ──▶ ✅ required checks
                                                                          │
                                   Ruleset on main blocks merge until ✅ ─┘
merge to main ──▶ CI runs again on main
tag v1.0.0   ──▶ Release workflow ──▶ (approval) ──▶ Fastlane ──▶ TestFlight
```

| File | Purpose |
|---|---|
| `.github/workflows/ci.yml` | Lint (Linux) + build & unit tests (macOS) on every PR and push to `main` |
| `.github/workflows/release.yml` | Build + upload to TestFlight (manual or on `v*` tags) |
| `.github/rulesets/main-protection.json` | Server-side rules for `main`, importable into GitHub |
| `.swiftlint.yml` | Lint rules, including an architecture rule (no SwiftUI in Domain/Application/Infrastructure) |
| `fastlane/Fastfile`, `Gemfile` | Release automation |
| `.gitignore` | Keeps build output and signing secrets out of git |

---

## Phase 1: Put the project on GitHub

1. Unzip the project, for example into `~/Documents/ios/ShopDDD`.
2. In Terminal:
   ```bash
   cd ~/Documents/ios/ShopDDD
   git init -b main
   git add .
   git commit -m "Initial commit: ShopDDD with CI"
   ```
3. Create an **empty** repo on GitHub named `ShopDDD`, with no README or .gitignore. Then:
   ```bash
   git remote add origin https://github.com/<your-user>/ShopDDD.git
   git push -u origin main
   ```
   With the GitHub CLI you can do this in one line instead: `gh repo create ShopDDD --private --source . --push`

## Phase 2: Watch CI run

4. On GitHub, open the **Actions** tab. The **CI** workflow starts automatically because of the push to `main`.
5. Wait for both jobs to finish: **SwiftLint** (about 1 minute) and **Unit tests** (about 5–10 minutes on macOS).
6. Open the run to see the test results, the code coverage summary, and the `TestResults` artifact.
   - If **Unit tests** fails, open the log and fix the problem before you continue. The required checks must have run at least once before GitHub lets you select them.

## Phase 3: Add the GitHub rules (server side)

Rulesets work on public repos with any plan. Private repos need GitHub Pro, Team or Enterprise. On a free plan, make the repo public or use classic branch protection (Settings → Branches).

**Option A: import the JSON**
7. Go to **Settings → Rules → Rulesets → New ruleset → Import a ruleset**.
8. Select `.github/rulesets/main-protection.json` and click **Create**.

**Option B: GitHub CLI**
```bash
gh api repos/<your-user>/ShopDDD/rulesets --method POST --input .github/rulesets/main-protection.json
```

**Option C: by hand.** Create a ruleset targeting the default branch with:
- Restrict deletions ✓
- Block force pushes ✓
- Require a pull request before merging ✓ (required approvals: 0 if you work alone, 1+ for a team)
- Require status checks to pass ✓, with *Require branches to be up to date* ✓, and add the checks **SwiftLint** and **Unit tests**

> Why 0 approvals? GitHub doesn't let you approve your own PR, so as a solo developer 1 approval would block you. Raise it when a team joins.

## Phase 4: Prove that the rules work

9. Create a branch that breaks a business rule:
   ```bash
   git checkout -b demo/break-minimum
   ```
   In `ShopDDD/Ordering/Domain/Order.swift`, change `minimumSubtotal: Decimal = 10` to `5`.
   ```bash
   git commit -am "Lower minimum order to 5"
   git push -u origin demo/break-minimum
   ```
10. Open a Pull Request. CI runs, and `ordersBelowTheMinimumCannotBePlaced` **fails**.
11. The PR shows **"Merging is blocked"**: the required check *Unit tests* failed.
12. Also try `git push origin main` directly. GitHub rejects it because changes must go through a pull request.
13. Revert the change and push again. The checks turn green and the merge button unlocks.

## Phase 5 (optional): Automatic TestFlight builds

This requires a paid **Apple Developer account**.

14. **Bundle ID:** register your own (e.g. `com.yourname.ShopDDD`) in the Apple Developer portal, and create the app in App Store Connect.
15. **App Store Connect API key:** App Store Connect → Users and Access → Integrations → **Keys** → generate a key with the *App Manager* role. Note the Key ID and Issuer ID, and download the `.p8` file (never commit it).
16. **Signing with fastlane match:** create an empty **private** repo (e.g. `ios-certificates`), then run locally:
    ```bash
    bundle install                 # creates Gemfile.lock: commit it
    bundle exec fastlane match init      # choose "git", paste the certificates repo URL
    bundle exec fastlane match appstore --app_identifier com.yourname.ShopDDD
    ```
    Choose a passphrase when asked. That's your `MATCH_PASSWORD`.
17. **Add the secrets** (repo → Settings → Secrets and variables → Actions):

    | Name | Type | Value |
    |---|---|---|
    | `APP_IDENTIFIER` | Variable | `com.yourname.ShopDDD` |
    | `TEAM_ID` | Secret | Your 10-character Apple Team ID |
    | `ASC_KEY_ID` | Secret | Key ID from step 15 |
    | `ASC_ISSUER_ID` | Secret | Issuer ID from step 15 |
    | `ASC_KEY_CONTENT` | Secret | `base64 -i AuthKey_XXXX.p8 \| pbcopy`, then paste |
    | `MATCH_GIT_URL` | Secret | `https://github.com/<you>/ios-certificates.git` |
    | `MATCH_PASSWORD` | Secret | Passphrase from step 16 |
    | `MATCH_GIT_BASIC_AUTHORIZATION` | Secret | `echo -n "<user>:<personal-access-token>" \| base64` (token with read access to the certificates repo) |

18. **Approval gate:** Settings → Environments → **New environment** `production` → add yourself under *Required reviewers*.
19. **Release:** push a tag or run it manually:
    ```bash
    git tag v1.0.0 && git push origin v1.0.0
    ```
    Approve the deployment in the Actions tab. The build then appears in TestFlight a few minutes later.

---

## Local commands

```bash
# Same tests as CI
xcodebuild test -project ShopDDD.xcodeproj -scheme ShopDDD \
  -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO

# Lint (brew install swiftlint)
swiftlint lint

# Optional: a client-side pre-push hook (developers can skip it, so the server rules stay the real gate)
printf '#!/bin/sh\nswiftlint lint --strict --quiet\n' > .git/hooks/pre-push && chmod +x .git/hooks/pre-push
```

## Troubleshooting
- **"Unable to find a destination"**: the CI picks a simulator automatically. Locally, change `iPhone 16` to a simulator you have (`xcrun simctl list devices available`).
- **The required checks don't appear in the ruleset picker**: the workflow must have run at least once (Phase 2).
- **SwiftLint errors about SwiftUI**: the custom rule blocks `import SwiftUI` in Domain, Application and Infrastructure. Move the code to Presentation.
- **Slow or expensive macOS minutes**: lint already runs on Linux. For more savings, run tests only on pull requests, or use a self-hosted Mac runner.
