# Security Policy

## Reporting Bugs & Vulnerabilities

If you spot a security issue (like a leaked key, broken Firestore rule, or prompt-injection bypass in a live deployment), please **don't** post exploit steps publicly. Message a **`#bloompath`** maintainer on the OpenCode Discord or use GitHub's private security advisory tab.

## Rules for Contributors

1. **Never commit secrets:** Keep `.env`, `.secret.local`, `GEMINI_API_KEY`, `.jks` keystores, `key.properties`, and production Firebase config files out of Git.
2. **Test attacks locally only:** When testing security/fuzzing checks, only test against your own local Firebase Emulator—never against shared staging or external endpoints.
3. **Keep safety checks intact:** Don't disable or weaken `safetyGuard` or medical disclaimers when editing AI or onboarding flows.
