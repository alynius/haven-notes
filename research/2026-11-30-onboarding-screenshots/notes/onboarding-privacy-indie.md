# iPhone first-run onboarding: six private or indie notes apps

Collected 29 Nov 2026 for the Haven Notes onboarding redo. Public sources only. No accounts, sign-ins, installs, trials or purchases.

## How to read these notes

- Tags: [verified] means I read it in the source. [inferred] means my reading of indirect evidence.
- Each claim names a source ID and the source's date. IDs map to URLs in the source list at the end.
- Three of the six apps are open source (Standard Notes, Notesnook, Joplin). For those I read the public GitHub source of the current main branch on 29 Nov 2026. Code shows what the app is built to do. It is not a screen recording, so screen order is partly [inferred].
- App Store pages were read on 29 Nov 2026. They show version dates without a year.
- Apple's reviews RSS feed returned data for all six apps (about 50 recent US reviews each).
- YouTube pages returned only footer text when fetched, so no video titles, dates or transcripts are used.
- screensdesign.com had no showcase page for any of the six (every slug tried returned "App Not Found"). A lazyweb.com search URL returned 404. So there are no gallery screenshots behind these notes.
- Quotes are under 15 words.

## At a glance

| App | Account | Setup before first note | Seeded content | Paywall in first run |
|---|---|---|---|---|
| Standard Notes | Optional, offered from a dismissible card and the account menu | None | None found | None. Feature-gated upgrade modal later. No trial. |
| Notesnook | Optional. "Use offline" on the sign-up screen | 3 intro slides, then sign up or "Use offline" | None found | Full-screen plans page right after sign-up, closable. 14-day trial. |
| Joplin | None | None. Sync and E2EE are manual, later | Yes, a "Welcome!" notebook of 5 notes | None. App is free. Joplin Cloud is paid on the web. |
| UpNote | Optional. "Continue without an account" link | Welcome screen with sign-in choices | None found | Not in first run as far as found. 50-note free limit. |
| NotePlan | No app account. Uses iCloud | Not found | Not found | Subscription needed. No free tier. Exact placement not found. |
| Drafts | None. Uses iCloud | None. Opens to a blank draft | Default action groups | None. Pro prompt only on Pro features. |

---

## 1. Standard Notes (US id 1285392450)

### 1. First launch to first note
- No intro slides or welcome screens exist in the public source. The only "onboarding" item in the repo is a route parameter type, not a screen. [inferred] (SN-TREE, 29 Nov 2026)
- So the app most likely opens straight to the notes list, and the first note is one tap away. [inferred] (SN-TREE, 29 Nov 2026)
- Users without an account see a card titled "Data not backed up". It says sign in or register to sync with end-to-end encryption. It has an "Open Account menu" button and a close (x) button. [verified] (SN4, last changed 2026-07-29)
- The card shows until the user signs in or dismisses it. Dismissal is remembered. [verified] (SN5, 29 Nov 2026)
- A footer button reads "Sign up to sync" for users without an account. Whether this footer shows on iPhone was not confirmed. [verified] for the string, [inferred] for iPhone (SN8, 29 Nov 2026)
- Time to first note: not found.

### 2. Account
- Optional. The help article says it "can be used totally offline without an account". [verified] (SN3, undated, 2026 footer)
- The same sentence appears in the app's Help and feedback pane. [verified] (SN17, 29 Nov 2026)
- The account menu shows "You're offline." It explains that signing in syncs notes and enables end-to-end encryption. It offers "Create free account" and "Sign in". [verified] (SN6, last changed 2026-10-08)
- Account creation has two steps: email and password, then "Confirm password". A "Human verification" captcha step can appear. [verified] (SN7, last changed 2026-09-16)
- Conflict: an older developer reply on the App Store said accounts had become required. It is undated and seen only in a search snippet. The current code and help say no account is needed. [verified] for the snippet (SN-SNIP, undated, older)

### 3. Setup before writing
- None required. [inferred] (SN-TREE, 29 Nov 2026)
- Sync: Standard Notes servers, tied to the account. A server picker under advanced options allows a self-hosted server. [verified] file names (SN-TREE, 29 Nov 2026). Reviewers praise self-hosting. [verified] (SN2, reviews 2026-01-05 and 2026-01-23)
- Encryption with an account: end-to-end, derived from the password. No separate key or recovery key. [verified] (SN7, 2026-09-16)
- Encryption without an account: you must set an Application Passcode in the Security menu. [verified] (SN3, undated)
- Password warning at sign-up, plain words: "If you forget your password, you will permanently lose access to your data." It also says the app "does not have a password reset option". [verified] (SN7, 2026-09-16)

### 4. Seeded content
- None found. No welcome notes in the source. [inferred] (SN-TREE, 29 Nov 2026)
- A "Super" demo note lives inside the upgrade modal, not in the notes list. [verified] file exists, [inferred] use (SN9, 29 Nov 2026)

### 5. Permission prompts
- iOS Info.plist declares camera, Face ID, photo library and microphone. Each string says "optionally used". Location strings say "Not used by application". No tracking (ATT) key. [verified] (SN10, 29 Nov 2026)
- No permission prompt in the first run found. Face ID is asked only when the user turns on a lock. [inferred] (SN10, 29 Nov 2026)
- App Store review prompt fires on the 18th, 45th and 105th launch. [verified] (SN11, 29 Nov 2026)
- Privacy label: "Data Not Collected". [verified] (SN1, captured 29 Nov 2026)

### 6. Paywall
- None in the first run. [inferred] (SN-TREE, SN8, 29 Nov 2026)
- Soft, feature-gated. Tapping a paid feature opens an upgrade prompt. On iOS it goes to the in-app purchase flow. [verified] (SN9, 29 Nov 2026)
- iOS in-app purchase list shows one item: Professional Plan $119.99. [verified] (SN1, captured 29 Nov 2026)
- Web plans: Free $0, Productivity $90 a year, Professional $120 a year. No monthly price shown. [verified] (SN13, undated, 2026 page with a Black Friday 50% banner)
- No trial: "We don't have a trial system at present for our paid features." Refund windows of 14 and 90 days instead. [verified] (SN13, undated)
- Subscription only. No one-time option found. [verified] (SN13, undated)

### 7. Import
- Not in onboarding. [inferred] (SN-TREE, 29 Nov 2026)
- Later, from the account menu "Import" item, with or without an account. [verified] (SN6, 2026-10-08)
- Converters in the source: Evernote, Google Keep, Simplenote, HTML, plain text (covers Markdown files), Super, Aegis. [verified] (SN12, 29 Nov 2026)
- Help articles cover Evernote, Apple Notes and "a bunch of text files". [verified] (SN19, undated)

