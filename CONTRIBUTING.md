# Contributing to BloomPath (OpenCode '26)

Thanks for jumping into **BloomPath**! Here is everything you need to know about claiming issues, submitting PRs, and getting your points counted during OpenCode '26 (**13 Dec 2026 – 17 Jan 2027**).

---

## How issues work

- **Open-for-all:** No need to claim. Fork, build, and open a PR. Every valid, unique PR gets the points.
- **First-come:** Comment `/claim <word>` on the issue (we share the secret word on the OpenCode Discord). Wait for a mentor to assign you before starting.
  - You get **48 hours** after assignment to open a PR (or share real progress on the issue thread). Otherwise it gets unassigned so someone else can take it.
  - You can hold **only 1** First-come issue in this repo at a time.
- **Competitive:** No claim needed. Anyone can submit before **Saturday 11:59 PM** of the week the issue was released. The best PR wins the points and gets merged.

> For **40–50 point** PRs, a mentor will hop on a quick Discord call with you so you can walk through your code before we merge it.

---

## Making a contribution (step by step)

1. **Fork** `opencodeiiita/bloompath` and clone your fork:
   ```bash
   git clone https://github.com/<your-username>/bloompath.git
   cd bloompath
   ```
2. **Create a new branch** for your issue:
   ```bash
   git checkout -b 6-splash-and-taskcard
   ```
3. **Keep your changes scoped.** Only touch files listed under `Where to work` for your issue. Don't reformat unrelated files or edit `main.dart` / shared models unless your issue asks for it.
4. **Test in Chrome before pushing** (see [INSTALLATION.md](INSTALLATION.md)):
   ```bash
   cd apps/mobile
   flutter run -d chrome --dart-define=USE_MOCK_AI=true   # check at 390x844 in DevTools
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
5. **Commit and push:**
   ```bash
   git add .
   git commit -m "feat: add splash screen and TaskCard widget"
   git push origin 6-splash-and-taskcard
   ```
6. **Open your PR to `main`:**
   - Put `Issue: #<number>` on the **very first line** of your PR description (for example `Issue: #6`), otherwise the OpenCode bot won't count your points.
   - Write a short explanation of what you changed in your own words.
   - Attach **screenshots or a short GIF** (at `390x844` mobile width in Chrome) for any UI change.

---

## If a mentor asks for changes

Push new commits to the **same branch** — please don't close your PR and open a fresh one.

If your branch falls behind `main` and has conflicts:
```bash
git remote add upstream https://github.com/opencodeiiita/bloompath.git   # only once
git fetch upstream
git rebase upstream/main
git push --force-with-lease
```

Got questions? Ask in **`#bloompath`** on the OpenCode Discord rather than DMing mentors.
