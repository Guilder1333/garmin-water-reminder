# Development Plan: Water Reminder (fenix 7 Pro)

Goal: a Connect IQ app that reminds you to drink water and counts the amount.
Target: `fenix7pro`, Connect IQ SDK 9.3.1, Monkey C.

## Status

- [x] M0: Hello World builds and runs on the real device
- [~] M1 + M2: code written and builds; needs testing on the watch
- [~] M3: background reminder code written and builds; needs testing on the watch (interval 60 min, 08:00 to 22:00, hard-coded defaults until M4)
- [~] M4: on-watch settings menu (UP/Menu) and Garmin Connect settings, builds; needs testing on the watch
- [ ] M5: skipped for now (optional; own storage is enough)
- [ ] M6: polish, release

## M1: Water intake UI (ml)

- Show today's intake in ml and the daily goal (e.g. `750 / 2000 ml`), plus a progress arc around the screen edge.
- 4 touch buttons in the middle of the round screen (2x2 grid, kept inside the circle), each adds its own configured amount. Defaults: 100, 200, 300, 500 ml. Labels show the amount.
- Physical buttons:
  - UP / Menu: open the settings menu (see M4).
  - START: add the default amount.
  - DOWN: remove the last added amount (undo, can step back through several additions).
  - BACK: exit.
- The default amount is a separate setting (default 250 ml), not tied to the 4 buttons.
- Haptic tick on add (`Attention.vibrate`).
- Done when: the ml total updates on screen and works in the simulator and on the watch.

## M2: Persistence

- Save total ml, a history stack of today's additions (for undo) and date with `Application.Storage`.
- Reset the count on the first launch of a new day (compare stored date, local time).
- Store the settings: 4 button amounts (ml), default amount (ml), daily goal (ml, default 2000).
- Done when: the ml total survives closing and reopening the app, and resets after midnight.

## M3: Reminders

- Reminder interval and active hours (e.g. every 60 min, 08:00 to 22:00), kept as constants first.
- Background service (`:background`) with `Background.registerForTemporalEvent` (minimum 5 min interval).
- On trigger: `Attention.vibrate`, plus `Background.requestApplicationWake` so the user sees the prompt.
- Skip the reminder outside active hours or when the goal is already reached. The reminder text can show the remaining amount (e.g. `1250 ml to go`).
- Done when: the watch buzzes on schedule with the app closed.

## M4: Settings

- On-watch settings menu (UP / Menu) using `WatchUi.Menu2`: daily goal, the 4 button amounts, default amount, reminder interval, active hours. Number entry via a picker (`WatchUi.Picker`) or +/- steps.
- Settings are also exposed in `settings.xml` and `properties.xml`, so they are editable in Garmin Connect: daily goal (ml), the 4 button amounts (ml), default amount (ml), interval, active hours.
- Replace the M3 constants with these properties.

## M5: Activity recording (optional)

- `ActivityRecording` session so it is saved to Garmin Connect.
- Custom FIT field for water amount (ml).
- Decide whether this is worth it, since a plain app with its own storage may be enough.

## M6: Polish and release

- Layout checks on the round fenix 7 Pro screen, icon, strings.
- Optional: more devices in the manifest, store submission.

## Risks and open questions

- Background wake limits: temporal events have a 5-minute minimum, and the OS may delay them.
- Background memory limit is small, so keep the background code minimal.
- Does the Connect IQ app need to be open for `requestApplicationWake` to prompt? Verify on the device early in M3.
- A signing key is kept at `~/.Garmin/ConnectIQ/developer_key.der`. Back it up, because a store release needs the same key.

## Build and deploy

```
SDK=~/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.3.1-2026-12-07-7ab200325
$SDK/bin/monkeyc -d fenix7pro -f monkey.jungle -o bin/WaterReminder.prg -y ~/.Garmin/ConnectIQ/developer_key.der
```

Copy `bin/WaterReminder.prg` to `GARMIN/Apps/` on the watch over MTP.