### 8. Privacy and encryption wording in the first run
- "Data not backed up" [verified] (SN4, 2026-07-29)
- "sync your notes to your other devices with end-to-end encryption" [verified] (SN4, 2026-07-29)
- "You're offline." [verified] (SN6, 2026-10-08)
- "Create free account" [verified] (SN6, 2026-10-08)
- App Store: "End-to-end encrypted notes" and only you can read your notes. [verified] (SN1, captured 29 Nov 2026)

### 9. What users say (dated)
- 2026-01-18, title "Couldn't even sign up". Body only says "Explain this". [verified] (SN2)
- 2025-11-14: "Impossible to even test because the text in the interface is microscopic." [verified] (SN2)
- 2026-05-23, "Terrible Price.": "Will never pay for this". [verified] (SN2)
- 2026-03-13, "Insane Pricing" (about $120 a year). [verified] (SN2)
- 2026-02-24, "Only Yearly Payment Options?" [verified] (SN2)
- 2026-04-16, "Free version is cool". [verified] (SN2)
- 2026-03-12: "keeps all my notes secure". [verified] (SN2)
- 2026-01-23: "best support for self-hosted notes". [verified] (SN2)
- Login failures are common: Lockdown Mode (2026-11-18, 2025-11-30), iPhone 15 stuck at login (2026-03-30), freeze at login (2026-01-21). [verified] (SN2)

### 10. Outside recognition
- Four published security audits: Shackle Labs 2017 (crypto design), Cure53 2019 (full ecosystem pentest), Trail of Bits 2020 (client protocol and encryption), Cure53 2022 (server backend). [verified] (SN14, undated page)
- Privacy Guides recommends it. It notes Standard Notes joined Proton AG on 10 Apr 2024. [verified] (PG, undated, 2019-2026 footer)
- Notesnook's own comparison page concedes: "Standard Notes has been audited. We haven't." [verified] (NN17, written 2026-07-30)
- Freedom of the Press Foundation covers it in its note-taking security guide. [verified] (FPF, updated 2026-06-11)
- No Apple award or Editors' Choice badge on the App Store page. [verified] (SN1, 29 Nov 2026)

### What Haven could copy / avoid
- Copy: open straight to the notes list. No slides, no account wall.
- Copy: a small, dismissible "not backed up" card that names the cost of staying local. Remember the dismissal.
- Copy: the blunt password line at sign-up. Haven's Pro sync could say the same about its key.
- Copy: put Import in the same menu as sync, usable without an account.
- Avoid: making local encryption depend on a setting the user must find. Haven should state plainly what is protected on the device by default.
- Avoid: gating basic formatting. Reviewers call the free tier "plain text" and the price "insane".
- Avoid: a yearly-only, $120 price with no trial. It drives the angriest reviews.

---

## 2. Notesnook: Private notepad (US id 1544027013)

### 1. First launch to first note
- Screen 1: an intro carousel with 3 slides. It auto-advances (10 second delay) and loops. [verified] (NN3, last changed 2026-09-28)
- Slide 1 headings: "Open source." "End to end encrypted." "Private." Body: "Write notes with freedom, no spying, no tracking." [verified] (NN4, 29 Nov 2026)
- Slide 2: "Privacy for everyone", not just the privileged few. Body says it "encrypts all your data before it leaves your device". [verified] (NN4, 29 Nov 2026)
- Slide 3: a user testimonial tweet (@andrewsayer) praising price, encryption and open source. [verified] (NN4, 29 Nov 2026)
- Two buttons under the carousel: "Get started" and "I already have an account". [verified] (NN3, NN4)
- Screen 2 ("Get started"): the sign-up form (email, password, confirm password, Continue). Top right has a "Use offline" button. [verified] (NN5, last changed 2026-08-03; NN6, last changed 2026-09-16)
- "Use offline" opens an "Offline mode" dialog that warns about data loss. Confirming goes to the app. [verified] (NN5, NN4)
- Empty notes list text: "Add your first note". [verified] string (NN4); [inferred] placement
- Sign-up path: "Setting up your account..." then a full-screen plans page (see point 6), then the app. [verified] (NN6, NN7)
- Count: offline path is about 3 steps (carousel, sign-up screen, dialog). Sign-up path is about 4 (carousel, form, setup wait, plans). [inferred] (NN3, NN5, NN6)
- Time to first note: not found.

### 2. Account
- Optional. [verified] (NN5, NN12)
- The skip button was renamed from "Skip" to "Use offline" in Mobile v3.4.9. A new dialog explains the trade-offs of no account. [verified] (NN12, 10 Aug 2026)
- Dialog wording: it will NOT sync and "could result in data loss if you lose access to your device". It asks you to back up regularly. [verified] (NN4, 29 Nov 2026)
- Offline users can get a banner: "You are not logged in" with "Login to encrypt and sync notes". [verified] strings (NN4, NN9); [inferred] when shown
- Sign-up small print also opts users into marketing emails: "You also agree to receive marketing emails from us". [verified] (NN4, 29 Nov 2026)
- Email must be confirmed before sync works: "Please confirm your email to sync notes". [verified] (NN4, NN9)

### 3. Setup before writing
- No sync choice. Sync is Notesnook's own cloud. Custom server URLs are supported, and the plans page is skipped when one is set. [verified] (NN6, 2026-09-16)
- Encryption is not a step. App Store: "End-to-end encryption is always on", you cannot switch it off. [verified] (NN1, captured 29 Nov 2026)
- Recovery key: a banner "Keep your data safe" with "Save your account recovery key". Help string: you need it if you forget your password. [verified] strings (NN4, NN9); [inferred] it appears after sign-in, not during sign-up
- Without the key, recovery means "Clear data & reset account", which wipes notes. [verified] (NN14, undated)
- v3.4.9 made look-alike characters in the recovery key easier to tell apart. [verified] (NN12, 10 Aug 2026)
- Non-technical framing is good on slides and in the dialog. The recovery-key idea is not explained before sign-up. [inferred] (NN4)

### 4. Seeded content
- None found. Empty state only. [inferred] (NN4, NN16)
- The help page "Create your first note" just says start typing and it saves. [verified] (NN16, undated)

### 5. Permission prompts
- Notifications: asked only when the app must show one (a reminder or a pinned quick note). No launch prompt in the code. [verified] code (NN10, 29 Nov 2026); [inferred] no first-run prompt
- Info.plist: camera, Face ID (for App Lock), photo library. Location says "not requested in application". No microphone, no tracking key. [verified] (NN11, 29 Nov 2026)
- Privacy label: usage data and diagnostics, not linked to you. [verified] (NN1)
- A rating prompt exists ("We would love to know what you think!"). Timing not found. [verified] string (NN4)

