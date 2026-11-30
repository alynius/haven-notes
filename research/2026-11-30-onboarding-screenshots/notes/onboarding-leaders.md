# iPhone first-run onboarding: five notes apps

Research notes for the Haven Notes onboarding redo. Collected 29 Nov 2026 from public sources only. No accounts made, no apps installed, no trials started, no videos downloaded.

## How to read these notes

- Each claim has a tag. [verified] means I read it in the source. [inferred] means it is my reading of indirect evidence.
- Each claim cites a source ID and that source's date, like (B4, 2024-12-16). The full URL list is at the end.
- "Captured" means the page has no date of its own, so the date is the day I read it (2026-11-29).
- "not found" means I looked and found nothing public.
- App Store version history was read from the data embedded in each App Store page. The visible text on those pages lines up badly, so I used the embedded data, where each note sits next to its own version number and date.

## What I could not use

- Apple's review RSS feeds were not empty. Each returned 50 recent reviews. Date ranges are listed per app.
- YouTube: I read titles, dates, descriptions and chapters. Transcripts were not readable as text. The caption endpoint returned empty files.
- Reddit: blocked to my tools (403 and a search-tool block). No Reddit quotes below.
- lazyweb.com: Craft and Bear pages exist, but the content sits behind an account. Obsidian, Simplenote and Apple Notes pages return "Not found". Not used. The Craft and Bear pages also carry a copy-paste prompt telling an AI agent to fetch a sign-in file and follow it. I ignored it.
- screensdesign.com: only Bear and Craft are listed (checked the sitemap). I used public alt text and chapter names only.
- Apple Community: the site was down for maintenance on 29 Nov 2026, so one thread is known only from a search snippet.

---

## 1. Apple Notes (id 1110145109)

Context: built into iOS. Current App Store version 2.12, released 2026-10-26 (A2). iOS 27 is current (A5, A11).

1. **Screens from first launch to first note.**
   - No account, setup or intro slides inside the app were found in a 2025 to 2026 source. Apple's own "Get started" page goes straight to "Tap [new note], then enter your text." [verified] (A5, captured 2026-11-29).
   - Notes sometimes shows a one-screen "What's New" sheet. An Apple Community thread on iPadOS 26.4 says Notes showed the "What's New" dialog on every open after the update. [inferred, search snippet only, page could not load] (A14, about spring 2026).
   - An older iPhone report describes a first-launch dialog with a yellow "Continue" button. [verified] (A13, 2020-08-05, old source).
   - Time: about zero. You tap the compose button and type. [inferred] (A5, captured 2026-11-29).
2. **Account.** None inside the app. Notes uses the Apple Account already signed in on the iPhone. iCloud notes appear on devices "signed in to your Apple Account". [verified] (A4, captured 2026-11-29). If iCloud Notes is off, an optional "On My iPhone" account keeps notes only on the device, turned on in Settings > Apps > Notes. [verified] (A4, captured 2026-11-29).
3. **Setup before writing.** None in the app. iCloud sync is a system setting: Settings > [your name] > iCloud > See All > Notes. [verified] (A4, captured 2026-11-29; A9, captured 2026-11-29).
4. **Seeded content.** not found. No welcome or tutorial note is described in any source.
5. **Permission prompts.** No first-run prompts found. Camera, microphone and similar prompts appear only when you scan, record or add photos. [inferred] (A1, captured 2026-11-29, features list). The App Store privacy label lists no "Data Used to Track You", so no tracking (ATT) prompt is expected. [inferred] (A1, captured 2026-11-29).
6. **Paywall.** None. The app is free with no in-app purchases listed. [verified] (A1, captured 2026-11-29). An iCloud storage upsell is possible but not found in a Notes source.
7. **Import.** Not offered in a first run. Since iOS 26 you can import a Markdown file by opening it, tapping Share, choosing Notes, then Import, into an "Imported Notes" folder. Headings, links, lists, bold and italic survive. [verified] (A10, 2025-09-03). iOS 27 adds Markdown copy and paste. [verified] (A11, 2026-06-17).
8. **Privacy or encryption message in the first run.** not found. Background facts: under standard iCloud protection, Notes is not end-to-end encrypted. With Advanced Data Protection it is. [verified] (A8, 2026-01-05). Locked notes use the device passcode or a separate Notes password, set in Settings or the first time you lock a note. [verified] (A7, 2025-12-11).
9. **What users say about the first run.**
   - "it doesn't require a tutorial to start using it." App Store review, 5 stars. [verified] (A3, 2026-11-25).
   - "Everything syncs easily and ... just works." [verified] (A15, updated December 2025).
   - Recent negative reviews are about iOS 27 bugs (search, tables), not the first run. [verified] (A3, 2026-11-24).
10. **Recognition.** not found. As a built-in Apple app it does not appear in Apple Design Award or App Store Award lists I checked.

**What Haven could copy / avoid**
- Copy: zero screens between launch and the first keystroke. Apple's own help page treats "tap, then type" as the whole getting-started story.
- Copy: an explicit "on this device only" storage choice, named plainly ("On My iPhone").
- Copy: Markdown import through the share sheet, landing in a clearly named "Imported" folder.
- Avoid: a "What's New" sheet that can get stuck or cover the keyboard. Two separate reports (2020 and 2026) show it blocking people.
- Avoid: hiding the privacy story. Apple Notes is only end-to-end encrypted if the user turns on Advanced Data Protection, and the app never says so in the first run. Haven can say it on day one.

