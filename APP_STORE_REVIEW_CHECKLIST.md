# App Store review checklist — Expense Guardian

Use this before submitting to reduce the chance of rejection.

---

## Done in the project

- **Export compliance** — `ITSAppUsesNonExemptEncryption = NO` is set (app only uses standard iOS encryption). No extra export paperwork.
- **No `print()` in production** — Notification permission error path no longer logs to console.
- **Category** — Finance (`public.app-category.finance`).
- **Display name** — "Expense Guardian" set in the target.
- **Notifications** — Permission requested in context (reminder sheet), not at launch.

---

## You must do in App Store Connect / outside Xcode

### 1. Privacy (required for apps that handle user data)

- **Privacy Policy URL** — Add a valid URL in App Store Connect (App Information → Privacy Policy URL).  
  Expense Guardian stores expense data on device only (SwiftData). You still need a short policy stating that data stays on the device, is not collected by you, and is not shared with third parties. Host the page (e.g. GitHub Pages, your site, or a privacy policy generator).
- **App Privacy (Nutrition Labels)** — In App Store Connect, complete “App Privacy”. For Expense Guardian: no data collected that is linked to the user or used for tracking; local storage only. Answer “No” for data collection/tracking unless you add analytics or other services later.

### 2. Export compliance (in App Store Connect)

- When uploading the build, if asked about encryption, choose that the app **does not use non-exempt encryption** (matches the Info setting above). You may need to answer the annual self-classification question once per year.

### 3. Metadata and listing

- **Description** — Clear, accurate description of features (expense list, add/edit/delete, repeat expenses, charts, daily reminder). No “coming soon” or placeholder features.
- **Keywords** — Relevant terms (e.g. expense, budget, tracker, finance). No competitor names or misleading terms.
- **Screenshots** — Required sizes for each device class you support. Show real UI; no placeholder text or fake data that could look like a mockup.
- **Age rating** — Complete the questionnaire. A simple expense tracker with no social/content typically gets a low rating (e.g. 4+). Answer honestly.

### 4. Functionality and stability

- **Test on a real device** — Full flow: add, edit, delete, repeat expenses, charts, reminder. Test with notifications allowed and denied.
- **No crashes** — Run in Release; fix any crashes or obvious freezes.
- **No test/placeholder content** — Remove or gate any debug/test data or screens before release.

### 5. Permissions and behavior

- **Notifications** — You request permission only when the user sets a reminder (contextual). If the user denies, the app should still work; reminder simply won’t be set. No need for a custom usage description in Info.plist for local notifications.

### 6. Guidelines to keep in mind

- **2.1 App completeness** — All features in the description must work; no broken links or “coming soon”.
- **4.2 Minimum functionality** — App provides clear value (expense tracking + charts + reminder).
- **5.1.1 Data collection** — Privacy Policy URL and App Privacy form cover this if you state data is only stored on device.
- **2.3.8 Metadata** — No misleading claims; description and screenshots must match the app.

---

## Quick pre-submit test

1. Archive and validate (Product → Archive → Validate App).
2. Test the build installed from the archive (or TestFlight) on a device.
3. Confirm: add/edit/delete expense, repeat expense, charts, set reminder, deny notification and confirm app still works.
4. In App Store Connect: Privacy Policy URL set, App Privacy completed, export compliance answered, screenshots and description filled.

Once these are done, your app is in good shape for Apple review.