### 6. Paywall
- Soft, but shown immediately after sign-up as a full-screen "Notesnook Plans" page. It has a close (x). Android back is blocked on this step. [verified] (NN7, 29 Nov 2026)
- Not shown on the "Use offline" path. [inferred] (NN5, NN6)
- Headline: "Ready to take the next step on your private note taking journey?" [verified] (NN4)
- Social proof on the page: Open source, GitHub star count, "Recommended by Privacy Guides", "Featured on". [verified] (NN7, NN4)
- Monthly and yearly toggle, yearly "15% off". [verified] (NN7)
- Trial: 14 days on monthly and yearly paid plans. None on 5-year plans. [verified] (NN13, undated, 2026)
- Trial shown as a short timeline: "Due today", "{n} days free", "Due {date}". [verified] strings (NN8, NN4)
- Trial promises: "Free {n} day trial, cancel any time" and "Apple will remind you before your trial ends". [verified] (NN4)
- FAQ: card needed for the trial, "NOT charged until your free trial ends", and an email before the charge. [verified] (NN4)
- US in-app prices: Essential $1.99 a month or $19.99 a year. Pro $6.99 or $69.99. Believer $8.99 or $89.99. Older "Notesnook Pro" items at $4.49 and $49.99 also listed. [verified] (NN1, captured 29 Nov 2026)
- 5-year plans are a one-time payment: "One time purchase, no auto-renewal". [verified] (NN4, NN13)
- Free plan has no time limit. App Store: "No ads. No trial countdown." [verified] (NN1)
- Free limits include 50 notebooks, 50 tags, 50MB storage a month. App lock is not free. [verified] (NN13)

### 7. Import
- Not in onboarding, and not on iPhone. The Importer is "available in the web and desktop apps only". [verified] (NN15, undated)
- Sources: Evernote, Google Keep, Simplenote, Joplin, Obsidian, UpNote, Markdown, HTML, text and more. Not Apple Notes or Notion. [verified] (NN15, undated)
- Comparison page tells switchers: "Make the account first." [verified] (NN17, 2026-07-30)

### 8. Privacy and encryption wording in the first run
- "Open source." "End to end encrypted." "Private." [verified] (NN4)
- "no spying, no tracking" [verified] (NN4)
- "encrypts all your data before it leaves your device" [verified] (NN4)
- "Use offline" and "Offline mode" [verified] (NN4, NN12)
- App Store: "Your notes are yours." and "Not advertisers, not us." [verified] (NN1)
- Blog footer: "Free to start, no card, no trial running down." [verified] (NN12, 10 Aug 2026). Note this sits beside a trial that needs a card.

### 9. What users say (dated)
- 2026-07-17: "without the learning curve". [verified] (NN2)
- 2026-11-21: found it easier than Standard Notes; "i really do like it a lot". [verified] (NN2)
- 2026-09-27, "Unable to recover password": "Will not let me recover password". [verified] (NN2)
- 2026-01-02: "paywalled previously free features" (checklists). [verified] (NN2)
- 2025-12-15, "Icing out free users": Markdown shortcuts removed from free. [verified] (NN2)
- 2026-02-09, "Sketchy business": "Developer chips away at a user's existing features" (app lock). [verified] (NN2)
- 2026-01-04: "not fond of the promos as a paid subscriber". [verified] (NN2)
- 2026-04-29: login screen sometimes loads endlessly. [verified] (NN2)
- 2025-11-06 and 2025-12-24: migration from Evernote was easy. [verified] (NN2)

### 10. Outside recognition
- Privacy Guides recommends Notesnook. The app shows this on its plans page. [verified] (PG, undated; NN7)
- No security audit. Notesnook says: "We've had none, and it's the fairest criticism anyone makes of us." [verified] (NN17, 2026-07-30)
- Offers a self-check tool called Vericrypt instead. [verified] mention (NN13, undated)
- Freedom of the Press Foundation lists it. [verified] (FPF, updated 2026-06-11)
- No Apple award on the App Store page. [verified] (NN1)

### What Haven could copy / avoid
- Copy: the slide-1 pattern. Three short headings that state the promise in plain words.
- Copy: an explicit "Use offline" choice with one honest sentence about data loss. Haven's version: local is the default, and the sentence says how to back up.
- Copy: the trial timeline ("Due today / 14 days free / Due {date}") and the Apple reminder line. Use it on Haven's Pro sync sheet.
- Copy: social proof that fits privacy buyers (open source, audit or Privacy Guides, if Haven earns them).
- Avoid: making the paywall the first screen after sign-up. Haven has no sign-up in onboarding, so keep Pro out of the first run.
- Avoid: bundling marketing-email consent into sign-up small print.
- Avoid: moving free features behind the paywall later. It is the top complaint.
- Avoid: "Login to encrypt" wording, which implies local notes are not protected.

---

## 3. Joplin (US id 1315599797)

### 1. First launch to first note
- No intro slides or welcome screens in the mobile startup code. [inferred] (JP5, last changed 2026-11-25)
- On first start the app builds a "Welcome!" notebook and selects it. So the user lands inside a notebook of tutorial notes. [verified] (JP4, 29 Nov 2026)
- The sync wizard auto-opens on startup only on the web app. Its default is on only for web, so iPhone users get no sync prompt at launch. [verified] (JP6, JP5)
- First note: tap new note inside the "Welcome!" notebook. New notebooks can end up nested under "Welcome!" per a review. [verified] (JP2, review 2025-05-17)
- Time to first note: not found.

### 2. Account
- None needed. Free and local. [verified] (FPF, updated 2026-06-11; JP1)
- An account only exists if the user picks Joplin Cloud as a sync target. The login screen opens a web page to authorise the app. [verified] (JP8, 29 Nov 2026)
- Login text: "To allow Joplin to synchronise with Joplin Cloud, please login using this URL:" [verified] (JP8)

### 3. Setup before writing
- None at first run. Sync is set later in Configuration, Synchronisation. [verified] (JP3, last changed 2026-06-11)
- Sync targets explained in a welcome note: Joplin Cloud, Dropbox, Nextcloud (full WebDAV URL, and create the folder first), OneDrive, WebDAV. Reviewers also use S3. [verified] (JP3; JP2)
- Sync wizard copy: "Joplin can synchronise your notes using various providers." Joplin Cloud card lists sync, publish and collaborate. Other targets sit under "Other". [verified] (JP7, 29 Nov 2026)
- E2EE is opt-in. It must be configured. [verified] (FPF, 2026-06-11)
- E2EE setup asks for a "Master password". Warning says it "will be the *only* way to decrypt the data". [verified] (JP9, 29 Nov 2026)
- Help says enable E2EE on desktop first, and the password "cannot be recovered". [verified] (JP11, undated)
- For a non-technical user this is hard. One reviewer could not decrypt notes after mixing up keys and the master password. [verified] (JP2, review 2025-10-30)

