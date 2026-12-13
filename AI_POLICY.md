# AI Policy

## For Contributors (Your PRs)

OpenCode is meant for learning by building. Keep these rules in mind:
- **Don't paste raw AI-generated PRs:** Code, Figma designs, wellness articles, and PR explanations should be written and understood by you.
- **Be ready to explain your work:** On **40–50 point** PRs, mentors will do a short Discord call where you explain how your code works before merging.
- **Original assets only:** Logos, icons, and illustrations must be your own work or properly licensed CC0/MIT/CC-BY assets listed in `assets/ATTRIBUTION.md`.

## Inside BloomPath (The Product)

Because BloomPath uses Gemini 1.5 Flash to generate wellness plans, any code touching AI or prompts must follow these rules:
1. **No API keys in the Flutter app:** All LLM calls go through Firebase Cloud Functions.
2. **Wellness only, never medical advice:** Prompts asking for diagnoses, prescriptions, or extreme diets (`< 1200 kcal`) must be refused politely with a suggestion to talk to a doctor.
3. **Never trust raw LLM JSON:** Always validate with Zod / JSON Schema before saving to Firestore or showing anything in the UI.
4. **Always have a fallback:** If the AI API is down or over quota, the app should still fall back cleanly to curated templates and keep existing plans working offline.
