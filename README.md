# Minecraft 26.3 Vanilla Server (Windows)

A small Windows setup for a private Java Edition 26.3 server.

## Requirements
- Windows 10/11
- Java 25 or newer (Temurin 25 works)
- A stable internet connection

## Install
1. Download this repository as a ZIP and extract it to a normal folder.
2. Double-click `INSTALL-SERVER.bat`.
3. Read the Minecraft EULA and type `Y` only if you agree.
4. Double-click `START-SERVER.bat` to run the server.

The installer downloads the official Mojang 26.3 server JAR and checks its SHA-1 before keeping it.

## Let a friend join from outside your home

The server listens on TCP port **25565** by default. Internet play from a home-hosted server usually requires a router port-forward for TCP 25565 to the PC running the server, plus allowing Java through Windows Firewall when prompted.

**Ask a parent/guardian or the person who manages your home router to handle the router/firewall step.** Port forwarding makes a service on your home network reachable from the internet. Only share your public IP address privately with people you trust.

Before inviting anyone:
1. Keep `white-list=true` and `online-mode=true` in `server.properties`.
2. Start the server.
3. In the server console, run: `whitelist add FRIENDS_JAVA_USERNAME`
4. Check the console confirms the player was added.
5. Give your friend your public IP and port privately: `YOUR_PUBLIC_IP:25565`.

Do not share your public IP in a public post. Never turn off the whitelist or online-mode to fix connection issues.

If your internet provider uses CGNAT, ordinary router port forwarding may not work. Ask the network provider/router administrator about supported hosting options rather than changing security settings.

## Useful server console commands
- `whitelist add <username>`
- `whitelist list`
- `whitelist remove <username>`
- `save-all`
- `stop` (shuts down safely)

## Files
- `INSTALL-SERVER.bat` — downloads and verifies the official server JAR, creates safe defaults, and asks for EULA acceptance.
- `START-SERVER.bat` — starts the server.
- `server.properties` — safe starter configuration; installer creates it if missing.
- `.gitignore` — keeps worlds, logs, and downloaded server files out of Git.

## Notes
- This is a Vanilla Java Edition server, not Bedrock.
- Back up the `world` folder before major changes.
- The server computer must remain on and the server window must stay running for your friend to connect.
