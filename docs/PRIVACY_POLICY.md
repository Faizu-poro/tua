# Tua Privacy Policy (Draft — Have Reviewed by Qualified Counsel Before Store Launch)

**Effective Date:** December 4, 2026  
**App Name:** Tua  
**Minimum Age:** 18+

## 1. The Short Version
**Your thoughts never leave your phone.** Tua is a local-first private journal, opt-in cycle tracker, and on-device emotional companion. We do not operate user accounts, cloud journal databases, ad networks, or third-party behavioral analytics SDKs.

## 2. Information Stored on Your Device
All personal content you create in Tua—including journal text, custom mood blobs, context tags, voice notes, photos, cycle logs, and buddy chat history—is stored **exclusively on your device** in an encrypted SQLite database (SQLCipher), with the encryption key protected by your device's hardware-backed Keychain (iOS) or Keystore (Android).

We cannot read, access, reset, or recover your encrypted data.

## 3. On-Device AI (Gemma 3 1B)
- Tua's Buddy runs **on your device** (Gemma 3 1B int4).
- Your journal entries and chats are **never** sent to external AI servers or used to train any model.
- Safety/crisis keyword detection also runs strictly on your device and is never logged off-device.

## 4. Network Requests (Minimal & Anonymous)
Tua only makes network requests when strictly necessary:
1. **One-time model download:** Downloading the on-device AI model file during initial setup.
2. **Curated Explore articles (optional):** Fetching general wellness summaries by generic topic only (e.g., `"luteal phase gentle movement"`). No dates, cycle history, names, device IDs, or IP logs are attached or retained.

## 5. Backups & Data Loss
- If you export an encrypted `.tua` backup file, you are responsible for storing that file and remembering its passphrase.
- If you forget both your PIN and your Recovery Key, your data cannot be recovered.
- You can permanently wipe all local data at any time via **Settings → Delete All Local Data** or by uninstalling the app.

## 6. Children's Privacy (18+ Only)
Tua is intended strictly for adults aged **18 and older**. We do not knowingly collect or process data from anyone under 18.

## 7. Contact
For privacy questions: `[Insert Support Email]`