---

## 2. Obsidian (id 1557175442)

Context: current App Store version 1.15.1, released 2026-11-12 (O2). Mobile onboarding was rebuilt in January 2025 and reworked several times since. Sources from before 2025 describe a different flow and are left out.

1. **Screens from first launch to first note.**
   - January 2025: "We've added a new experience when you first install the app." A guided flow to create a vault and choose sync. [verified] (O4 early access, 2025-01-07; O5 public, 2025-01-30; O1 version 1.8.3, 2025-01-30).
   - April 2025: the flow was changed "to make it more clear that Sync is optional" and to jump "directly into vault creation". [verified] (O6, 2025-04-10; O1 version 1.8.10, 2025-04-22).
   - What users saw in 2025 to 2026, in their own words:
     - September 2025: the first iPhone screen showed "Create a vault" and "Use my existing vault". [verified] (O15, 2025-09-17).
     - July 2026, Obsidian 1.12.7, iOS 26.5: the welcome screen showed only "Set up Obsidian Sync" and "Create new vault". [verified] (O17, 2026-07-22).
     - July 2026, same version: "Create new vault" offered only a name field and a "Store in iCloud" toggle. "Use existing vault" then iCloud could fail with "Your iCloud vault was not detected". [verified] (O16, 2026-07-04).
   - November 2026: "Manage vaults now uses the same design as the welcome screens." So the welcome screens were redesigned again recently, and the July 2026 reports may be out of date. [verified quote, inferred meaning] (O1 version 1.15.0, 2026-11-02).
   - Screen count, my reading: welcome choice, then vault name plus iCloud toggle, then an open vault. Two screens before writing if Sync is skipped. [inferred] (O16, 2026-07-04; O17, 2026-07-22).
   - Time: a June 2026 beginner video spends 0:00 to 1:08 on "How to set up Obsidian account & sync on mobile", then starts creating notes. That path includes an account. [verified chapters] (O18, 2026-06-29).
2. **Account.** Optional. The pricing page says "No sign-up required." for the app. [verified] (O11, captured 2026-11-29). An Obsidian account is needed only for Sync: "Login with your Obsidian User account." [verified] (O9, captured 2026-11-29). Since November 2026, account sign-up "opens in a sheet that slides up from the bottom." [verified] (O7, 2026-11-03). Sign in with Apple: not found.
3. **Setup before writing.** You must create a vault before writing. The choice is where it lives:
   - iCloud: toggle "Store in iCloud" when creating the vault. The vault must sit in the Obsidian folder in iCloud Drive. [verified] (O8, captured 2026-11-29).
   - Obsidian Sync: paid, needs an account, picked from "Set up Obsidian Sync". [verified] (O9, captured 2026-11-29; O17, 2026-07-22).
   - Local only: leave iCloud off. Users report the vault then sits in the Files app on the device. [inferred] (O8, captured 2026-11-29; forum reports in search results, not read in full).
   - iOS cannot open an arbitrary folder as a vault. A forum reply calls this "not a bug". [verified] (O17, 2026-07-22).
4. **Seeded content.** not found for iPhone. Desktop vaults are known to start with a short "Welcome" note that points to linking and the Importer. I saw that text only in a third-party copy in a search snippet. [inferred] (O21, undated). No source confirms the iPhone flow creates it.
5. **Permission prompts.** None found in the first run. iCloud uses no system prompt. [inferred] (O8, captured 2026-11-29). Voice capture uses the microphone, so a microphone prompt appears only when you start voice capture. [inferred] (O10, captured 2026-11-29; O1 version 1.15.0, 2026-11-02). App Store label: "Data Not Collected", so no tracking prompt. [verified] (O1, captured 2026-11-29).
6. **Paywall.** No in-app paywall. The App Store lists the app as Free with no in-app purchases. [verified] (O1, captured 2026-11-29). The first screen pitches Sync as a button next to "Create new vault". [verified] (O17, 2026-07-22). Sync price on the web: $4 per month billed yearly or $5 monthly. Full refund within 7 days. No trial mentioned. [verified] (O11, captured 2026-11-29). Trial timeline or reminder: not found.
7. **Import.** Not offered in the mobile first run (not found). The official Importer plugin covers Evernote, Notion, Apple Notes, Bear and more, and is marked as working on mobile. [verified] (O14, captured 2026-11-29). Apple Notes import works only on macOS: "It is not available on iOS yet." [verified] (O13, captured 2026-11-29).
8. **Privacy or encryption message in the first run.** not found in the first run. The website says "No one else can read them, not even us." and promises end-to-end encryption for Sync. [verified] (O12, captured 2026-11-29).
9. **What users say about the first run.**
   - "It only wants to use an online vault". The reviewer means Obsidian Sync or iCloud, and wanted a copied local vault. 1 star. [verified] (O3, 2026-09-17).
   - "load time on first app open could be faster." 4 stars. [verified] (O3, 2026-09-17).
   - "Literally can't do quick capture unless you pay for sync." 1 star. [verified] (O3, 2026-11-23).
   - A new user wants the vault manager moved: "not swapping back-and-forth between vaults almost ever". [verified] (O3, 2026-10-28).
   - Forum: a user suspects the iOS folder limit pushes people toward paid Sync. [verified] (O17, 2026-08-13).
   - Press: "a much steeper learning curve than the other apps on this list." [verified] (A15, updated December 2025).
