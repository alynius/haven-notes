#!/usr/bin/env python3
"""
Seed a simulator's Haven database with the demo library used for the
App Store screenshots (1.2 set, research §7.1).

Writes straight into the app's SQLite file without touching app code.
Quit Haven in the simulator first, then:

    DB="$(xcrun simctl get_app_container <udid> com.havennotes.app data)/Documents/haven.sqlite"
    python3 -I Haven/screenshots/seed_demo.py "$DB"

It creates the tables the way DatabaseManager.createTables() does (so it also
works on a fresh install), wipes notes, folders, tags, tasks and links, and
inserts 37 notes: a reading list, a trip plan, meeting notes, recipes and a
small web of linked idea notes, in six coloured folders with seven tags and a
few tasks. Every [[link]] goes into `links` (the editor's backlinks and the
graph read it), and every note into `notes_fts` (search reads it).
Today's daily note gets the exact title DailyNoteService looks for, so
haven://daily-note opens it.
"""

import argparse
import datetime as dt
import re
import sqlite3
import sys
import uuid

# Folder palette from SidebarView.folderColorPalette.
RED, ORANGE, YELLOW, GREEN, BLUE, PURPLE = "#E74C3C", "#F97316", "#F2C94C", "#42BD8C", "#3B82F6", "#A855F7"

FOLDERS = [
    ("Ideas", PURPLE),
    ("Reading", ORANGE),
    ("Travel", GREEN),
    ("Kitchen", RED),
    ("Work", BLUE),
    ("Home", YELLOW),
]

