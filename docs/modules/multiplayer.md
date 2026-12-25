# Multiplayer (Host + Tailscale LAN)

Goal: simple multiplayer that works like LAN, even when players are not on the same network, using **Tailscale**.

## Model

- **One player hosts.** The host runs the game server (listen server).
- **Other players join** using the host's Tailscale IP and port.
- Tailscale provides secure, LAN-like connectivity (WireGuard). The game itself just uses normal networking (ENet).

This is intentionally simple: no matchmaking service, no relay, no dedicated backend.

## Setup (players)

1. Install [Tailscale](https://tailscale.com/download) on each machine.
2. Sign in to the same tailnet (or share access).
3. Host finds their Tailscale IP (100.x.y.z):
   - Windows: `tailscale ip -4` or the Tailscale tray UI
   - macOS/Linux: `tailscale ip -4`
4. Host starts the game and clicks **Host**.
5. Clients enter the host's Tailscale IP + port (default `7000`) and click **Join**.

## Defaults

- Port: `7000`
- Max clients: `8`
- Transport: Godot `ENetMultiplayerPeer`

Change defaults in `src/features/multiplayer/net_config.gd` or via exported properties on `NetSession`.

## Code

- `src/features/multiplayer/net_config.gd` — address/port validation (pure, tested)
- `src/features/multiplayer/net_session.gd` — host/join/disconnect session node
- `src/features/multiplayer/lobby_panel.tscn/.gd` — simple host/join UI

## In-game wiring

1. Add a `NetSession` node to your main/menu scene.
2. Add `LobbyPanel` (`src/features/multiplayer/lobby_panel.tscn`) and point it at the session.
3. For real gameplay, sync player state with Godot MultiplayerSpawner/MultiplayerSynchronizer or RPCs (game-specific).

## Notes / limitations

- The host must be reachable on the chosen port through Tailscale. If it fails, check Tailscale connection and local firewall rules.
- NAT traversal is handled by Tailscale; the game does not implement NAT punchthrough.
- For a dedicated server build, run the same project headlessly and call `host()` on startup.
- This template provides the session/connection backbone; game-specific replication is up to your game.