10. **Recognition.** No Apple Design Award, Editors' Choice or App of the Year found. Product Hunt Golden Kitty, Mobile app category, 2021, for Obsidian for Mobile. [verified] (O20, captured 2026-11-29).

**What Haven could copy / avoid**
- Copy: make local storage the plain default and say where the files live. Obsidian's November 2026 vault screen shows storage location and file count before opening.
- Copy: if you offer optional sync, keep sign-up in a sheet that can be dismissed, not a gate.
- Avoid: making a "vault" or any container the first decision. People who only want to write meet a naming step and a storage step first.
- Avoid: putting a paid service button on the very first screen next to the free path. Reviewers read it as pressure.
- Avoid: a "use existing files" path that fails with a dead-end error. If Haven offers import or "open existing", it must always end somewhere useful.
- Avoid: slow cold starts and indexing screens before the editor. Several reviews complain about this.

---

## 3. Bear (id 1016366447)

Context: current App Store version 3.0.6, released 2026-11-25 (B2). Bear 2 launched in July 2023. "3.0" (2026-09-22) was a renumbering for a macOS 27 bug, not a redesign: "This update is bug fixes only." [verified] (B1 version 3.0, 2026-09-22). So Bear 2 era sources still apply.

1. **Screens from first launch to first note.**
   - Splash screen, then the notes list already filled with welcome notes. Alt text: "Splash screen ... centered white bear logo", then "home screen ... list of welcome and onboarding note cards". [verified] (B4, 2024-12-16).
   - A new splash screen arrived in September 2026: "New splash screen when the app is opened". [verified] (B1 version 2.9.4, 2026-09-02).
   - No intro slides, no sign-up. The App Store text says "no signup and no account. Just open a note and write naturally." [verified] (B1, captured 2026-11-29).
   - Time: in the screensdesign recording, "Exploring Welcome Content" runs from 0:01, and "Creating and Formatting a Note" starts at 0:47. The welcome content is optional, so a user can tap new note at once. [verified offsets, inferred meaning] (B4, 2024-12-16).
2. **Account.** None. "CloudKit doesn't require any registration or login to work." [verified] (B6, captured 2026-11-29). Sync uses the Apple Account already on the device, only with Bear Pro. [verified] (B1, captured 2026-11-29).
3. **Setup before writing.** None. iCloud sync is a Pro feature, so a free user never meets an iCloud step. [verified] (B1, captured 2026-11-29; B5, captured 2026-11-29).
4. **Seeded content.** Yes, welcome notes in the notes list. From alt text (B4, 2024-12-16), all [verified]:
   - a welcome note with "a welcome message, hero illustration, and a list of instructional getting started links";
   - a note on "how to create a new note and use the custom keyboard formatting tools";
   - a note "explaining tag-based note organization".
   - Users can trash them like any note ("Trash folder view in Bear showing welcome note cards"). Advanced settings has a "welcome notes" option. [verified] (B4, 2024-12-16).
   - A blind user could not read them: "I didn't even get to read the welcome notes before deleting this app." VoiceOver did not read their titles. [verified] (B3, 2025-12-09).
5. **Permission prompts.** None at launch found. Camera permission appears only when you open the camera from a note. [verified] (B4, 2024-12-16). App Store label: only diagnostics, not linked to you. No tracking prompt. [verified] (B1, captured 2026-11-29).
6. **Paywall.** Soft and contextual. Not shown in the first run.
   - In the recording, "Subscribing to a Plan" starts at 6:15, after the user explores themes and appearance. [verified offsets, inferred trigger] (B4, 2024-12-16).
   - The purchase panel appears when a free user tries a Pro feature such as app locking. A fix in March 2026 notes it "didn't appear when non-Pro users tried to enable app locking". [verified] (B1 version 2.7, 2026-03-18).
   - Paywall screen lists Pro features, monthly and annual plans, "with a 14-day free trial". [verified] (B4, 2024-12-16).
   - Prices conflict between sources. App Store: $2.99 monthly, $29.99 yearly, 14-day trial, and the same IAP prices. [verified] (B1, captured 2026-11-29). Bear FAQ: $3.99 monthly, $39.99 yearly, "7-day free trial". [verified] (B5, undated, copyright 2026).
   - Trial timeline or reminder promise: not found.
   - Users like how little is locked: "Not much is paywalled". [verified] (B3, 2026-05-21).
7. **Import.** Not part of the first run (not found). Importers sit in the sidebar "⫶" menu: .txt, .md, .rtf, .textbundle, .enex (Evernote), .html and more. [verified] (B7, captured 2026-11-29). From Apple Notes on iPhone: export Markdown from Notes, one note at a time on iOS. [verified] (B8, captured 2026-11-29). An import settings sheet exists in settings. [verified] (B4, 2024-12-16).
8. **Privacy or encryption message in the first run.** Not found inside the first run. The App Store copy carries it: "We cannot see your notes, tags, or anything else". [verified] (B1, captured 2026-11-29). Note encryption is Pro only, with a password Bear "cannot see or reset". [verified] (B9, captured 2026-11-29). With Advanced Data Protection only you can decrypt, but note titles and tag names stay unencrypted. [verified] (B6, captured 2026-11-29).
9. **What users say about the first run.**
   - "Just open and start writing". 5 stars, title "Perfect & Private". [verified] (B3, 2025-12-16).
   - "there was no learning curve". 5 stars. [verified] (B3, 2025-12-04).
   - "I didn't even get to read the welcome notes before deleting this app." 1 star, VoiceOver user. [verified] (B3, 2025-12-09).
   - Older press: "you don't even need to create an account". [verified] (B12, 2022-07-27, old, before Bear 2).