# (title, folder, tags, minutes since last edit, pinned, body, tasks[(text, done)])
# List order follows recency (newest first), pinned notes on top, as in the app.
NOTES = [
    ("Lisbon & Porto trip", "Travel", ["portugal"], 60 * 26, True, """\
# Lisbon & Porto, 12–19 March

Five days in Lisbon, two in Porto. **Book the Douro train by Friday.**

## Plan
- Day 1–2: Alfama, Graça and the viewpoints
- Day 3: [[Sintra]], back for dinner
- Day 4: LX Factory, then the [[Lisbon food list]]
- Day 6: [[Douro valley day]]

Tickets and times are in [[Bookings]].""",
     [("Flights", True), ("Apartment in Alfama", True), ("Train to Porto", False), ("Tram 28 before 9am", False)]),

    ("Reading list", "Reading", ["books"], 60 * 24 * 3, True, """\
## Now
- [[Four Thousand Weeks]], Oliver Burkeman
- [[The Overstory]], Richard Powers

## Done this year
- [[How to Take Smart Notes]], Sönke Ahrens
- [[Deep Work]], Cal Newport
- [[Bird by Bird]], Anne Lamott
- [[A Pattern Language]], Christopher Alexander

## Next
- Piranesi
- The Dawn of Everything""", []),

    ("DAILY", None, [], 6, False, None, []),

    ("Weeknight dal", "Kitchen", ["recipes"], 42, False, """\
Serves 4 · 35 minutes · one pot

## Ingredients
- 250 g red lentils, rinsed
- 1 onion, 3 garlic cloves, a thumb of ginger
- 1 tsp each cumin, turmeric, garam masala
- 400 ml coconut milk
- Lime and coriander to finish

## Method
1. Soften the onion, then the garlic and ginger.
2. Toast the spices for a minute.
3. Lentils, coconut milk, 600 ml water. Simmer 20 min.
4. **Lime at the end**, not before.

On the [[Meal plan]]. Uses [[Pantry staples]].""", []),

    ("User interviews", "Work", ["meetings"], 60 * 2 + 10, False, """\
Five people, 30 minutes each, remote.

- 4 of 5 keep notes in two or more apps
- Nobody wants an account just to try it
- "I just want it to open fast" (P3)
- They find old notes by **searching**, not by folder

Feeds the [[Onboarding review]] and the [[Q1 roadmap]].""", []),

    ("Write to think", "Ideas", ["ideas", "writing"], 60 * 3 + 25, False, """\
Writing isn't what happens after the thinking. **It is the thinking.** A sentence that won't come out right usually means the idea isn't finished.

- Draft badly, then rewrite.
- One idea per note keeps it reusable.
- Note where it came from: [[How to Take Smart Notes]], [[Bird by Bird]].

Related: [[Walk to think]]""", []),

    ("Onboarding review", "Work", ["meetings"], 60 * 5, False, """\
Design review, Thu 26 Nov

- Cut the welcome slides from six to one
- The first thing people do should be **writing**, not reading
- Test with five people next week ([[User interviews]])

From the [[Harbor kickoff]]. Principle: [[Constraints help]].""", []),

    ("Questions for the landlord", None, [], 60 * 7, False, """\
- Who fixes the balcony drain?
- Can we paint the hallway?
- Bike storage in the courtyard?
- Spare key for Sam while we're away in March""", []),

    ("Pastéis de nata", "Kitchen", ["recipes", "portugal"], 60 * 22, False, """\
Attempt #2, practice before Lisbon in March.

- Shop-bought puff pastry, rolled tight into a log
- Custard: milk, sugar syrup, yolks, a strip of lemon peel
- **Hottest oven possible**, 290°C for 9 minutes

Better than #1. The tops need more scorch. Compare with the real ones on the [[Lisbon food list]].""", []),

    ("1:1 with Priya", "Work", ["meetings"], 60 * 24 * 4, False, """\
Thu 26 Nov

- She wants the interview summary before the roadmap call
- I take the onboarding flow, Lena takes settings
- Ask about a second researcher in January

Related: [[Harbor kickoff]], [[Q1 roadmap]]""", []),

    ("Harbor kickoff", "Work", ["meetings"], 60 * 24 * 7, False, """\
# Harbor app: kickoff
Mon 23 Nov · Priya, Sam, Lena, me

## Decisions
- **Launch in April**, iPhone first
- Onboarding is one screen, no account
- Design review every Thursday

## Next
- [ ] Interview plan to Priya by Friday
- [x] Share the old research deck

Follow-ups: [[User interviews]], [[Onboarding review]], [[Q1 roadmap]]""", [("Interview plan to Priya", True), ("Book the research room", False)]),

    ("Douro valley day", "Travel", ["portugal"], 60 * 24 * 2, False, """\
Train from Porto São Bento to Pinhão, two and a half hours along the river.

- Boat trip at 11
- Lunch at a quinta, book ahead
- Last train back at 18:10

Part of the [[Lisbon & Porto trip]]. Reading [[The Overstory]] on the train.""", []),

    ("Evergreen notes", "Ideas", ["ideas", "writing"], 60 * 24 * 2 + 300, False, """\
Notes written to last: titled as a claim, in my own words, and linked instead of filed.

A note gets better each time I come back to it. See [[Link, don't file]] and [[Write to think]].""", []),

    ("Four Thousand Weeks", "Reading", ["books"], 60 * 24 * 2 + 600, False, """\
Oliver Burkeman · reading now, p. 140

An average life is about four thousand weeks. I'll never get through everything, so **choose what to neglect** on purpose.

Connects to [[Attention is scarce]] and [[Slow productivity]].""", []),

    ("Bookings", "Travel", ["portugal"], 60 * 24 * 3 + 120, False, """\
Lisbon apartment in Alfama: check-in 15:00, door code by email the day before.

- Flights: out 12 March 07:40, back 19 March 18:25
- Lisbon to Porto: 16 March, 09:09 train
- Douro boat: 17 March, 11:00 ([[Douro valley day]])

Trip plan: [[Lisbon & Porto trip]]""", []),

    ("Sintra", "Travel", ["portugal"], 60 * 24 * 3 + 400, False, """\
Day trip from Lisbon, 40 minutes by train from Rossio.

- Pena Palace first thing, before the tour buses
- Quinta da Regaleira and the well
- Travesseiros at the café by the station

From the [[Lisbon & Porto trip]]""", []),

    ("Lisbon food list", "Travel", ["portugal"], 60 * 24 * 4 + 200, False, """\
Lisbon, where to eat (from Marta and the forums):

- **The tasca behind the cathedral**, go early, no bookings
- Grilled sardines anywhere in Alfama
- Custard tarts in Chiado, warm, with cinnamon. Then try my own: [[Pastéis de nata]]
- A bifana at the market for lunch

Back to the [[Lisbon & Porto trip]]""", []),

    ("Packing list", "Travel", ["portugal"], 60 * 24 * 5, False, """\
Carry-on only for Lisbon and Porto ([[Constraints help]]).

- [ ] Walking shoes, the broken-in ones
- [ ] Light rain jacket and layers
- [ ] Plug adapter (type F)
- [x] Kindle with [[The Overstory]]
- [ ] Euros for the trams""", []),

    ("Meal plan", "Kitchen", ["recipes"], 60 * 24 * 1 + 500, False, """\
## This week
- Mon: [[Weeknight dal]]
- Tue: leftovers and flatbreads
- Wed: tomato and white bean soup
- Thu: out with Sam
- Fri: pizza on the sourdough ([[Sourdough schedule]])

Shopping: check [[Pantry staples]] first.""", []),

    ("Sourdough schedule", "Kitchen", ["recipes"], 60 * 24 * 6, False, """\
- 08:00 feed the starter
- 12:00 mix, rest for an hour
- 13:00 salt, then four sets of folds
- 18:00 shape, fridge overnight
- 08:00 bake at 250°C, 20 min lid on, 25 off

One of my [[Small habits compound]] habits. Flour is on [[Pantry staples]].""", []),

    ("Pantry staples", "Kitchen", ["recipes"], 60 * 24 * 9, False, """\
Keep two of each:

- Red lentils, chickpeas, white beans
- Coconut milk, tinned tomatoes
- Bread flour, rye for the starter
- Cumin, turmeric, smoked paprika
- Lemons, garlic, ginger""", []),

    ("Link, don't file", "Ideas", ["ideas"], 60 * 24 * 6 + 300, False, """\
Folders ask *where does this go?* Links ask **what does this remind me of?** The second question is the useful one.

From [[How to Take Smart Notes]]. Works with [[Evergreen notes]].""", []),

    ("Attention is scarce", "Ideas", ["ideas"], 60 * 24 * 8, False, """\
Every app wants a slice of it. Time can be planned; attention has to be **protected**.

- Phone in the other room for the [[Deep work ritual]]
- Fewer inputs, better ones: the [[Reading list]]
- Echoes [[Four Thousand Weeks]] and [[Slow productivity]]""", []),

    ("Slow productivity", "Ideas", ["ideas"], 60 * 24 * 10, False, """\
Do fewer things, work at a natural pace, care about the quality.

Three projects at once, not eight. Same for the [[Q1 roadmap]].

See [[Small habits compound]] and [[Attention is scarce]].""", []),

    ("Small habits compound", "Ideas", ["ideas"], 60 * 24 * 11, False, """\
Ten minutes a day is sixty hours a year. **Consistency beats intensity.**

- A daily note every morning
- Feed the starter before coffee ([[Sourdough schedule]])
- Water the balcony on the way out ([[Balcony garden]])""", []),

    ("Deep work ritual", "Ideas", ["ideas"], 60 * 24 * 12, False, """\
Same place, same time, same tea.

1. Close everything except Haven
2. Write the one question for the session at the top
3. 90 minutes, then a walk ([[Walk to think]])

Based on [[Deep Work]].""", []),

    ("Walk to think", "Ideas", ["ideas"], 60 * 24 * 13, False, """\
Stuck problems loosen on a walk. Take only the question, write the answer down after.

Linked: [[Write to think]], [[Constraints help]]""", []),

    ("Constraints help", "Ideas", ["ideas", "writing"], 60 * 24 * 14, False, """\
A blank page is harder than a narrow brief. Small, fixed limits make starting easier.

- 300 words, one idea
- One pot for dinner ([[Weeknight dal]])
- Carry-on only ([[Packing list]])

[[A Pattern Language]] is a whole book of good constraints.""", []),

    ("How to Take Smart Notes", "Reading", ["books", "writing"], 60 * 24 * 16, False, """\
Sönke Ahrens · ★★★★★

The slip-box method in plain words: fleeting notes, reading notes, permanent notes. The value is in the **links between notes**, not in the pile.

Led to [[Evergreen notes]] and [[Link, don't file]].""", []),

    ("Deep Work", "Reading", ["books"], 60 * 24 * 20, False, """\
Cal Newport · ★★★★

Long stretches of focus are rare, so they're valuable. Best idea for me: plan the shallow work so it can't leak into everything.

Turned into my [[Deep work ritual]].""", []),

    ("Bird by Bird", "Reading", ["books", "writing"], 60 * 24 * 25, False, """\
Anne Lamott · ★★★★★

Short assignments. Bad first drafts. Take it one small piece at a time.

Lives on in [[Write to think]].""", []),

    ("A Pattern Language", "Reading", ["books"], 60 * 24 * 30, False, """\
Christopher Alexander · dipping in

Light on two sides of every room. A window place to sit. I want both for the corner of the [[Balcony garden]].

Also [[Constraints help]].""", []),

    ("The Overstory", "Reading", ["books"], 60 * 24 * 2 + 900, False, """\
Richard Powers · reading now

Nine people and the trees that tie them together. A slow start, then it grabs you. Saving the rest for the train in Portugal: [[Douro valley day]].""", []),

    ("Q1 roadmap", "Work", [], 60 * 24 * 5 + 200, False, """\
# Q1 roadmap
Three things, not eight ([[Slow productivity]]).

1. **Onboarding**: ship the one-screen version
2. Search that finds things
3. iPad layout

Parked: themes, sharing.

From the [[Harbor kickoff]].""", []),

    ("November retro", "Work", ["meetings"], 60 * 24 * 1 + 120, False, """\
## Went well
- Clear decisions at the [[Harbor kickoff]]
- Five interviews in one week

## To change
- Fewer meetings on Mondays
- Write decisions down the same day""", []),

    ("Balcony garden", "Home", ["garden"], 60 * 24 * 8 + 500, False, """\
South-west, about five hours of sun.

- Basil, thyme and rosemary in the long trough
- Cherry tomatoes need a bigger pot in spring
- Water on the way out, every morning
- A bench by the window, idea from [[A Pattern Language]]""", []),

    ("Gift ideas", "Home", [], 60 * 24 * 9 + 300, False, """\
- Mum: the blue linen apron, size M
- Sam: a second copy of [[Bird by Bird]]
- Lena: something from Lisbon
- Dad: seeds for the allotment""", []),
]


