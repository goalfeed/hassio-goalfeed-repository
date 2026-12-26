# Home Assistant Add-on: Goalfeed

Goalfeed watches live games for the teams you care about and fires a Home Assistant
event the moment your team scores, so an automation can blow the goal horn and flash
the lights in your team's colours.

## About

Goalfeed polls the same unofficial, undocumented public score APIs your browser already
talks to when you check the score (nothing scraped, nothing paid for), and turns score
changes into a Home Assistant event. It also ships a small web UI (scoreboard, team
manager, event feed) and a REST/WebSocket API, reachable from the Home Assistant sidebar
or directly on port 8080.

**Leagues configurable through this add-on's Configuration tab: MLB, NHL and IIHF.**
IIHF covers IIHF tournaments such as the World Juniors; Goalfeed follows the 2027 World
Junior Championship by default. CFL and NFL client code exists in the underlying
Goalfeed service, but neither league is offered in this add-on's Configuration tab or
listed as supported. See [Limitations](#limitations-and-known-issues) below.

There is no EPL/soccer support of any kind.

## Installation

1. In Home Assistant, go to **Settings → Add-ons → Add-on Store**, open the **⋮** menu in
   the top right, choose **Repositories**, and add:

   ```text
   https://github.com/goalfeed/hassio-goalfeed-repository
   ```

   (Or use the "Add repository to my Home Assistant" badge on the
   [repository's README](https://github.com/goalfeed/hassio-goalfeed-repository) to do
   this in one click.)
2. Find **Goalfeed** in the Add-on Store and click **Install**.
3. Switch to the **Configuration** tab, enter the team codes you want (see below), and
   save.
4. Start the add-on. It runs in web mode on port 8080 with the Home Assistant Supervisor
   auto-detected — you do not need to set a Home Assistant URL or access token; the
   add-on talks to Home Assistant directly through the Supervisor API.
5. Check the **Log** tab to confirm it started cleanly.

## Accessing the web UI

Once the add-on is running, open its web interface either:

- from the Home Assistant **sidebar** — Goalfeed appears there via ingress, or
- directly at `http://homeassistant.local:8080` (or your Home Assistant host's address).

The web UI has a live scoreboard, a per-league team manager, an event feed, an
application-log viewer, and a Home Assistant connection status panel.

## Configuration

**Note**: _Remember to restart the add-on when the configuration is changed._

```yaml
nhl_teams: "TOR,WPG"
mlb_teams: "TOR,NYY"
iihf_teams: "CAN"
test_goals: false
broadcast_delay_seconds: 0
```

### Option: `nhl_teams`

A comma-separated list of two-or-three-letter NHL team codes to watch, e.g. `TOR`, `WPG`,
`MTL`. Leave empty to watch no NHL teams.

### Option: `mlb_teams`

A comma-separated list of two-or-three-letter MLB team codes to watch, e.g. `NYY`, `TOR`,
`BOS`. Leave empty to watch no MLB teams.

### Option: `iihf_teams`

A comma-separated list of three-letter IIHF country codes to watch in IIHF tournaments
such as the World Juniors, e.g. `CAN`, `USA`, `SWE`. Leave empty to watch no IIHF teams.
Goalfeed follows the 2027 World Junior Championship by default. Takes effect from add-on
version 1.0.54.

> **Note:** each teams option is filtered down to two-or-three-character alphanumeric
> codes before it is passed to Goalfeed. An option with no valid code left is skipped
> with a warning in the log. The underlying Goalfeed service supports a `*` wildcard to
> watch every team in a league when configured through its own `config.yaml` or
> environment variables, but `*` does not pass through this add-on — enter explicit team
> codes here.

### Option: `test_goals`

When `true`, Goalfeed fires a synthetic `goal` event once a minute, so you can build and
test automations without waiting for a real game. Turn this off once you're done
testing — remember to restart the add-on after changing it.

### Option: `broadcast_delay_seconds`

Hold back everything Goalfeed sends to Home Assistant (goal events and sensors) by this
many seconds, so your lights don't go off before the goal is on your TV or stream. 0
turns it off; the maximum is 900 (15 minutes). Measure it once: note when the goal light
fires and when the goal appears on screen, and use the difference. Takes effect from
add-on version 1.0.53; earlier versions ignore it (default: 0).

**Watching CFL or NFL teams:** the add-on's Configuration tab has no `cfl_teams` or
`nfl_teams` option, and neither league is listed as supported. See
[Limitations](#limitations-and-known-issues).

## What fires, and what it looks like

Every event Goalfeed sends to Home Assistant — real goals, period-start notices, and test
goals alike — arrives as the **same Home Assistant event type: `goal`**. Filter your
automations on the event data (`teamCode`, `leagueId`), not on the event type.
NHL goals additionally fire a separate `goalfeed_goal` event with extra detail; the
`goal` event is unchanged by it.

The `goal` event payload is a flattened JSON object with (at minimum) these fields:

```json
{
  "id": "…",
  "teamCode": "WPG",
  "teamName": "Winnipeg Jets",
  "opponentCode": "TOR",
  "opponentName": "Toronto Maple Leafs",
  "leagueId": 1,
  "leagueName": "NHL",
  "gameCode": "…",
  "period": 2,
  "gameState": { "home": { "...": "..." }, "away": { "...": "..." }, "status": "active" }
}
```

`leagueId` is `1` for NHL, `2` for MLB and `4` for IIHF. For IIHF, `teamCode` is the
country code, e.g. `CAN`.

Goal detection is a raw score diff, not a play-by-play feed: Goalfeed compares a watched
team's last-seen score to its current score and fires one `goal` event per point of
increase. For NHL, MLB and IIHF that's one event per goal or run, which is what you want.
When the add-on starts or picks up a game already in progress, the score on the board is
taken as the starting point, so no events fire for goals scored before that. For IIHF,
Goalfeed checks the score about every 30 seconds while a game is live, does not fire a
second time for a goal that was taken back and re-scored to the same score, and does not
fire for shootout goals (an overtime winner does fire).

## Example automation

A complete automation — goal horn plus a light flash — for the Winnipeg Jets:

```yaml
automation:
  - alias: "Goalfeed - Jets score"
    trigger:
      - platform: event
        event_type: goal
        event_data:
          teamCode: WPG
    action:
      - service: media_player.play_media
        target:
          entity_id: media_player.living_room_speaker
        data:
          media_content_id: /local/sounds/goal_horn.mp3
          media_content_type: music
      - service: light.turn_on
        target:
          entity_id: light.living_room
        data:
          color_name: blue
          flash: long
      - delay: "00:00:03"
      - service: light.turn_on
        target:
          entity_id: light.living_room
        data:
          color_name: white
```

For Canada at the World Juniors, use `teamCode: CAN` (and `leagueId: 4` if you also
watch an NHL or MLB team with the same code). Enable `test_goals` above and restart the
add-on to trigger an automation once a minute without waiting for a real game.

## API and WebSocket

Goalfeed also runs a REST API, a WebSocket feed, and Swagger docs on the same port as the
web UI (`8080` by default):

- `GET /api/games` — currently active games
- `GET /api/leagues` — current per-league watch configuration
- `GET /api/events` — recent goal/score events
- `GET /api/teams?leagueId=` — teams for a league
- `ws://<host>:8080/ws` — real-time WebSocket stream
- `http://<host>:8080/swagger/index.html` — full API reference

There is no authentication on this API. Browser cross-origin requests are only accepted
from localhost, without credentials. This is fine behind Home Assistant ingress or on a
trusted home network; see [SECURITY.md](../SECURITY.md) for why you should not expose it
directly to the internet.

## Troubleshooting

- **No goal events are firing.** Confirm the team code is correct (two or three letters,
  e.g. `WPG` not `Winnipeg`, `CAN` not `Canada`), that a game for that team is actually
  live, and that the add-on has been restarted since the last configuration change. Check
  the log for a warning that a teams option was skipped. Enable `test_goals` to confirm
  the Home Assistant event pipeline itself works, independent of any real game.
- **Goals arrive later than on TV, or earlier.** Check `broadcast_delay_seconds`. IIHF
  scores are checked about every 30 seconds.
- **The add-on can't reach Home Assistant.** This add-on auto-detects Home Assistant
  through the Supervisor, so there's normally nothing to configure. Check the add-on log
  and the web UI's Home Assistant status panel for connection errors.
- **I want to watch a CFL or NFL team.** Not available — see
  [Limitations](#limitations-and-known-issues); those leagues aren't exposed in this
  add-on's Configuration tab.
- **Still stuck?** Check the add-on's **Log** tab first, then open an issue — see
  [Support](#support) for which repository to use.

## Limitations and known issues

- **Only MLB, NHL and IIHF are configurable through this add-on's Configuration tab, and
  only those are listed as supported.** CFL and NFL client code exists in the Goalfeed
  binary, but neither league is listed as supported.
- **IIHF follows the 2027 World Junior Championship by default.** Other IIHF tournaments
  are a Goalfeed setting (`iihf.tournament_ids`) that this add-on does not expose.
- **There is no EPL/soccer support.** It exists only as an internal, unused identifier —
  never a real feature.
- **Goal detection is a raw score diff.** A single high-scoring play can fire multiple
  `goal` events in quick succession rather than one event describing the play. Debounce
  in your automation if this matters to you.
- **The Home Assistant event type is always `goal`**, for real goals, period-start
  notices, and test goals alike. Filter on `teamCode`/`leagueId` in your automation, not
  on event type.
- **All upstream sports data comes from unofficial, undocumented APIs** run by the
  leagues, federations and broadcasters themselves. Any of them can change shape or go
  away without notice, and Goalfeed has no fallback when that happens.
- **No authentication on the API.** Keep this add-on behind Home Assistant ingress / your
  home network — don't expose port 8080 to the internet.

## Support

- **Add-on packaging issues** (this repository, its `config.json`/`build.json`,
  installation into Home Assistant, the Docker image) — open an issue at
  [github.com/goalfeed/hassio-goalfeed-repository](https://github.com/goalfeed/hassio-goalfeed-repository/issues).
- **Everything else** — incorrect goal detection, missing leagues, the web UI, the API,
  Home Assistant event content — belongs to the main service and should be reported at
  [github.com/goalfeed/goalfeed](https://github.com/goalfeed/goalfeed/issues).
- General information and full documentation: [goalfeed.ca](https://goalfeed.ca)
