# Ready Timer

A backwards-planned routine timer for ADHD time blindness. Single-file web app — no build, no dependencies, no account. Works in Safari on iPhone/iPad and Chrome/Safari/Edge on Mac. Can be installed to the Home Screen / Dock like a native app.

## The idea

You set a **goal time** (e.g. 8:30 — out the door) and list the activities that get you there with how long each takes. The app calculates **backwards** from the goal and shows exactly when each activity should start and end. While running, it pulls you back from distraction with:

- a **sound + flash + full-screen alert** at the start of each activity and at **halfway** through it
- **huge text** on screen: current activity, % through it, time remaining, and time to goal

## Run screen

```
                                ← spacer, one GOAL line tall

GOAL 8:30 AM              42.3 min to goal
ETA 8:27 AM                     ← projected finish; green on/ahead, red behind

WAKE UP & OUT OF BED            ← current activity, huge
42 secs                         ← remaining, huge (amber < 1 min, red when over)

[✓ DONE] [+1] [-1] [■ END]      ← four equal buttons

Activity        Start     End       State
Wake up…        7:27 AM   7:37 AM   ▶ NOW
Shower          7:37 AM   7:52 AM   …
```

## Key behaviours

- **ETA** under the goal is the projected finish at the current pace: green while it lands in the goal's minute or earlier, red once it has slipped past it. The **original goal time stays on screen** as the target.
- **Finishing an activity early** pulls every later activity (and the ETA) earlier again — that's how you catch up after dawdling.
- **+1 / -1** move the whole remaining schedule (and the ETA) a minute later or earlier.
- **Fireworks** burst across the screen when ✓ DONE lands before that activity's own scheduled end — judged per task, not against the overall schedule. Finishing a task late never gets fireworks, however far ahead of the plan the rest of the routine is.
- **Finishing is always explicit.** When an activity's time runs out the app does **not** move on: the activity stays current, the countdown goes into red overtime (`+2 mins & 10 secs`), a full-screen "WRAP UP" alert fires (then a reminder every 30 s) until she taps ✓ DONE. All later activities and the finish time slide in real time — "this pace: 8:41 AM (11:12 late)" — so the cost of dawdling is always visible.
- Screen-title shows the current activity's end time, so it's visible at a glance in tabOverview/switcher.
- The run **survives a page reload** (all scheduling is absolute wall-clock time).
- Keep-screen-on: the app holds a **Screen Wake Lock** and additionally plays a hidden 1-px silent looping video — the video is the reliable path on iOS, where the Wake Lock API is flaky (silently ignored in Low Power Mode). Both start on Start and stop when the routine ends. Still not bulletproof: locking the phone manually or force-quitting always wins, and a locked phone can't play the alerts (web apps get no background audio on iOS).
- Everything persists in `localStorage`.

## Alerts & sound on iOS

- Sound plays at **media volume** (turn it up with the volume buttons while the app is open) — the ringer switch does not mute web apps.
- There is **no spoken voice** any more: alerts are visual (full-screen text, flash) plus the beep. Speech was removed along with its switch and voice picker.
- Alerts also flash the whole screen and vibrate (where supported).
- Install it: Safari → Share → **Add to Home Screen**. It then runs full-screen like an app.

### Troubleshooting: the home-screen icon is just a bookmark

A Home-Screen icon that opens the server URL instead of the app means the service
worker never registered — **offline install requires a secure context**
(`https://…` or `http://localhost`). Plain `http://192.168.1.136:…` silently
degrades to a bookmark. The app now detects this and shows a ⚠ note on the plan
screen. Fix: serve over HTTPS (GitHub Pages, Let's Encrypt on the host, or a
self-signed cert + trust profile), or on the host machine use
`http://localhost:8123`. Then open the page, confirm the note says
"✓ Offline ready", and redo Add to Home Screen.

## DEMO mode

Removed (was a 20×-speed test button). For testing, temporarily shrink the activity durations instead.

## Run it

```bash
cd ~/projects/ready-timer
python3 -m http.server 8123
# open http://<this-machine's-LAN-IP>:8123 on the iPhone/Mac
```

Any static server works. **The server is only the install/update doorway** — once a device has the app (Home Screen install, or a downloaded `index.html`), the timer runs fully offline with no server. Start the server again whenever you want to install on a new device or push app updates.

Files:

- `index.html` — the entire app (HTML+CSS+JS)
- `manifest.json`, `sw.js`, `icons/` — installability (offline cache, icon)
- `qa/cdp.py` + `qa/shots/` — CDP test driver and QA screenshots

## QA log (verified by automated browser tests, Sep 2026)

- Plan view: backwards schedule preview correct (08:30 goal − 60 min → 7:30 start), >2h-away goal guard works
- Alerts: halfway overlay fires once per activity; overtime alert at 0 then every 60 s until ✓ DONE
- Overtime: activity stays current, later activities and ETA slide with the clock
- Early finish: ETA pulled earlier, green; behind → red, banner flips ahead/behind correctly
- +1 / -1 move the projected finish by exactly 60 s each
- Fireworks on an on-schedule ✓ DONE and on an on-time finish; none on a late finish
- Late start: anchors to now, announces the late pace
- Reload mid-run: restores the exact same schedule and progress
- Zero JS errors across all runs