10. **Recognition.**
    - 2017 Apple Design Award. [verified] (B10, 2017-06-07).
    - Mac App of the Year 2016. [verified] (B11, 2016-12-06).
    - App Store Editors' Choice badge on the US page. [verified] (B1, captured 2026-11-29). The developer claims "Editors' choice for 7 consecutive years". [verified as a developer claim] (B1, captured 2026-11-29).

**What Haven could copy / avoid**
- Copy: no account, no setup, no slides. Open to a list that already contains a few short notes, so the app is never empty and the editor is one tap away.
- Copy: teach through real notes the user can read, edit and trash. Three topics is enough: welcome, how to format, how to organize.
- Copy: keep a setting to bring the welcome notes back.
- Copy: show the upgrade only when the user reaches for a paid feature. Bear's paywall comes from a Pro theme or app lock, not from launch.
- Copy: say the privacy promise in plain words ("we cannot see your notes") and back it with no account.
- Avoid: seeded notes that fail VoiceOver. Give each welcome note a real title and test the first-run list with VoiceOver.
- Avoid: inconsistent trial lengths and prices across your own pages (14 days on the App Store, 7 days in the FAQ).

---

## 4. Simplenote (id 289429962)

Context: last App Store update was 4.55 on 2024-11-04 (S2, S8). Automattic said in March 2026 that "no new features or enhancements are planned." [verified] (S10, 2026-03-02). The open-source iOS code still gets commits in 2026 (S5). Treat Simplenote as a cautionary example.

1. **Screens from first launch to first note.**
   - Screen 1: brand screen, "The simplest way to keep notes." with two buttons, "Sign Up" and "Log In". [verified, source code] (S5, last change 2026-05-26).
   - Sign Up: an email field and a "By creating an account you agree to our Terms and Conditions" line. [verified, source code] (S6, captured 2026-11-29).
   - Then: "We've sent an email to [address]. Please check your inbox and follow the instructions." [verified, source code] (S7, captured 2026-11-29).
   - The user leaves the app to open the email link. Sign-up links expire after 48 hours and work once. Sign-up "always requires email verification". [verified] (S4, captured 2026-11-29).
   - Then the notes list. At least 3 screens plus a trip to the inbox. [inferred] (S4 to S7).
   - Time: depends on email delivery. Several users say the email never arrives (see point 9). [inferred] (S3, 2025-09-19 to 2026-11-14).
2. **Account.** Required. "No, there is not a way to use Simplenote without creating an account." [verified] (S4, captured 2026-11-29). Login is by an emailed code, with "Enter password" and "Log in with WordPress.com" as fallbacks. [verified, source code] (S6, captured 2026-11-29; S9, 2024-09-09). No Sign in with Apple in the iOS code. [verified, source code search] (S6, S12, captured 2026-11-29). A user looked for it in vain: "It doesn't have that option for me to sign in with Apple." [verified] (S3, 2026-03-04).
3. **Setup before writing.** Only the account. No folders, spaces or storage choice. [verified] (S4, captured 2026-11-29).
4. **Seeded content.** Possibly a "Welcome to Simplenote" note. A public copy covers Markdown, pinned notes, tags, internal links, syncing, search and publishing. [verified that the public note exists] (S11, undated). That it is added to every new account: not confirmed. [inferred] (S11, undated). No welcome text exists in the iOS app strings. [verified] (S12, captured 2026-11-29).
5. **Permission prompts.** not found. There is a "Share Analytics" opt-out in Privacy Settings, not a first-run prompt. [verified] (S12, captured 2026-11-29). No tracking prompt expected; the label shows no tracking data. [inferred] (S1, captured 2026-11-29).
6. **Paywall.** None. The App Store lists the app as Free with no in-app purchases on 29 Nov 2026. [verified] (S1, captured 2026-11-29). An optional "Simplenote Sustainer" yearly subscription was added in 2022. [verified] (S1 version 4.48, 2022-12-05, old). It no longer shows as an in-app purchase. [inferred] (S1, captured 2026-11-29).
7. **Import.** Not in the first run. Import takes Simplenote .json, plain text and Markdown files. Evernote .enex works "only" in the desktop app. Apple Notes is not mentioned. [verified] (S4, captured 2026-11-29).
8. **Privacy or encryption message in the first run.** None found beyond the Terms link. Help says "Notes are not encrypted at rest due to server side constraints." [verified] (S4, captured 2026-11-29). App Store label: email, user content and user ID are linked to you. [verified] (S1, captured 2026-11-29).
9. **What users say about the first run.** Almost all recent reviews are about the account gate.
   - "Won't even let me sign up" (review title). 1 star. [verified] (S3, 2026-11-14).
   - "I just signed up and after I create a password it does nothing." 1 star. [verified] (S3, 2026-05-27).
   - "they never send the confirmation emails, so its unusable." 1 star. [verified] (S3, 2025-09-19).
   - "please bring back the manual log in". 1 star. [verified] (S3, 2025-11-13).
10. **Recognition.** not found.

**What Haven could copy / avoid**
- Copy: the one-line promise on the first screen ("The simplest way to keep notes.") is clear and short.
- Copy: the public welcome note topics are a good short syllabus: formatting, pin, tags, links, search.
- Avoid: an account wall before the first note. Simplenote's reviews show what happens when email delivery fails: the user cannot write a single word.
- Avoid: sending the user to their inbox during onboarding.
- Avoid: no Sign in with Apple and no privacy message, while notes sit unencrypted at rest on a server.