def daily_title_and_body(today):
    # DailyNoteService: title "Daily Note — <EEEE, MMM d, yyyy>", template # date / ## Tasks / ## Notes / ## Reflections
    day = f"{today:%A}, {today:%b} {today.day}, {today.year}"
    title = f"Daily Note — {day}"
    body = f"""# {day}

## Tasks
- [x] Send Priya the interview summary
- [ ] Book the Douro train
- [ ] Feed the starter tonight

## Notes
Roadmap call moved to Thursday. Summary is in [[User interviews]]. Dal again tonight: [[Weeknight dal]].

## Reflections
Walked to the river at lunch. Clearer afternoon.
"""
    return title, body


# --- MarkdownStripper.stripMarkdown, ported -------------------------------------------------

def strip_markdown(text):
    r = re.sub(r"^#{1,6}\s+", "", text, flags=re.M)
    r = re.sub(r"\*{1,3}", "", r)
    r = r.replace("~~", "").replace("`", "")
    r = re.sub(r"\[([^\]]+)\]\([^\)]+\)", r"\1", r)
    r = r.replace("[[", "").replace("]]", "")
    r = re.sub(r"- \[[ xX]\]\s?", "", r)
    r = re.sub(r"^\s*[-*+]\s+", "", r, flags=re.M)
    return r.strip()