### 4. Seeded content
- Yes. Five notes in the "Welcome!" notebook on mobile: Welcome to Joplin!, Importing and exporting notes, Synchronising your notes, Tips, and the Privacy Policy. A sixth note exists for web only. [verified] files (JP3); [inferred] web note filtered out on iPhone
- Welcome note teaches the three parts (sidebar, note list, editor), the Rich Text and Markdown editors, and Markdown syntax. [verified] (JP3)
- Sync note teaches each sync target and E2EE. [verified] (JP3)
- Tips note covers web clipper, plugins, attachments, search, alarms, Markdown tips, community and donations. [verified] (JP3)
- Privacy note is a table of every network feature, its default, and whether it can be turned off. [verified] (JP3)
- Users find it cluttered: no option to remove "Welcome!" banner. [verified] (JP2, review 2025-12-13)

### 5. Permission prompts
- Info.plist declares camera, Face ID, location (when in use and always), microphone, photos. [verified] (JP10, 29 Nov 2026)
- "Save geo-location with notes" is on by default. [verified] (JP6)
- On web it is turned off at first start because the prompt appeared "without a clear indicator" of why. [verified] (JP5, 2026-11-25)
- So on iPhone a location prompt likely appears when the first note is created, with no explanation first. [inferred] (JP6, JP10)
- An Android user got the location prompt right after install while reading the tutorial notes. [verified] (JP13, 18 Sep 2025)
- Notifications: used for to-do alarms. When asked: not found.
- No tracking. Privacy label says no data collected. [verified] (JP1)

### 6. Paywall
- None. The app is free with no in-app purchases listed. [verified] (JP1, captured 29 Nov 2026)
- Joplin Cloud is sold on the web: Basic EUR 2.99 a month (EUR 28.69 a year), Pro EUR 5.99, Pro 100GB EUR 9.99, Teams EUR 7.99 per user. [verified] (JP12, undated)
- 14-day free trial, cancel during the trial without charge. Shown as a "Start free trial" button. [verified] (JP12, undated)
- Subscription only. Reviewers say they would pay once for a better UI. [verified] (JP2, reviews 2026-06-10, 2026-04-21)

### 7. Import
- Not in onboarding. The welcome note explains Evernote ENEX import "on desktop". [verified] (JP3)
- iPhone import: not found.

### 8. Privacy and encryption wording in the first run
- "E2EE is a system where only the owner of the data can read it." [verified] (JP3)
- It protects against eavesdroppers, "even the developers of Joplin". [verified] (JP3)
- "do not send any data to any service without your authorisation" [verified] (JP3)
- App Store: "Joplin's end-to-end encryption and open-source code" [verified] (JP1)

### 9. What users say (dated)
- 2025-10-30, "A hot mess": "Joplin is a great idea not yet ready for Prime Time." Encryption setup confused them. [verified] (JP2)
- 2025-12-13: no option to remove "Welcome!" banner. [verified] (JP2)
- 2026-02-24: "the iOS app keeps wiping my sync config." [verified] (JP2)
- 2026-03-16: Dropbox "not being compatible at all for IOS devices". [verified] (JP2)
- 2025-12-09: OneDrive sync needed 2FA turned off. [verified] (JP2)
- 2025-08-23: cannot sync with iCloud. [verified] (JP2)
- 2025-10-09: "comes with an amazing privacy benefit" after the learning curve. [verified] (JP2)
- 2026-05-24, title "Overcomplicated, brain damaging garbage!" [verified] (JP2)
- 2025-09-18 forum: location permission asked "without explanation or prompt". [verified] (JP13)

### 10. Outside recognition
- Zapier lists Joplin as the "best Evernote alternative". [verified] (ZAP, updated Dec 2025)
- Privacy Guides recommends it, noting biometric app lock on iOS since Jan 2023. [verified] (PG, undated)
- No formal published audit. The maintainer said it was informally audited, and later by a government agency, with no major issue. [verified] (JP14, 31 May 2023, older)
- Freedom of the Press Foundation recommends turning off the default location saving. [verified] (FPF, updated 2026-06-11)

### What Haven could copy / avoid
- Copy: a short seeded set of notes that teach by example. Make Haven's welcome note itself a Markdown demo.
- Copy: a privacy note that lists every network call and its default. Haven can do this in two lines because it has none by default.
- Copy: no account and no sync step at first run.
- Avoid: five long notes in a special notebook that users cannot remove cleanly. One or two short notes, deletable like any note.
- Avoid: a system permission prompt with no explanation, and location on by default.
- Avoid: E2EE as a separate, manual step with a "master password" and key jargon. For Haven Pro, encryption should be part of turning sync on.

---

## 4. UpNote (US id 1389634515)

### 1. First launch to first note
- First launch shows a Welcome screen. You can sign in or create an account. A link reads "Continue without an account". [verified] (UP3, undated)
- Sign-in methods: Google, Apple, or email and password. [verified] (UP4, undated)
- Then the note list. New note is the round blue button at bottom centre. [verified] (UP11, undated)
- Number of welcome slides: not found.
- A new user said "the write button is cut off" on first look. [verified] (UP2, review 2026-10-01)
- Time to first note: not found.

### 2. Account
- Optional but recommended at the Welcome screen. [verified] (UP3, undated)
- Reason given: so you can "retrieve your notes in case there is something wrong with your device". [verified] (UP3)
- FAQ: designed to "work reliably without requiring you to sign up". [verified] (UP10, undated)
- Without sign-in, "your notes will remain local to your device". [verified] (UP10)
- Later: Settings, "Sign in to sync notes". [verified] (UP5, undated)
- Email sign-ups must verify email before sync (since 9.22.1). [verified] (UP1, captured 29 Nov 2026; UP4)

### 3. Setup before writing
- No sync choice. Sync is UpNote's own server on Google Firebase. [verified] (UP10, undated)
- Data stored in the US, per the help FAQ. [verified] search snippet only (UP-FAQ, undated)
- No end-to-end encryption: "currently has no plans to support E2EE". [verified] (UP10)
- Firebase encrypts in transit and at rest. [verified] (UP10)
- No passwords or recovery keys beyond the account password. Lock is a Premium feature. First lock asks for a 6-digit passcode. [verified] (UP12, undated)

### 4. Seeded content
- Not found.

### 5. Permission prompts
- Not found in public sources.
- Privacy label: crash data, linked to you. No tracking listed. [verified] (UP1)

### 6. Paywall
- Not in the first run as far as found. [inferred] (UP3, UP6)
- Free plan: up to 50 notes. [verified] (UP6, undated)
- Premium adds unlimited notes, locks, tables and attachments, themes, PDF and Markdown export, and import. [verified] (UP6)
- Upgrade from Settings, Premium. Choose monthly or lifetime. [verified] (UP7, undated)
- US prices: $1.99 a month. Lifetime items listed at $24.99, $29.99, $34.99 and $39.99. [verified] (UP1, captured 29 Nov 2026)
- Reviewers report paying $39.99 to $40 lifetime. [verified] (UP2, reviews 2026-08-15, 2026-10-02)
- Trial: the App Store text mentions a free-trial period, with no length. [verified] (UP1). Length and display: not found.
- Lifetime promise: if UpNote moves to subscription, lifetime users keep existing Premium features. [verified] (UP6)
- After cancelling, you cannot create new notes above 50. [verified] (UP6)