---

## 5. Craft: Notes, Docs & Tasks (id 1487937127)

Context: current App Store version 3.7.3, released 2026-11-26 (C2). The most detailed public first-run capture is from January 2025 (C4). I found no public capture from 2026, so screen details below may have changed.

1. **Screens from first launch to first note.** From screensdesign alt text, all [verified] (C4, 2025-01-21):
   1. Welcome screen "featuring user testimonials and a bottom Get Started button".
   2. Email sign-up screen with a Continue button and "multiple social login options".
   3. "Email verification form prompting the user to enter a code sent to" their email.
   4. "What's your name" with first and last name fields.
   5. A welcome screen addressing the user by first name, with "Get Started".
   6. Interactive tutorial: a drag-and-drop card with a "Skip" link, then a styling card with a color palette, then a formatting toolbar card.
   7. "Onboarding completion screen with a final message and an Explore Craft button".
   8. Home with "Craft Handbook and Getting Started cards".
   - About 9 screens. Time: "Onboarding & Sign Up" runs 0:00 to 1:10, "Interactive Tutorial" 1:10 to 2:29, first document at 2:29. [verified offsets] (C4, 2025-01-21).
2. **Account.** Required, at step 2. "Get started with Craft by creating an account using email, Apple ID, or Google." [verified] (C5, captured 2026-11-29). Methods: email one-time code, Apple, Google, Microsoft, and SSO for teams. [verified] (C5, C7, captured 2026-11-29). Craft warns that Hide My Email or a changed Apple email can create a separate new account. [verified] (C7, captured 2026-11-29). No source shows a no-account mode. [inferred] (C5, C12, captured 2026-11-29).
3. **Setup before writing.** No explicit space step in the first run. A personal space named after the user appears on its own ("Julia's Space"). [inferred] (C4, 2025-01-21). Creating more spaces is a later, user-started step. [verified] (C13, captured 2026-11-29). Local-only storage exists but is buried: Settings > Advanced > "External Locations", not recommended for more than one device. [verified] (C9, captured 2026-11-29).
4. **Seeded content.** Yes. "Craft Handbook" and "Getting Started" documents, and a "How to use Craft" folder. [verified] (C4, 2025-01-21). The Handbook is a "feature guide with introductory cards". [verified] (C4, 2025-01-21). The official 2026 beginner video starts with importing old notes, then spaces, then the first document. [verified chapters] (C14, 2026-08-30).
5. **Permission prompts.** Contextual, not at launch. A custom "Turn on Notifications" screen comes before the system prompt, and only when the user sets a reminder. [verified] (C4, 2025-01-21). A calendar "full access" prompt appears when connecting the calendar. [verified] (C4, 2025-01-21). No tracking data in the App Store label, so no tracking prompt. [inferred] (C1, captured 2026-11-29).
6. **Paywall.** Soft, not shown in the first run of the capture. "Upgrading Subscription" starts at 21:08 in the recording. [verified offsets, inferred trigger] (C4, 2025-01-21).
   - Paywall screens offer "a 14-day free trial of Craft Plus" with annual billing, a Starter versus Plus comparison, and feature pages for offline access and the AI Assistant. Then the iOS sheet for "an annual plan with a two-week free trial". [verified] (C4, 2025-01-21).
   - Trial timeline or reminder promise: not found.
   - Prices: Plus $9.99 monthly or $95.99 yearly on the App Store. [verified] (C1, captured 2026-11-29). Help: Plus "$96 annually or $10 monthly". Free Starter plan has 1,500 blocks and 1 GB. [verified] (C10, captured 2026-11-29). Team plans get a 15-day free trial. [verified] (C19, captured 2026-11-29).
   - In 2026, a long-time user reports AI feature ads "every time I open the app". [verified] (C3, 2026-03-13).
7. **Import.** Pushed early in 2026, not in the January 2025 capture. An import site at docs.craft.do/import covers Notion, Google Docs, Evernote, Apple Notes, Obsidian, Bear and more. On iPhone the app itself imports Markdown and TextBundle. [verified] (C11, captured 2026-11-29). The import site launched in March 2026. [verified] (C1 version 3.3.10, 2026-03-09). A 4-year user got a popup offering migration from other apps that same week. [verified] (C3, 2026-03-13).
8. **Privacy or encryption message in the first run.** not found. Help states: "we currently do not offer end-to-end encryption". Data is encrypted in transit and at rest on AWS. [verified] (C8, captured 2026-11-29). An on-device AI option exists using Apple's models. [verified, sponsored post] (C17, 2025-09-23).
9. **What users say about the first run.**
   - "How do I know if I want to buy the app". The reviewer learned the app through the AI helper, then hit its credit limit. 3 stars. [verified] (C3, 2026-04-12).
   - "Now they think I'm a new user, almost half a decade in!" 4 stars. [verified] (C3, 2026-03-13).
   - "Poorly explained features, confusing interfaces". 1 star. [verified] (C3, 2026-11-19).
   - "There's a slight learning curve, but it's worth it to learn." 4 stars. [verified] (C3, 2026-11-10).
   - "I'm pretty sure I subscribed the first day". 5 stars. [verified] (C3, 2026-06-07).
   - Older: a new iPad user asked why Craft wants email or Apple sign-in on first launch. [verified] (C16, 2021-12-05, old).
