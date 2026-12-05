# Roadmap

## Where we are

v0.1.7 released 2026-12-05 (marketplace review: a saved API key stays with its address). v0.1.6
the same day (marketplace review: paste through a capped wl-paste). v0.1.5 the
same day (download count as a corner badge on the bar icon). v0.1.4 the same day (marketplace review: each batch of API keys gets its own
header files; text fields guarded against clipboard reads). Listed on the Omarchy
marketplace since 2026-11-18; later versions go through a verify request there. Installs
with `omarchy plugin add`; the Omarchy menu entries were dropped. Reads Sonarr, Radarr and
Lidarr; the only write path is the `omaservarr-add` agent skill.

## Next, in order

1. Check every tab against real Sonarr, Radarr and Lidarr data and fix what the fixtures
   in `tests/` got wrong.
2. Translations: move the panel strings into `i18n/en.json`.

## Ideas, not scheduled

- Prowlarr and a download client (SABnzbd, qBittorrent) for speeds.
- Add and search from the panel instead of only from the agent skill.
- Poster art in the Upcoming and Library tabs.

## Standing constraints

- The panel and the service only read. Anything that changes a library needs an explicit
  confirmation.
- API keys stay in the mode-600 connection file and header files; never in a process
  listing, a log or the bar config.
- Text from a server is untrusted: plain text in the UI, separate arguments in commands.