### 7. Import
- Not in onboarding. [inferred] (UP3)
- Import is a Premium feature. [verified] (UP6)
- Import runs on Mac (File, Import) and Windows or Linux (Settings). [verified] (UP8, undated)
- Sources: Evernote, Apple Notes (via a third-party Markdown exporter, on Mac), Bear, Simplenote, Markdown, Google Keep, HTML. Notion via Markdown export. [verified] (UP8, UP9)
- iPhone import: not found.

### 8. Privacy and encryption wording in the first run
- "Continue without an account" [verified] (UP3)
- App Store: notes "stay private and secure" and it "works reliably offline". [verified] (UP1)
- No encryption claim in the first run found.

### 9. What users say (dated)
- 2026-11-26, "No iCloud backup": "Got a new phone and it didn't transfer my notes over." [verified] (UP2)
- 2026-10-01: "the write button is cut off". [verified] (UP2)
- 2026-09-13: "Good design, but weak security!" Wants 2FA and passkeys. [verified] (UP2)
- 2026-08-21: password reset link gave a 404. [verified] (UP2)
- 2026-09-02 and 2026-07-20: sync unreliable. [verified] (UP2)
- 2026-08-24: one-time price praised; "exactly the right balance of simplicity and flexibility". [verified] (UP2)
- Many 2026 reviews are Evernote switchers praising easy ENEX import. [verified] (UP2, e.g. 2026-08-21, 2026-07-23)

### 10. Outside recognition
- Zapier mentions UpNote under "Other note-taking apps to consider". [verified] (ZAP, updated Dec 2025)
- No award on the App Store page. No audit found. [verified] (UP1)

### What Haven could copy / avoid
- Copy: one Welcome screen with a quiet text link to skip. For Haven, flip it: local is the button, sync is the link.
- Copy: the lifetime option and the written promise to lifetime buyers. Reviewers love it.
- Avoid: the silent cost of local-only. A user lost all notes on a new phone. Haven should prompt a backup or export before that can happen.
- Avoid: putting import behind the paywall. Switchers decide in the first hour.
- Avoid: a note cap as the free limit. It turns the paywall into a hostage moment.

---

## 5. NotePlan (US id 1505432629)

### 1. First launch to first note
- The first-run screens are not found in any public source I could read.
- A paywall screen exists. Adapty captured one on 26 Jul 2022. Its place in the flow is not stated. [verified] (NP13, page checked 8 Nov 2026)
- Without an active subscription, the app may "lock up editing notes". [verified] (NP6, 31 Oct 2022, older)
- So a trial or subscription step likely comes before the first editable note. [inferred] (NP5, NP6, NP11)
- The help "Getting Started" guide opens with "Welcome to NotePlan!" and starts from the daily note. It is a web guide, not an in-app screen. [verified] (NP10, updated 13 Jun 2024)
- The only onboarding change in the changelog is for Spaces (team) login, in v3.19.3. [verified] (NP12, 5 Dec 2025)
- Time to first note: not found.

### 2. Account
- No NotePlan account for the core app. Sync uses the user's iCloud. [verified] (NP1, NP7)
- Spaces (formerly Teamspaces) need sign-in with any email. [verified] (NP1 release notes; NP12)
- The privacy label lists email linked to you and used for marketing and analytics. [verified] (NP1). Where email is collected in the first run: not found.

### 3. Setup before writing
- Sync choice: CloudKit (default) or iCloud Drive. [verified] (NP1, NP7, updated 16 Jan 2025)
- Notes are stored locally by default as plain text or Markdown. [verified] (NP7)
- iCloud and iCloud Drive must be on for CloudKit sync. [verified] help article title in search results (NP-SNIP, undated)
- Encryption: not mentioned anywhere I read. "Stored in plaintext". [verified] (NP1, NP11)
- No passwords or recovery keys. [inferred] (NP1)

### 4. Seeded content
- Not found.

### 5. Permission prompts
- Reminders: NotePlan "will ask the first time" you use Reminders sync (needs 3.21.2 or newer). [verified] (NP8, updated 18 Aug 2026)
- Calendars and Reminders can be enabled in iOS Settings. [verified] (NP9, updated 26 Jun 2023)
- Whether onboarding asks for these: not found.
- No tracking listed on the privacy label. [inferred] (NP1)

### 6. Paywall
- Subscription required. No free tier is listed. [verified] (NP11, undated, 2026)
- After cancelling, notes stay in CloudKit and on devices, in "read-only mode". [verified] (NP5, updated 15 Jan 2025)
- Trial: website shows 7 days on annual, 3 days on monthly, and a header "Try Free For 7 Days". [verified] (NP11)
- Help says "1 week for the monthly plan and 2 weeks for the annual plan". Conflicts with the website. [verified] (NP4, updated 21 Mar 2024)
- To start a trial "You first need to sign up for a subscription plan." [verified] (NP4)
- Help advises cancelling at least one day before expiry. No in-app reminder promise found. [verified] (NP4)
- US in-app prices: Personal Monthly $6.99, $11.99, $12.00. Personal Annual $59.99, $99.99, $119.99. Personal Weekly $4.99. Business Class $199.99. [verified] (NP1, captured 29 Nov 2026)
- Website: $12 a month or $99 a year. [verified] (NP11)
- No one-time purchase. Setapp is an alternative route. [verified] (NP-BILL, help category list)

### 7. Import
- Not found.

### 8. Privacy and encryption wording in the first run
- In-app wording: not found.
- App Store: "Your information is private and cannot be accessed." [verified] (NP1)
- App Store: "stored in plaintext so you're never locked in". [verified] (NP1)
- Website: "We don't store your personal information." [verified] (NP11)

### 9. What users say (dated)
- 2026-08-11, "Offline equals no note access": "you can't use this product until you're back online". [verified] (NP2)
- 2026-07-05, "Very difficult to learn": cancelled, refund pending. [verified] (NP2)
- 2026-04-20: "Markdown is a tax you pay for two weeks." [verified] (NP2)
- 2026-03-08: "NotePlan is easy to get started with". [verified] (NP2)
- 2026-10-15: "just enough structure to use it without any learning curve". [verified] (NP2)
- 2026-08-04: subscription price feels too high. [verified] (NP2)
- 2025-10-21: "NotePlan requires some manual setup" and "this will be overwhelming at first". [verified] (NP3)

### 10. Outside recognition
- Zapier lists it under "Other note-taking apps to consider" and says it is not for most people. [verified] (ZAP, updated Dec 2025)
- No award on the App Store page. No audit found. [verified] (NP1)