10. **Recognition.**
    - Mac App of the Year 2021. [verified] (C15, 2021-12-02).
    - App Store Editors' Choice badge on the US page. [verified] (C1, captured 2026-11-29).

**What Haven could copy / avoid**
- Copy: a short hands-on tutorial with a visible "Skip" on every step, and a clear end ("Explore Craft").
- Copy: a soft pre-permission screen before the system notification prompt, shown only when the user sets a reminder.
- Copy: seeded "Getting Started" content that lives as normal documents the user can keep or delete.
- Copy: one plain sentence on encryption. Craft's help page is honest about what it does not do. Haven can be equally plain about what it does.
- Avoid: account, email code and name entry before the first note. That is four screens of friction for a private app.
- Avoid: repeat promos and migration popups that treat long-time users as new.
- Avoid: making local-only storage an advanced toggle. For Haven it should be the default.

---

## Cross-app patterns (short)

- Two of five need no account at all (Apple Notes, Bear). One makes it optional and tied to a paid service (Obsidian). Two require one before the first note (Simplenote, Craft). [inferred from the sections above]
- The two best-reviewed first runs (Bear, Apple Notes) have zero setup screens. [inferred]
- None of the five shows a paywall in the first run. Bear and Craft use a 14-day trial shown when the user reaches for a paid feature. No source shows a trial timeline or a "we will remind you" promise for any of the five. [inferred from B4, C4]
- None shows an in-app privacy or encryption message during the first run. Bear puts its privacy promise in the App Store text instead. [inferred]
- No app asks for notifications or tracking at launch. [inferred]

---

## Sources

App Store data was read on 2026-11-29. "Captured" means no date on the page.

### Apple Notes
- A1. App Store page, Notes. https://apps.apple.com/us/app/notes/id1110145109 (captured 2026-11-29)
- A2. iTunes lookup, Notes. https://itunes.apple.com/lookup?id=1110145109&country=us (captured 2026-11-29; version 2.12 released 2026-10-26)
- A3. App Store reviews RSS, Notes. https://itunes.apple.com/us/rss/customerreviews/id=1110145109/sortBy=mostRecent/json (captured 2026-11-29; 50 reviews, 2026-11-17 to 2026-11-28)
- A4. Apple, iPhone User Guide (iOS 27), Add or remove accounts in Notes. https://support.apple.com/guide/iphone/add-or-remove-accounts-iph7262fd4fe/ios (undated, copyright 2026; captured 2026-11-29)
- A5. Apple, iPhone User Guide (iOS 27), Get started with Notes. https://support.apple.com/guide/iphone/get-started-with-notes-iph9e04f3be2/ios (undated, copyright 2026; captured 2026-11-29)
- A6. Apple Support, Use Notes on your iPhone, iPad. https://support.apple.com/en-us/118442 (published 2026-09-14)
- A7. Apple Support, How to lock or unlock notes. https://support.apple.com/en-us/102537 (published 2025-12-11)
- A8. Apple Support, iCloud data security overview. https://support.apple.com/en-us/102651 (published 2026-01-05)
- A9. Apple, iCloud User Guide, Set up Notes. https://support.apple.com/guide/icloud/mm8685520792/icloud (undated, copyright 2026; captured 2026-11-29)
- A10. MacRumors, iOS 26: Import and Export Markdown Files in Apple Notes. https://www.macrumors.com/how-to/ios-import-export-markdown-apple-notes/ (2025-09-03)
- A11. MacRumors, iOS 27 Adds Four New Features to Notes App. https://macrumors.com/2026/06/17/ios-27-apple-notes-app-new-features (2026-06-17)
- A12. 9to5Mac, Here's everything new for Apple Notes in iOS 26. https://9to5mac.com/2025/10/16/heres-everything-new-for-apple-notes-in-ios-26/ (2025-10-16)
- A13. MacRumors Forums, welcome to Notes intro dialog. https://forums.macrumors.com/threads/b4-welcome-to-note-intro-dialog.2248778/ (2020-08-05, old)
- A14. Apple Community, Notes app repeatedly shows "What's New" on iPadOS 26.4. https://discussions.apple.com/thread/256273175 (date not read; site down on 2026-11-29; search snippet only)
- A15. Zapier, The best note taking apps. https://zapier.com/blog/best-note-taking-apps/ (updated December 2025)
- A16. 9to5Mac, Apple Notes guide hub. https://9to5mac.com/guides/apple-notes/ (captured 2026-11-29)

