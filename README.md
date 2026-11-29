# nocturne-relay

The Listen Together and device-link relay for Nocturne Music (desktop) and Nocturne Mobile, at `wss://sync.amritesh.net`.

It runs [Limusic](https://github.com/SimoHypers/limusic)'s own relay, `crates/sync-server`, unchanged. This repo only holds the build and deploy files. Running the same relay as Limusic keeps the protocol identical, so Nocturne and Limusic devices can share rooms; a room on another relay is joined with a `CODE@host` invite.

The relay passes small playback control messages between devices. Audio never goes through it: every device streams its own. It keeps rooms in memory only, so a restart drops open rooms, and clients reconnect on their own. Device links survive restarts, because each device holds its link's secret.

## Deploy (Render, free plan)

1. Render dashboard, **New +**, **Blueprint**, then point it at this repo. `render.yaml` creates a free Docker web service named `nocturne-relay`.
2. Once it's live, open the service's **Settings**, **Custom Domains**, and add `sync.amritesh.net`. Render shows the target, `nocturne-relay.onrender.com` (or similar).
3. In Cloudflare DNS for amritesh.net, add `CNAME sync -> <that target>`, with the proxy **off** (DNS only), so Render can issue the certificate.

The free plan sleeps after 15 minutes with no traffic. Clients ping every 25-60 s, so it stays up while anyone is connected, and takes about a minute to wake after it has slept.

## Update

Change `LIMUSIC_COMMIT` in the `Dockerfile` to a newer upstream commit and push; Render redeploys. Check the upstream changes to `crates/listen-protocol` first, since the Nocturne apps must speak the same protocol.

## License

GPL-3.0, as is the Limusic relay it builds.