### What Haven could copy / avoid
- Copy: plain Markdown files and the "never locked in" message. Haven can say the same, truthfully.
- Copy: ask for a system permission only when the feature is first used (Reminders).
- Avoid: a subscription gate before the first note, and read-only after cancel.
- Avoid: a licence check that blocks offline use. Haven is offline-first and should say so in onboarding.
- Avoid: conflicting trial lengths across site, help and store.

---

## 6. Drafts (US id 1236254471)

### 1. First launch to first note
- "When you first launch drafts, it opens ready for you to type". [verified] (DR3, undated)
- So the first note is the first screen. [verified] (DR3)
- In 2020 the first-launch onboarding asked for location and Siri permissions. [verified] (DR8, 26 Feb 2020, older)
- Current onboarding screens: not found.
- Time to first note: about zero. [inferred] (DR3)

### 2. Account
- None. Uses the device's iCloud account. [verified] (DR5, undated)

### 3. Setup before writing
- None. Sync "is enabled automatically" if the device is signed into iCloud. [verified] (DR5)
- If iCloud is unavailable at first launch, sync can end up off. [verified] (DR10, 8 Oct 2021, older)
- Encryption: Apple Advanced Data Protection support since 52.0. Draft content uses end-to-end encrypted fields when the user has ADP on. [verified] (DR6, undated; DR7, 14 May 2026)
- ADP is optional and set on the Apple Account, not in Drafts. Older data needs a migration in Settings, Maintenance. [verified] (DR6)
- No passwords or recovery keys in the app. [inferred] (DR5, DR6)

### 4. Seeded content
- Default action groups are created on first launch. [verified] (DR9, 13 Aug 2020, older)
- A welcome or tutorial draft: not found.

### 5. Permission prompts
- Location and Siri during first-launch onboarding, per the developer in 2020. [verified] (DR8, older)
- Drafts store location if permission is granted. [verified] (DR14, 14 Nov 2019, older)
- Notifications: not found.
- Privacy label: purchases only, not linked to you. [verified] (DR1, captured 29 Nov 2026)

### 6. Paywall
- None in the first run. [inferred] (DR3, DR4)
- Soft and feature-based: Drafts will "prompt offering the Pro subscription when you use features which require it". [verified] (DR4, undated)
- Free: "unlimited ability to create, edit and sync drafts". [verified] (DR4)
- Pro: $1.99 a month or $19.99 a year. The annual plan has a 7-day free trial. [verified] (DR4; DR1)
- Patron: $39.99, no extra features, for support. Billing period not shown. [verified] (DR1; DR4; DR13, 25 Oct 2023)
- Trial users exist: a user asked how to stop a "7 days free Drafts trial". [verified] (DR11, 5 Nov 2025)
- Reminder promise or timeline: not found.

### 7. Import
- Upgraders from Drafts 4 are offered an import on first launch. [verified] search snippet of the migration doc (DR-SNIP, undated, older feature)
- An "Automatic Import" setting exists. [verified] (DR-DOCS, undated)
- Evernote, Apple Notes, Notion import: not found.

### 8. Privacy and encryption wording in the first run
- In-app wording: not found.
- App Store: "Drafts is always free to use". [verified] (DR1)
- ADP docs: keys that "cannot be decrypted by Apple". [verified] (DR6)

### 9. What users say (dated)
- 2026-09-15: "the fastest way to get your thought down". [verified] (DR2)
- 2025-12-13: "Drafts can be as simple as a blank page". [verified] (DR2)
- 2025-10-23: "a master class in how all productivity tools should be designed". [verified] (DR2)
- 2026-10-09: "Takes a while to learn what it can do". [verified] (DR2)
- 2026-09-13: wishes the UI "wasn't so daunting". [verified] (DR2)
- 2025-11-30: "Bizarre little app in how user-unfriendly it is." [verified] (DR2)
- 2025-11-04: "they switched to a subscriptionware model", tired of upgrade nags. [verified] (DR2)
- 2026-02-02: "YOU SPAMMED ME FOR A REVIEW." [verified] (DR2)

### 10. Outside recognition
- MacStories 2025 App of the Year. [verified] (DR12, 17 Dec 2025)
- App Store text cites App of the Day, TIME Best Apps, MacStories Lifetime Achievement and Reader's Choice, and an "APPS WE LOVE" feature. [verified] (DR1)
- A regional Editors' Choice listing appeared in a search result but was not confirmed. Not verified.
- No audit found.

### What Haven could copy / avoid
- Copy: open to a blank, focused editor. This is the fastest first note of the six, and reviewers praise it.
- Copy: free means unlimited create, edit and sync. Pro is extras, asked for only when touched.
- Copy: rely on iCloud with zero setup for the free tier, if Haven offers iCloud.
- Avoid: asking for location and Siri at first launch. Haven needs neither.
- Avoid: repeated upgrade nags and review prompts. Both show up in 1-star reviews.

---

## Sources (with dates)

Dates are publish or update dates where the page gives one. "Undated" means no date on the page. "Captured" or "checked" means the day I read it. GitHub "last changed" is the last commit to that file.

### Shared
- PG: Privacy Guides, Notebooks. https://www.privacyguides.org/en/notebooks/ . Undated (2019-2026 footer). Checked 29 Nov 2026.
- FPF: Freedom of the Press Foundation, note-taking security. https://freedom.press/digisec/blog/note-taking-security/ . Published 22 Jul 2024, updated 11 Jun 2026.
- ZAP: Zapier, best note-taking apps. https://zapier.com/blog/best-note-taking-apps/ . Updated Dec 2025.
- screensdesign.com showcase slugs tried (all "App Not Found"): https://screensdesign.com/showcase/noteplan-to-do-list-notes , https://screensdesign.com/showcase/drafts , https://screensdesign.com/showcase/upnote-notes-diary-journal . Checked 29 Nov 2026.
- lazyweb.com search: https://lazyweb.com/search?q=notes returned 404. Checked 29 Nov 2026.
- YouTube pages tried (only footer text returned): https://www.youtube.com/watch?v=4j9-2O44g3w , https://www.youtube.com/watch?v=tiLeynM3gmI . Checked 29 Nov 2026.