def wiki_targets(text):
    return [m.strip() for m in re.findall(r"\[\[([^\]]+)\]\]", text)]


def iso(t):
    # ISO8601DateFormatter with .withInternetDateTime + .withFractionalSeconds, UTC
    return t.astimezone(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.") + f"{t.microsecond // 1000:03d}Z"


SCHEMA = [
    """CREATE TABLE IF NOT EXISTS notes (id TEXT PRIMARY KEY NOT NULL, title TEXT NOT NULL DEFAULT '',
       body_html TEXT NOT NULL DEFAULT '', body_plaintext TEXT NOT NULL DEFAULT '', is_pinned INTEGER NOT NULL DEFAULT 0,
       is_deleted INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)""",
    "CREATE VIRTUAL TABLE IF NOT EXISTS notes_fts USING fts5(note_id UNINDEXED, title, body_plaintext)",
    """CREATE TABLE IF NOT EXISTS tasks (id TEXT PRIMARY KEY NOT NULL, note_id TEXT NOT NULL, text TEXT NOT NULL DEFAULT '',
       is_completed INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL,
       updated_at TEXT NOT NULL, FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE)""",
    """CREATE TABLE IF NOT EXISTS links (source_note_id TEXT NOT NULL, target_note_id TEXT NOT NULL, link_text TEXT NOT NULL,
       PRIMARY KEY (source_note_id, target_note_id, link_text),
       FOREIGN KEY (source_note_id) REFERENCES notes(id) ON DELETE CASCADE,
       FOREIGN KEY (target_note_id) REFERENCES notes(id) ON DELETE CASCADE)""",
    """CREATE TABLE IF NOT EXISTS sync_log (id INTEGER PRIMARY KEY AUTOINCREMENT, entity_type TEXT NOT NULL,
       entity_id TEXT NOT NULL, operation TEXT NOT NULL, timestamp TEXT NOT NULL, synced_at TEXT)""",
    "CREATE TABLE IF NOT EXISTS app_settings (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)",
    "INSERT OR IGNORE INTO app_settings (key, value) VALUES ('sync_enabled', 'false')",
    "INSERT OR IGNORE INTO app_settings (key, value) VALUES ('sync_server_url', '')",
    "INSERT OR IGNORE INTO app_settings (key, value) VALUES ('last_sync_timestamp', '')",
    "INSERT OR IGNORE INTO app_settings (key, value) VALUES ('theme_mode', 'system')",
    """CREATE TABLE IF NOT EXISTS folders (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0,
       created_at TEXT NOT NULL, updated_at TEXT NOT NULL)""",
    "CREATE TABLE IF NOT EXISTS tags (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL UNIQUE, created_at TEXT NOT NULL)",
    """CREATE TABLE IF NOT EXISTS note_tags (note_id TEXT NOT NULL, tag_id TEXT NOT NULL, PRIMARY KEY (note_id, tag_id),
       FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE, FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE)""",
]


def columns(con, table):
    return {row[1] for row in con.execute(f"PRAGMA table_info({table})")}


def ensure_schema(con):
    for sql in SCHEMA:
        con.execute(sql)
    # DatabaseManager.runMigrations()
    if "folder_id" not in columns(con, "notes"):
        con.execute("ALTER TABLE notes ADD COLUMN folder_id TEXT REFERENCES folders(id) ON DELETE SET NULL")
    if "position" not in columns(con, "notes"):
        con.execute("ALTER TABLE notes ADD COLUMN position INTEGER NOT NULL DEFAULT 0")
    if "color" not in columns(con, "folders"):
        con.execute("ALTER TABLE folders ADD COLUMN color TEXT")


def seed(db_path, today, now):
    con = sqlite3.connect(db_path)
    con.execute("PRAGMA foreign_keys = ON")
    ensure_schema(con)
    for table in ("note_tags", "tags", "tasks", "links", "notes_fts", "notes", "folders", "sync_log"):
        con.execute(f"DELETE FROM {table}")

    folder_ids = {}
    for pos, (name, color) in enumerate(FOLDERS):
        fid = str(uuid.uuid4()).upper()
        folder_ids[name] = fid
        stamp = iso(now - dt.timedelta(days=60 - pos))
        con.execute("INSERT INTO folders (id, name, position, created_at, updated_at, color) VALUES (?,?,?,?,?,?)",
                    (fid, name, pos, stamp, stamp, color))

    tag_ids = {}
    notes = []
    for title, folder, tags, minutes, pinned, body, tasks in NOTES:
        if title == "DAILY":
            title, body = daily_title_and_body(today)
        notes.append((title, folder, tags, minutes, pinned, body, tasks))
    # List order = position: pinned first, then most recently edited.
    notes.sort(key=lambda n: (not n[4], n[3]))

    titles = {n[0].lower(): n[0] for n in notes}
    note_ids = {n[0]: str(uuid.uuid4()).upper() for n in notes}

    for position, (title, folder, tags, minutes, pinned, body, tasks) in enumerate(notes):
        nid = note_ids[title]
        updated = now - dt.timedelta(minutes=minutes)
        created = updated - dt.timedelta(days=2, hours=3)
        plain = strip_markdown(body)
        con.execute(
            "INSERT INTO notes (id, title, body_html, body_plaintext, is_pinned, is_deleted, created_at, updated_at, folder_id, position)"
            " VALUES (?,?,?,?,?,0,?,?,?,?)",
            (nid, title, body, plain, 1 if pinned else 0, iso(created), iso(updated),
             folder_ids.get(folder) if folder else None, position))
        con.execute("INSERT INTO notes_fts (note_id, title, body_plaintext) VALUES (?,?,?)", (nid, title, plain))
        for tag in tags:
            if tag not in tag_ids:
                tag_ids[tag] = str(uuid.uuid4()).upper()
                con.execute("INSERT INTO tags (id, name, created_at) VALUES (?,?,?)",
                            (tag_ids[tag], tag, iso(now - dt.timedelta(days=50))))
            con.execute("INSERT OR IGNORE INTO note_tags (note_id, tag_id) VALUES (?,?)", (nid, tag_ids[tag]))
        for tpos, (text, done) in enumerate(tasks):
            con.execute("INSERT INTO tasks (id, note_id, text, is_completed, position, created_at, updated_at)"
                        " VALUES (?,?,?,?,?,?,?)",
                        (str(uuid.uuid4()).upper(), nid, text, 1 if done else 0, tpos, iso(created), iso(updated)))

    # Links, resolved the way NoteRepository.rebuildLinks does: case-insensitive title match, no self-links.
    missing = []
    link_count = 0
    for title, *_rest in notes:
        body = _rest[4]
        for target in wiki_targets(body):
            real = titles.get(target.lower())
            if real is None:
                missing.append((title, target))
                continue
            if real == title:
                continue
            cur = con.execute("INSERT OR IGNORE INTO links (source_note_id, target_note_id, link_text) VALUES (?,?,?)",
                              (note_ids[title], note_ids[real], target))
            link_count += cur.rowcount
    if missing:
        con.rollback()
        sys.exit(f"unresolved links: {missing}")

    con.execute("UPDATE app_settings SET value = 'system' WHERE key = 'theme_mode'")
    con.commit()
    con.execute("PRAGMA wal_checkpoint(TRUNCATE)")
    con.close()
    print(f"seeded {len(notes)} notes, {len(FOLDERS)} folders, {len(tag_ids)} tags, "
          f"{sum(len(n[6]) for n in notes)} tasks, {link_count} links into {db_path}")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("db", help="path to the simulator app's Documents/haven.sqlite")
    p.add_argument("--today", help="YYYY-MM-DD for the daily note title (default: today on this Mac)")
    args = p.parse_args()
    today = dt.date.fromisoformat(args.today) if args.today else dt.date.today()
    # Real time, so the list's relative dates ("42 min", "2 days") read right on the device.
    now = dt.datetime.now().astimezone()
    seed(args.db, today, now)


if __name__ == "__main__":
    main()
