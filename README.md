# notify_edit

Reads macOS notifications, lets you change them in `edit(n)`, and can post an edited
copy (`[Edited] …`) and/or speak text aloud. The original notification always stays.

Verified on macOS 15/26 behavior only; macOS 27 is untested.

## Files

| File | Purpose |
|---|---|
| `notify_edit.py` | The app. Your rules live in `edit(n)`. |
| `start_notify_edit.command` | Double-click launcher for `notify_edit.py`. |
| `dump_notifications.py` | Dumps database records + on-screen alerts to a spreadsheet (Numbers). |
| `safari_test/` | Local page that fires Safari notifications on demand. |

`intercept*.py`, `watch_alerts.py`, `dump_*.applescript` are superseded. Don't run them alongside `notify_edit.py`.

## Setup (once)

1. `python3 --version` (3.8+). No packages needed.
2. System Settings → Privacy & Security, for the app that runs the script (Terminal or VS Code), then restart that app:
   - **Full Disk Access** (reads the notification database)
   - **Accessibility** (reads alerts on screen, e.g. Tractive)
3. System Settings → Notifications → **Script Editor**: allow (edited banners are posted by `osascript`).
4. Custom sounds (optional): put `.aiff` files in `~/Library/Sounds`, referenced by name without extension.

## Use

```bash
python3 notify_edit.py           # normal: one line per edit
python3 notify_edit.py --debug   # received vs. edited, raw record, executed scripts
```

Or double-click `start_notify_edit.command` (first: `chmod +x start_notify_edit.command`;
if blocked: `xattr -d com.apple.quarantine start_notify_edit.command`).
It searches `SEARCH_DIRS` (top of the file) for `notify_edit.py`. Ctrl+C stops it. Run only one copy.

## Editing rules: `edit(n)`

`edit(n)` runs once per notification. Change fields on `n`; if anything changed, an edited notification is posted.

| Field | Meaning |
|---|---|
| `n.title`, `n.subtitle`, `n.body` | Texts (read/write) |
| `n.sound` | Sound of the edited banner (default `Frog`) |
| `n.speech` | Text spoken with `say`; replaces the sound |
| `n.no_edit = True` | No `[Edited]` banner; speech still spoken |
| `n.send = False` | Ignore completely (no banner, no speech); `True` forces a post |
| `n.app` | `reminders`, `news`, `firefox`, `safari`, `applescript`, `system`, `unknown` (screen alerts), or raw id |
| `n.site` | Host of a Safari website notification |
| `n.source` | `db` or `screen` |
| `n.text`, `n.matches(regex)` | Case-insensitive text tests |
| `n.app_id`, `n.raw` | Raw database id / full record (rarely needed) |

Also: `timestamp()` (e.g. `Wed 3:45 PM`), `write(msg)` (appends to `/tmp/notifier-interceptor.log`),
`BLACKLIST` (strings; matching notifications are skipped), `APP_NAMES` (friendly app names).

## How it sees notifications

- **db**: records in the Notification Center database (most apps, Safari/Firefox page notifications, `osascript`).
- **screen**: alerts read from the UI. Needed for Tractive, which is never recorded in the database.
  Handled about 2 s after appearing (the database source goes first). Works only while the alert is visible and the screen is unlocked.

## Test

1. Start `python3 notify_edit.py --debug`. Expect `Watching (db on, screen on)`. A permission message means step 2 of Setup is missing.
2. In another terminal, simulate Tractive (change the text each time; identical repeats can merge):
   ```bash
   osascript -e 'display notification "Test entered the virtual fence" with title "🏠 Back In Safe Zone"'
   osascript -e 'display notification "Test left the virtual fence" with title "🏠 Out of Safe Zone"'
   ```
   Expect `spoken … (says 'Entering Yard')` / `'Leaving Yard'`, the voice, and a line in `/tmp/notifier-interceptor.log`.
3. Other apps: trigger a Reminders alert. `--debug` shows `RECEIVED` / `EDITED`. To see an edited banner, set `n.no_edit = False` and add a rule, e.g. `n.body = "Body:  " + n.body`.
4. Safari website notifications:
   ```bash
   cd safari_test && python3 -m http.server 8000
   ```
   Open `http://localhost:8000` in Safari, click **Allow notifications**, then a send button.
   Expect `[_web_center_:web.localhost]` in the output. (Open it via `http://`; `file://` can't use service workers.)
5. Inspect what macOS records: `python3 dump_notifications.py` (opens a spreadsheet with a *Database* and a *UI alerts* sheet). Use it to find the app id or text to match.

## Troubleshooting

| Symptom | Check |
|---|---|
| Nothing printed for a notification | Not in the database and not on screen long enough. Run `dump_notifications.py`; ensure its style isn't *None* in System Settings → Notifications. |
| Startup says database/screen disabled | Full Disk Access / Accessibility for the app running the script, then restart that app. |
| Edited banner never appears | Script Editor notifications allowed? Focus mode off? `n.no_edit` is `True`? |
| Doubled edits | More than one copy (or an old script) is running. |
| Repeated identical test not caught | Use different text, or dismiss the previous alert first. |