### Standard Notes
- SN1: App Store page. https://apps.apple.com/us/app/id1285392450 . Captured 29 Nov 2026 (v3.203.0, "Nov 3").
- SN2: Reviews RSS. https://itunes.apple.com/us/rss/customerreviews/id=1285392450/sortBy=mostRecent/json . Captured 29 Nov 2026 (50 reviews, 2025-10-25 to 2026-11-18). Older reviews from 2019 to 2024 seen on the App Store page.
- SN3: Help, Can I use Standard Notes totally offline? https://standardnotes.com/help/59/can-i-use-standard-notes-totally-offline . Undated (2026 footer).
- SN4: NoAccountWarningContent.tsx. https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/NoAccountWarning/NoAccountWarningContent.tsx . Last changed 29 Jul 2026.
- SN5: NoAccountWarningController.ts. https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Controllers/NoAccountWarningController.ts . Checked 29 Nov 2026.
- SN6: GeneralAccountMenu.tsx. https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/AccountMenu/GeneralAccountMenu.tsx . Last changed 8 Oct 2026.
- SN7: ConfirmPassword.tsx and CreateAccount.tsx. https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/AccountMenu/ConfirmPassword.tsx . Last changed 16 Sep 2026.
- SN8: Footer UpgradeNow.tsx. https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/Footer/UpgradeNow.tsx . Checked 29 Nov 2026.
- SN9: UpgradePrompt.tsx and PremiumFeaturesModal (incl. SuperDemo). https://github.com/standardnotes/app/tree/main/packages/web/src/javascripts/Components/PremiumFeaturesModal . Checked 29 Nov 2026.
- SN10: iOS Info.plist. https://github.com/standardnotes/app/blob/main/packages/mobile/ios/StandardNotes/Info.plist . Checked 29 Nov 2026.
- SN11: ReviewService.ts. https://github.com/standardnotes/app/blob/main/packages/mobile/src/ReviewService.ts . Checked 29 Nov 2026.
- SN12: Import converters. https://github.com/standardnotes/app/tree/main/packages/ui-services/src/Import . Checked 29 Nov 2026.
- SN13: Plans page. https://standardnotes.com/plans . Undated (2026, Black Friday banner).
- SN14: Help, third-party security audits. https://standardnotes.com/help/2/has-standard-notes-completed-a-third-party-security-audit . Undated. Lists 2017 to 2022 audits.
- SN15: Trail of Bits library entry (seen in search results, not opened). https://trailofbits.com/library/standard-notes/ . 2020 audit.
- SN17: HelpFeedback.tsx. https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/Preferences/Panes/HelpFeedback.tsx . Checked 29 Nov 2026.
- SN19: Help index. https://standardnotes.com/help . Undated.
- SN-TREE: Repo file tree, standardnotes/app main. https://github.com/standardnotes/app . Last repo commit 23 Nov 2026. Checked 29 Nov 2026.
- SN-SNIP: Developer reply on an App Store listing, seen only as a web search snippet ("the reason we require an account now"). Undated, older.

### Notesnook
- NN1: App Store page. https://apps.apple.com/us/app/id1544027013 . Captured 29 Nov 2026 (v3.4.17, "5d ago").
- NN2: Reviews RSS. https://itunes.apple.com/us/rss/customerreviews/id=1544027013/sortBy=mostRecent/json . Captured 29 Nov 2026 (50 reviews, 2025-11-06 to 2026-11-21).
- NN3: Intro screen. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/intro/index.tsx . Last changed 28 Sep 2026.
- NN4: UI strings. https://github.com/streetwriters/notesnook/blob/master/packages/intl/src/strings.ts . Checked 29 Nov 2026 (repo pushed 28 Nov 2026).
- NN5: Auth header with "Use offline". https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/auth/header.tsx . Last changed 3 Aug 2026.
- NN6: Sign-up flow. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/auth/signup.tsx . Last changed 16 Sep 2026.
- NN7: Paywall screen. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/paywall/index.tsx . Checked 29 Nov 2026.
- NN8: Buy-plan sheet. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/sheets/buy-plan/index.tsx . Checked 29 Nov 2026.
- NN9: In-app banner messages. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/services/message.tsx . Checked 29 Nov 2026.
- NN10: Notifications service. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/services/notifications.ts . Checked 29 Nov 2026.
- NN11: iOS Info.plist. https://github.com/streetwriters/notesnook/blob/master/apps/mobile/ios/Notesnook/Info.plist . Checked 29 Nov 2026.
- NN12: Blog, Notesnook Mobile v3.4.9. https://notesnook.com/blog/notesnook-mobile-v3.4.9/ . 10 Aug 2026.
- NN13: Pricing. https://notesnook.com/pricing . Undated (2026). Prices showed in SEK to my fetcher, so USD comes from NN1.
- NN14: Help, recovering your account. https://notesnook.com/help/recovering-your-account . Undated.
- NN15: Help, importing notes. https://notesnook.com/help/importing-notes/ . Undated.
- NN16: Help, create a note. https://notesnook.com/help/create-a-note-in-notesnook . Undated.
- NN17: Notesnook vs Standard Notes. https://notesnook.com/compare/standard-notes . Written 30 Jul 2026.
- NN20: Help index. https://notesnook.com/help/ . Undated.

### Joplin
- JP1: App Store page. https://apps.apple.com/us/app/id1315599797 . Captured 29 Nov 2026 (v13.7.8, "Nov 20").
- JP2: Reviews RSS. https://itunes.apple.com/us/rss/customerreviews/id=1315599797/sortBy=mostRecent/json . Captured 29 Nov 2026 (51 reviews, 2025-01-30 to 2026-11-23).
- JP3: Welcome notes. https://github.com/laurent22/joplin/tree/dev/readme/welcome . Welcome note last changed 11 Jun 2026.
- JP4: WelcomeUtils.ts. https://github.com/laurent22/joplin/blob/dev/packages/lib/WelcomeUtils.ts . Checked 29 Nov 2026.
- JP5: Mobile startup tasks. https://github.com/laurent22/joplin/blob/dev/packages/app-mobile/utils/buildStartupTasks.ts . Last changed 25 Nov 2026.
- JP6: Settings defaults. https://github.com/laurent22/joplin/blob/dev/packages/lib/models/settings/builtInMetadata.ts . Checked 29 Nov 2026.
- JP7: Sync wizard. https://github.com/laurent22/joplin/blob/dev/packages/app-mobile/components/SyncWizard/SyncWizard.tsx . Checked 29 Nov 2026.
- JP8: Joplin Cloud login screen. https://github.com/laurent22/joplin/blob/dev/packages/app-mobile/components/screens/JoplinCloudLoginScreen.tsx . Checked 29 Nov 2026.
- JP9: Encryption config strings. https://github.com/laurent22/joplin/blob/dev/packages/app-mobile/components/screens/encryption-config.tsx and https://github.com/laurent22/joplin/blob/dev/packages/lib/components/EncryptionConfigScreen/utils.ts . Checked 29 Nov 2026.
- JP10: iOS Info.plist. https://github.com/laurent22/joplin/blob/dev/packages/app-mobile/ios/Joplin/Info.plist . Checked 29 Nov 2026.
- JP11: Help, E2EE. https://joplinapp.org/help/apps/sync/e2ee . Undated.
- JP12: Joplin Cloud plans. https://joplinapp.org/plans/ . Undated (EUR prices).
- JP13: Forum, location permission request without explanation (Android 3.4.7). https://discourse.joplinapp.org/t/location-permission-request-without-explanation-or-prompt/47333 . 18 Sep 2025.
- JP14: Forum, Has Joplin been audited? https://discourse.joplinapp.org/t/has-joplin-been-audited/31091 . 31 May 2023 (older).

