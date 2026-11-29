# AETHER external cosmetics relay (v1.1)
A dependency-free Node.js 22+ backend for consent-based cosmetic exchange. Deploy this directory as the service root. Start command: npm start. Health endpoint: GET /health. Configure RELAY_ADMIN_SECRET with a newly generated strong random secret on the host; keep it server-side. Use HTTPS through the host. Run npm test for the protocol test.

## API
All POST routes accept JSON and Authorization: Bearer TOKEN. Never distribute the deployment secret or room-admin token in a Roblox client.
- POST /v1/rooms (deployment secret): creates an isolated room, returns room, adminToken and private invite.
- POST /v1/peers (room adminToken): provisions a participant, returns random slot and peerToken. A trusted application issues these only after explicit opt-in.
- POST /v1/join (private invite as bearer token): explicit opt-in; returns slot and peerToken.
- POST /v1/rotate-invite (room adminToken): invalidates the old invite, returns a new one; existing participants remain connected.
- POST /v1/sync (peerToken): body {cosmetics: {halo:true, ...}, since: optionalRevision}. Omitting cosmetics polls/heartbeats; responses include revision and a peer snapshot only when changed.
- POST /v1/leave (peerToken): revokes the participant.
- POST /v1/close (adminToken): deletes the room.
Slots are randomly generated, not Roblox account IDs. The authorized host/companion is responsible for mapping consenting participants to visible avatars locally and assigning separate rooms per game session. No public room directory or lookup by player. No chat, inventory, scripts, credentials or account identifiers belong in cosmetics.

## Limits and privacy
32 participants per room, 256 rooms per process, 8 KiB request body, 750 ms sync interval, 30 s inactive-participant expiry, 15 min idle room expiry and 6 h absolute room expiry. No persistent storage or application IP logging. The hosting provider may retain its own connection logs. Single process only; do not scale to multiple replicas without shared ephemeral storage. Restart clears all sessions.

## Current integration status
This backend is not yet deployed. The existing Roblox client continues to use the authorized in-place RemoteEvent relay. Ordinary Roblox LocalScripts cannot make arbitrary external HTTP requests. The new HTTP service is a transport for an authorized server or independently consented companion integration; it is not a standalone public-game client fix. No injector APIs, public-game workarounds, auto-discovery or account tracking are included. A trusted transport and local avatar mapping still need integration and testing. The server does not download or execute code from clients.

## Run on Windows (PowerShell)
```powershell
cd relay
$env:RELAY_ADMIN_SECRET = node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
npm test
npm start
```
In a second terminal, set the same secret and run `node room.mjs create`. Share only the invite, not the deployment secret or room admin token. Loopback is for testing on one computer; use an HTTPS deployment for remote participants.
`client.mjs` provides a Node.js companion transport: explicit join, cosmetic snapshots, revision polling, retry, leave and expiry handling. It does not automatically map slots to Roblox avatars. Mapping and GUI integration are still separate work. The relay does not provide arbitrary code execution, public player discovery or gameplay control.

## Optional Roblox HTTPS bridge
Deploy the relay behind HTTPS, or start locally with `docker compose up -d --build` after setting RELAY_ADMIN_SECRET. Compose binds loopback only; an HTTPS reverse proxy or managed host is needed for Roblox access.
Create a room using `node room.mjs create https://YOUR-HOST`. In a Roblox experience you own, sync the Rojo project and enable HTTP requests in Game Settings. Set attributes on ServerScriptService/AetherExternalPeerVisuals: EnabledRelay=true, RelayUrl=https://YOUR-HOST, RelayInvite=the private invite. Never put the invite or admin secret in ReplicatedStorage, GUI or client config.
On both clients, Interaction → Co-op transport → External, then opt in using Share and see AETHER cosmetics.
The bridge polls every 3 seconds, supports up to 8 active workers per game server, forwards only locally mapped opted-in avatars, and uses protocol 2 (cosmetic settings, no live tilt). Player identities never go to the HTTP service. Unknown slots are ignored. The Place transport remains available. The bridge does not work in third-party experiences without installation by the owner.
No deployment was performed by this commit. Studio and real HTTPS end-to-end tests are required before production.

## Render deployment
The repository-root `render.yaml` configures a single Docker web service on the free plan in Frankfurt, from the `config-v2` branch. In your Render dashboard select New → Blueprint, connect this GitHub repository, select that branch and deploy. The host generates RELAY_ADMIN_SECRET automatically; it is not committed. Once deployed, visit the service's HTTPS URL with /health appended and verify the JSON response. Use the actual URL assigned by Render, not a guessed hostname. Create a private room as described above using the deployment secret from the service's environment settings; keep the secret out of chat, source control and client settings. Free instances can sleep or restart, losing in-memory rooms and sessions; create a new room after a restart. Do not scale to multiple instances with the current in-memory backend. This configuration is for testing, not an uptime guarantee. The Roblox HTTPS bridge remains opt-in and requires installation by the experience owner.

## Private room client mode
Interaction → Private Room → enter the room invite → Join room. The client uses only the configured HTTPS deployment at https://aether-cosmetics-relay.onrender.com. This optional mode requires an available runtime HTTP request capability; standard Roblox LocalScripts do not have it. Place and External remain supported for experiences with installed bridges.
Each participant receives a random slot. Exchange slots privately with consenting participants in the same game server, then bind the other participant's slot to their exact in-game username locally. No account identifier or game session ID is sent to the relay. Invites, tokens and mappings are memory-only, never written to profiles. Leave room clears effects and revokes the participant token. If a room expires after a server restart, create a fresh room and rejoin. Room polling is once per second after each response; cosmetic effects clear if updates become stale. Only cosmetic settings are exchanged. The room does not support gameplay actions, live tilt or automatic avatar discovery. Test on two consenting clients; runtime support and in-game rendering are not verified by this commit.