### Obsidian
- O1. App Store page with version history, Obsidian. https://apps.apple.com/us/app/obsidian-connected-notes/id1557175442 (captured 2026-11-29; entries used: 1.8.3 2025-01-30, 1.8.10 2025-04-22, 1.15.0 2026-11-02, 1.15.1 2026-11-12)
- O2. iTunes lookup, Obsidian. https://itunes.apple.com/lookup?id=1557175442&country=us (captured 2026-11-29)
- O3. App Store reviews RSS, Obsidian. https://itunes.apple.com/us/rss/customerreviews/id=1557175442/sortBy=mostRecent/json (captured 2026-11-29; 50 reviews, 2026-08-30 to 2026-11-25)
- O4. Obsidian changelog, Mobile 1.8.1 (early access). https://obsidian.md/changelog/2025-01-07-mobile-v1.8.1/ (2025-01-07)
- O5. Obsidian changelog, Mobile 1.8.3. https://obsidian.md/changelog/2025-01-30-mobile-v1.8.3/ (2025-01-30)
- O6. Obsidian changelog, Mobile 1.8.10. https://obsidian.md/changelog/2025-04-10-mobile-v1.8.10/ (2025-04-10)
- O7. Obsidian changelog, Mobile 1.15.1 (early access). https://obsidian.md/changelog/2026-11-03-mobile-v1.15.1/ (2026-11-03)
- O8. Obsidian Help, Sync your notes across devices. https://obsidian.md/help/sync-notes (undated; captured 2026-11-29)
- O9. Obsidian Help, Set up Obsidian Sync. https://obsidian.md/help/sync/setup (undated; captured 2026-11-29)
- O10. Obsidian Help, iOS and iPadOS. https://obsidian.md/help/ios (undated; captured 2026-11-29)
- O11. Obsidian, Pricing. https://obsidian.md/pricing (undated, copyright 2026; captured 2026-11-29)
- O12. Obsidian, home page. https://obsidian.md/ (undated; captured 2026-11-29)
- O13. Obsidian Help, Import from Apple Notes. https://obsidian.md/help/import/apple-notes (undated; captured 2026-11-29)
- O14. Obsidian Importer plugin manifest, version 3.2.0. https://github.com/obsidianmd/obsidian-importer/blob/master/manifest.json (captured 2026-11-29)
- O15. Obsidian Forum, Sync a remote vault on another device (iPhone). https://forum.obsidian.md/t/sync-a-remote-vault-on-another-device-iphone/105784 (2025-09-17)
- O16. Obsidian Forum, iOS "Your iCloud vault was not detected". https://forum.obsidian.md/t/ios-your-icloud-vault-was-not-detected/115862 (2026-07-04 to 2026-10-15)
- O17. Obsidian Forum, "Open folder as vault" option missing entirely on iOS. https://forum.obsidian.md/t/open-folder-as-vault-option-missing-entirely-on-ios/116344 (2026-07-22 to 2026-08-13)
- O18. YouTube, 4ZEAZONS, How To Use Obsidian Mobile App for Beginners. https://www.youtube.com/watch?v=iQHsOscw1m0 (2026-06-29; title, description, chapters only)
- O19. YouTube, CreaDev Labs, How to Use Obsidian On Your Phone. https://www.youtube.com/watch?v=6Yi9feylguw (2025-12-10; title and chapters only; not used for claims)
- O20. Product Hunt, Obsidian awards. https://www.producthunt.com/products/obsidian/awards (captured 2026-11-29)
- O21. Third-party copy of Obsidian's desktop Welcome.md. https://code.rc.uab.edu/rc/devops/-/raw/f21c073b62a12201db444fe7b51f3753db974edc/Welcome.md (undated; search snippet only)

### Bear
- B1. App Store page with version history, Bear. https://apps.apple.com/us/app/bear-markdown-notes-journal/id1016366447 (captured 2026-11-29; entries used: 2.7 2026-03-18, 2.9.4 2026-09-02, 3.0 2026-09-22, 3.0.6 2026-11-25)
- B2. iTunes lookup, Bear. https://itunes.apple.com/lookup?id=1016366447&country=us (captured 2026-11-29)
- B3. App Store reviews RSS, Bear. https://itunes.apple.com/us/rss/customerreviews/id=1016366447/sortBy=mostRecent/json (captured 2026-11-29; 50 reviews, 2025-10-12 to 2026-11-08)
- B4. screensdesign, Bear Markdown Notes & Journal onboarding and UX flow. https://screensdesign.com/apps/bear-markdown-notes/ (recording uploaded 2024-12-16; public alt text and chapter names only)
- B5. Bear FAQ, Features and price of Bear Pro. https://bear.app/faq/features-and-price-of-bear-pro/ (undated, copyright 2026; captured 2026-11-29)
- B6. Bear FAQ, Sync & Privacy. https://bear.app/faq/syncing-privacy/ (undated, copyright 2026; captured 2026-11-29)
- B7. Bear FAQ, Import your notes. https://bear.app/faq/import-your-notes/ (undated; captured 2026-11-29)
- B8. Bear FAQ, Migrate from Apple Notes. https://bear.app/faq/migrate-from-apple-notes/ (undated, mentions iOS 26; captured 2026-11-29)
- B9. Bear FAQ, Encrypt and lock notes. https://bear.app/faq/how-to-encrypt-lock-notes-with-bear/ (undated; captured 2026-11-29)
- B10. Apple Newsroom, Apple Design Awards 2017. https://www.apple.com/newsroom/2017/06/apple-design-awards-celebrate-the-best-in-innovation-and-creativity/ (2017-06-07)
- B11. MacRumors, Apple's Best of the App Store in 2016. https://www.macrumors.com/2016/12/06/apple-best-of-app-store-2016/ (2016-12-06)
- B12. TechRadar, Bear review. https://www.techradar.com/reviews/bear (2022-07-27, old, before Bear 2)
- B13. Bear blog, Get started with Bear. https://blog.bear.app/2023/07/get-started-with-bear/ (2023-07-26; covers features, not the first run)

