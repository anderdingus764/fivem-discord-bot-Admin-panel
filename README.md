# FiveM Discord Bot + Admin Panel

`dev_discord` and `dev_admin` are two FiveM resources that work together. The bot manages the Discord side and staff access; the in-game menu uses that same rank and duty information.

The resource files aren't in this repository yet. These instructions describe `dev_discord` 1.2.0 and `dev_admin` 0.1.0. The admin resource currently has the connection, automatic duty and staff menu. The wider admin tools are still being built.

## Requirements

You'll need a FiveM server with a configured database, oxmysql, ox_lib, ox_core and ox_inventory, plus access to the hosting file manager and txAdmin or the server console. `dev_admin` needs `dev_discord` 1.2.0 or newer.

## Setup

### 1. Back up

Back up `server.cfg`, the database and any existing `dev_discord/config` before changing an installation. Stop the server while replacing resources.

### 2. Create the bot

Create an application at https://discord.com/developers/applications. Under Bot, enable Server Members Intent, leave Message Content off and copy the bot token. Treat it like a password. Under Installation, set Install Link to None; under Bot, turn off Public Bot. In Discord, enable Developer Mode under Settings > Advanced, then right-click your server and copy its Server ID.

### 3. Upload the resources

Extract both resources into the server's `resources` folder without renaming them. Check that `resources/dev_discord/fxmanifest.lua` and `resources/dev_admin/fxmanifest.lua` exist directly in those folders, not in a second nested folder.

### 4. Edit server.cfg

If you use txAdmin, edit the `server.cfg` it actually loads. That may be the one in the txData profile, not the one in the container root.

At the bottom of `server.cfg`, after your Ox resources and `exec vmenu.cfg`, add the following. Replace the two placeholders locally; never commit the real token.

```cfg
add_convar_permission dev_discord read dev_discord_token
set dev_discord_token "PASTE_TOKEN_HERE"
set dev_discord_guild "DISCORD_SERVER_ID"
add_ace resource.dev_discord command.add_principal allow
add_ace resource.dev_discord command.remove_principal allow
exec @dev_discord/config/permissions.cfg

ensure dev_discord
ensure dev_admin
```

Keep `dev_discord` above `dev_admin`, because the menu depends on the bot. Use `set` for the token, never `setr` or `sets`, which can expose the value to players or the public server list.

### 5. Start the server

Start the server and watch the console. `dev_discord` should connect to the database and log in to Discord before `dev_admin` starts. Fix any errors before continuing.

### 6. Invite the bot

In the Developer Portal, open OAuth2 > URL Generator. Select the `bot` and `applications.commands` scopes, then these bot permissions:

- View Channels
- Manage Channels
- Manage Roles
- Send Messages
- Manage Messages
- Embed Links
- Attach Files
- Read Message History
- Connect
- Speak

Don't select Administrator. Open the generated link and add the bot to the server whose ID you put in `server.cfg`.

The bot then creates its roles and channels automatically. Wait for setup to finish before editing them.

### 7. Check the role order

In Discord, open Server Settings > Roles. The bot's own role must sit above every role it manages. If it doesn't, drag it up, save, and run `/setup repair`. A bot can't move its own role higher.

## Staff access

Discord roles control staff access. Give someone a staff role in Discord and the same rank applies in-game; remove the role and the access goes with it.

Each staff member needs Discord linked to FiveM. The simplest way is to have the Discord desktop app open and signed in to the right account before starting FiveM. Players without a linked account can still play, but they won't receive staff access.

Staff are clocked on automatically once their character has loaded and their Discord role is confirmed. Open the staff menu with `/admin`.

Department roles such as Police and EMS don't grant staff access.

## Commands

| Command | Where | Purpose |
| --- | --- | --- |
| `/setup status` | Discord | Show the state of the automatic setup |
| `/setup repair` | Discord | Recreate missing roles and channels |
| `/permissions check` | Discord | Explain why someone does or doesn't have access |
| `/permissions sync` | Discord | Refresh permissions |
| `/admin` | In-game | Open the staff menu |
| `dev_discord_report` | Server console | Print a bot status report |
| `dev_admin_report` | Server console | Print an admin panel status report |

## Verify the installation

1. Both resources show as started in txAdmin or the console.
2. The bot is online in Discord and its roles and channels exist.
3. A staff member joins, is clocked on once and can open the menu.
4. A player with no staff role can't open the menu.
5. Removing the staff role in Discord removes in-game access.
6. Restarting both resources doesn't create duplicate channels or shifts.

## Troubleshooting

**The bot is offline.** Check that the token is correct and has no extra spaces, and that the `add_convar_permission` line is present. If the token was reset in the Developer Portal, the old one no longer works.

**The console mentions disallowed intents.** Enable Server Members Intent under Bot in the Developer Portal, then restart `dev_discord`.

**The bot is online but creates nothing.** Check the Server ID, the bot's permissions and its position in the role list, then run `/setup repair`.

**A staff member has no access.** Make sure Discord is linked to FiveM and they have the right role, then have them rejoin. `/permissions check` shows the reason.

**vMenu permissions haven't changed.** vMenu may only load permissions when a player joins. Have them reconnect.

**`dev_admin` won't start.** Check that `dev_discord` is running, is version 1.2.0 or newer and is listed first in `server.cfg`.

**A resource can't be found.** Look for a nested folder such as `dev_admin/dev_admin/fxmanifest.lua` and move the inner folder up. If you keep resources in a category folder, its name must be in square brackets, for example `resources/[custom]`.

## Updating

1. Back up the database, `server.cfg` and `dev_discord/config`.
2. Stop the server.
3. Replace the resource folders. Don't extract new files over old ones.
4. Restore your configuration, comparing it with the new version for added settings.
5. Start the server and repeat the checks above.

Update `dev_discord` before `dev_admin` when both have changed.

## Rolling back

Stop the server, restore the previous resource folders and configuration, then start it again. Restore the database backup only if the older version doesn't work with the updated tables, because doing so also loses everything recorded since the backup.

To disable both resources, comment out their `ensure` lines. Roles and channels already created in Discord will stay there. Keep another way to manage the server, such as txAdmin, because Discord-based staff access won't work while `dev_discord` is stopped.

## Security

- Never commit `server.cfg`, the bot token, database details or license keys.
- If the token is ever exposed, reset it immediately in the Developer Portal, update `server.cfg` and restart the server. Deleting it from a commit isn't enough.
- Require two-factor authentication for anyone with a staff role. Access to their Discord account also gives access to their in-game permissions.
- Limit who can manage roles in Discord, since assigning a staff role grants in-game access.

## Project status

| Resource | Version | Status |
| --- | --- | --- |
| `dev_discord` | 1.2.0 | Discord setup, staff access and duty |
| `dev_admin` | 0.1.0 | Bot connection, automatic duty and staff menu; wider admin tools in progress |
