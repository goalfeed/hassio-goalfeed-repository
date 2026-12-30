# Changelog

## Unreleased
- Goalfeed 1.0.57
- Goalfeed 1.0.56
- The image build checks the sha256 of the Goalfeed release archive and
  fails on a mismatch
- A teams option with no valid team codes is now skipped with a warning
  instead of passing an empty value to Goalfeed
- Goalfeed 1.0.55: security and dependency updates (built with Go 1.26,
  fixes all open Go module alerts and the web page's axios alerts)
- Goalfeed 1.0.54: IIHF support works again, following the 2027 World Junior
  Championship through the IIHF game-center feed
- Added the `iihf_teams` option (comma-separated IIHF country codes, for
  example CAN,USA) to watch IIHF teams
- Added the `broadcast_delay_seconds` option, which holds back goal events
  and sensor updates so they line up with your TV or stream (default 0, off)

## 1.0.31-2 (16-12-2025)
- Updated supported architectures to match Home Assistant builder (aarch64, amd64)
- Removed deprecated architecture support (armhf, armv7, i386)
- Migrated from config.yaml to config.json format