### Simplenote
- S1. App Store page with version history, Simplenote. https://apps.apple.com/us/app/simplenote/id289429962 (captured 2026-11-29)
- S2. iTunes lookup, Simplenote. https://itunes.apple.com/lookup?id=289429962&country=us (captured 2026-11-29; version 4.55 released 2024-11-04)
- S3. App Store reviews RSS, Simplenote. https://itunes.apple.com/us/rss/customerreviews/id=289429962/sortBy=mostRecent/json (captured 2026-11-29; 50 reviews, 2025-03-04 to 2026-11-14)
- S4. Simplenote Help Center. https://simplenote.com/help/ (undated, copyright 2026; captured 2026-11-29)
- S5. Simplenote iOS source, SPOnboardingViewController.swift. https://github.com/Automattic/simplenote-ios/blob/trunk/Simplenote/Classes/SPOnboardingViewController.swift (last change 2026-05-26)
- S6. Simplenote iOS source, AuthenticationMode.swift. https://github.com/Automattic/simplenote-ios/blob/trunk/Simplenote/AuthenticationMode.swift (captured 2026-11-29)
- S7. Simplenote iOS source, SignupVerificationViewController.swift. https://github.com/Automattic/simplenote-ios/blob/trunk/Simplenote/Classes/SignupVerificationViewController.swift (captured 2026-11-29)
- S8. Simplenote iOS releases on GitHub. https://github.com/Automattic/simplenote-ios/releases (4.55 published 2024-11-04)
- S9. AlternativeTo, Simplenote introduces email login. https://alternativeto.net/news/2024/9/simplenote-introduces-email-login-and-new-shortcuts-for-ios-and-macos (2024-09-09)
- S10. AlternativeTo, Automattic ends Simplenote active development. https://alternativeto.net/news/2026/3/automattic-ends-simplenote-active-development-only-basic-maintenance-continues (2026-03-02)
- S11. Public note "Welcome to Simplenote". https://app.simplenote.com/p/B6PL3x (undated)
- S12. Simplenote iOS strings, Localizable.strings. https://github.com/Automattic/simplenote-ios/blob/trunk/Simplenote/en.lproj/Localizable.strings (captured 2026-11-29)

### Craft
- C1. App Store page with version history, Craft. https://apps.apple.com/us/app/craft-notes-docs-tasks/id1487937127 (captured 2026-11-29; entries used: 3.3.10 2026-03-09, 3.7.3 2026-11-26)
- C2. iTunes lookup, Craft. https://itunes.apple.com/lookup?id=1487937127&country=us (captured 2026-11-29)
- C3. App Store reviews RSS, Craft. https://itunes.apple.com/us/rss/customerreviews/id=1487937127/sortBy=mostRecent/json (captured 2026-11-29; 50 reviews, 2026-02-06 to 2026-11-19)
- C4. screensdesign, Craft onboarding, paywall and UX flow. https://screensdesign.com/apps/craft-write-docs-ai-editing/ (recording uploaded 2025-01-21; public alt text and chapter names only)
- C5. Craft Help, Creating your account. https://support.craft.do/en/introduction/account-setup/create-account (undated; captured 2026-11-29)
- C6. Craft Help, Account setup. https://support.craft.do/en/introduction/account-setup (undated; captured 2026-11-29)
- C7. Craft Help, Authentication and login security. https://support.craft.do/en/account-and-subscription/data-and-security/authentication (undated; captured 2026-11-29)
- C8. Craft Help, Encryption and data protection. https://support.craft.do/en/account-and-subscription/data-and-security/encryption (undated; captured 2026-11-29)
- C9. Craft Help, External Locations. https://support.craft.do/en/account-and-subscription/storage-and-recovery/external-locations (undated; captured 2026-11-29)
- C10. Craft Help, Plans and pricing. https://support.craft.do/en/account-and-subscription/subscription-plans/plans-and-pricing (undated; captured 2026-11-29)
- C11. Craft Help, Import. https://support.craft.do/en/import-and-export/import (undated; captured 2026-11-29)
- C12. Craft Help, Working offline. https://support.craft.do/en/introduction/offline (undated; captured 2026-11-29)
- C13. Craft Help, Working with Spaces. https://support.craft.do/en/introduction/account-setup/spaces (undated; captured 2026-11-29)
- C14. YouTube, Craft Docs, How to Use Craft App: The Ultimate Beginner's Guide (2026). https://www.youtube.com/watch?v=k3kNZzcmqb8 (2026-08-30; title, description, chapters only)
- C15. Apple Newsroom, App Store Awards 2021. https://www.apple.com/newsroom/2021/12/app-store-awards-honor-the-best-apps-and-games-of-2021/ (2021-12-02)
- C16. MacRumors Forums, why Craft asks to confirm via Apple or email. https://forums.macrumors.com/threads/why-we-need-to-confirm-via-apple-or-email-address-to-use-craft.2326279/ (2021-12-05, old)
- C17. 9to5Mac sponsored post, Craft on iPad with Liquid Glass and Foundation Models. https://9to5mac.com/2025/09/23/craft-ipad-liquid-glass-foundation-models/ (2025-09-23, sponsored)
- C18. YouTube, Craft Docs, Welcome to Craft 101. https://www.youtube.com/watch?v=dyPAGG5oXCE (2025-12-03; title and description only; not used for claims)
- C19. Craft Help, Team plans and free trial. https://support.craft.do/en/account-and-subscription/subscription-plans/team-plans (undated; captured 2026-11-29)

### Checked but not usable
- lazyweb.com app pages (account wall; captured 2026-11-29). https://design.lazyweb.com/growth-score/apps/craft and https://design.lazyweb.com/growth-score/apps/bear
- Reddit (blocked to my tools on 2026-11-29).
- WhistleOut Bear review (403 on 2026-11-29). https://www.whistleout.com/CellPhones/Apps/bear-notes-app-review