### UpNote
- UP1: App Store page. https://apps.apple.com/us/app/id1389634515 . Captured 29 Nov 2026 (v9.22.11, "Oct 23").
- UP2: Reviews RSS. https://itunes.apple.com/us/rss/customerreviews/id=1389634515/sortBy=mostRecent/json . Captured 29 Nov 2026 (50 reviews, 2026-03-29 to 2026-11-26).
- UP3: Help, Installation (first-launch Welcome screen). https://help.getupnote.com/get-started/installation . Undated.
- UP4: Help, Create UpNote account. https://help.getupnote.com/get-started/manage-your-account/create-upnote-account . Undated.
- UP5: Help, Sync notes across devices. https://help.getupnote.com/get-started/sync-notes-across-devices . Undated.
- UP6: Help, Premium FAQs. https://help.getupnote.com/resources/upnote-premium/premium-faqs . Undated.
- UP7: Help, Upgrade to Premium. https://help.getupnote.com/resources/upnote-premium/upgrade-to-premium . Undated.
- UP8: Help, Import content to UpNote. https://help.getupnote.com/import-and-export/import-content-to-upnote . Undated.
- UP9: Help, Import from Apple Notes. https://help.getupnote.com/import-and-export/import-content-to-upnote/import-from-apple-notes . Undated.
- UP10: FAQ, support page. https://getupnote.com/support.html . Undated.
- UP11: Help, Create a note. https://help.getupnote.com/get-started/create-a-note . Undated.
- UP12: Help full text (lock passcode, sign-in). https://help.getupnote.com/llms-full.txt . Undated.
- UP-FAQ: Help FAQ seen as a search snippet (US Firebase storage). https://help.getupnote.com/resources/frequently-asked-questions . Undated, not opened.

### NotePlan
- NP1: App Store page. https://apps.apple.com/us/app/id1505432629 . Captured 29 Nov 2026 (v3.22, "Oct 23").
- NP2: Reviews RSS. https://itunes.apple.com/us/rss/customerreviews/id=1505432629/sortBy=mostRecent/json . Captured 29 Nov 2026 (50 reviews, 2025-10-23 to 2026-11-28).
- NP3: App Store reviews page. https://apps.apple.com/us/app/id1505432629?see-all=reviews . Captured 29 Nov 2026 (reviews 2021 to 2025).
- NP4: Help, How to start the trial? https://help.noteplan.co/article/29-how-to-start-the-trial . Updated 21 Mar 2024.
- NP5: Help, what happens to my notes when my subscription is cancelled. https://help.noteplan.co/article/117-what-happen-to-my-notes-and-information-when-my-subscription-cancelled . Updated 15 Jan 2025.
- NP6: Help, TestFlight version not detecting subscription. https://help.noteplan.co/article/135-testflight-version-is-not-detecting-my-subscription . Updated 31 Oct 2022 (older).
- NP7: Help, Where are my notes saved? https://help.noteplan.co/article/31-where-are-my-notes-saved . Updated 16 Jan 2025.
- NP8: Help, Reminder and Task Sync. https://help.noteplan.co/article/282-reminder-task-sync . Updated 18 Aug 2026.
- NP9: Help, Events or Reminders not displayed. https://help.noteplan.co/article/77-events-and-or-reminders-are-not-displayed . Updated 26 Jun 2023.
- NP10: Help, Getting Started with NotePlan. https://help.noteplan.co/article/51-getting-started-with-noteplan . Updated 13 Jun 2024.
- NP11: Pricing. https://noteplan.co/pricing . Undated (2026).
- NP12: Changelog. https://noteplan.co/changelog . Entries to v3.22 (24 Oct 2026). v3.19.3 dated 5 Dec 2025.
- NP13: Adapty paywall library, NotePlan. https://adapty.io/paywall-library/noteplan-to-do-list-notes/ . Paywall captured 26 Jul 2022, page checked by Adapty 8 Nov 2026.
- NP-BILL: Help, Subscription category. https://help.noteplan.co/category/8-billing-subscriptions . Undated.
- NP-SNIP: Help article title on CloudKit needing iCloud Drive, seen in search results. https://help.noteplan.co/article/258-how-to-resolve-the-sync-error-you-need-to-enable-icloud-drive-cloudkit-is-part-of-it . Undated, not opened.

### Drafts
- DR1: App Store page. https://apps.apple.com/us/app/id1236254471 . Captured 29 Nov 2026 (v55.0.1, "1d ago"; v55.0 "Nov 18").
- DR2: Reviews RSS. https://itunes.apple.com/us/rss/customerreviews/id=1236254471/sortBy=mostRecent/json . Captured 29 Nov 2026 (50 reviews, 2025-10-22 to 2026-11-23).
- DR3: Docs, Getting Started. https://docs.getdrafts.com/gettingstarted/ . Undated (2012-2026 footer).
- DR4: Docs, Drafts Pro. https://docs.getdrafts.com/draftspro . Undated.
- DR5: Docs, iCloud Sync. https://docs.getdrafts.com/docs/settings/sync . Undated.
- DR6: Docs, Advanced Data Protection. https://docs.getdrafts.com/docs/settings/adp . Undated.
- DR7: Forum, Drafts 52 is out (ADP support). https://forums.getdrafts.com/t/drafts-52-is-out-advanced-data-protection-support-and-more/16752 . 14 May 2026.
- DR8: Forum, Just downloaded app, no actions? https://forums.getdrafts.com/t/just-downloaded-app-no-actions/6805 . 26 Feb 2020 (older).
- DR9: Forum, Two copies of Action Groups? https://forums.getdrafts.com/t/two-copies-of-action-groups/8153 . 13 Aug 2020 (older).
- DR10: Forum, Syncing Issues Phone/Mac. https://forums.getdrafts.com/t/syncing-issues-phone-mac/11336 . 8 Oct 2021 (older).
- DR11: Forum, Want to stop draft pro trial. https://forums.getdrafts.com/t/want-to-stop-draft-pro-trial/16355 . 5 Nov 2025.
- DR12: Forum, Drafts named MacStories 2025 App of the Year. https://forums.getdrafts.com/t/drafts-named-macstories-2025-app-of-the-year/16435 . 17 Dec 2025.
- DR13: Forum, Drafts Pro Patron Subscription. https://forums.getdrafts.com/t/drafts-pro-patron-subscription/14629 . 25 Oct 2023 (older).
- DR14: Forum, Saving location to file. https://forums.getdrafts.com/t/saving-location-to-file/5914 . 14 Nov 2019 (older).
- DR-DOCS: Docs index (Automatic Import, Migrating from Drafts 4). https://docs.getdrafts.com/ . Undated.
- DR-SNIP: Docs, Migrating from Drafts 4, seen as a search snippet. https://docs.getdrafts.com/docs/gettingstarted/migration.html . Undated, not opened.
