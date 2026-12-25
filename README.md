# FiveM Discord Bot + Admin Panel

`dev_discord` and `dev_admin` are two FiveM resources that work together. The bot sets up your Discord server and decides who is staff. The in-game menu reads the same ranks, so you only manage staff in one place.

The resource files aren't in this repository yet. This guide describes `dev_discord` 1.2.0 and `dev_admin` 0.1.0. Right now the admin resource has the connection to the bot, automatic duty and a small staff menu. The bigger admin tools, bans included, are still being built, so keep banning in txAdmin for now.

## What you need

- A FiveM server with a MariaDB database, oxmysql, ox_lib, ox_core and ox_inventory already working
- FXServer build 13046 or newer, because the bot runs on Node.js 22. Skip builds 25839 to 25988, they have known Node.js problems.
- Access to your hosting file manager and to txAdmin or the server console
- A Discord server where you're allowed to add bots

You don't need to install anything on the server itself, and the database tables are created for you.

## Setup

### 1. Back up

Download a copy of `server.cfg` and make a database backup if your host has a button for it. If you've run an older version, save the `dev_discord/config` folder too.

### 2. Create the bot

Go to https://discord.com/developers/applications and create an application. The name you pick is the name people will see.

1. Under Bot, turn on Server Members Intent. Leave Message Content off, the bot doesn't read chat.
2. Reset the token and copy it. Anyone who has it controls your bot, so treat it like a password.
3. Under Installation, set Install Link to None. Then go back to Bot and turn off Public Bot, so nobody else can add it.

You also need your server's ID. In Discord, turn on Developer Mode under Settings > Advanced, right-click your server icon and choose Copy Server ID.

Don't invite the bot yet. It gives you the right link in step 6.

### 3. Upload the resources

Stop the server and extract both ZIPs into `resources`. Keep the folder names as they are. You should end up with:

```text
resources/dev_discord/fxmanifest.lua
resources/dev_admin/fxmanifest.lua
```

Some file managers extract into an extra folder, like `dev_admin/dev_admin/`. If that happens, move the inner one up.

### 4. Edit server.cfg

If you use txAdmin, make sure you edit the `server.cfg` it actually loads. That can be the one in the txData profile and not the one you see first.

Paste this at the very bottom, below `exec ox.cfg` and, if you use vMenu, below `exec vmenu.cfg`:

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

Put in your own token and server ID and keep the quotes. Use `set` for the token. `setr` and `sets` can show it to players.

Now search the file for `ensure dev_discord`. It should be there once. A second one higher up starts the bot before it knows its token or the database, and you'll get a page of errors that don't mean anything.

The two `add_ace` lines let the bot hand out and take back temporary staff groups. It can't run any other command.

### 5. Start the server

Start the server and open the console. Both resources print a report where every line says PASS, WARN or FAIL. Anything that isn't a PASS has a fix written under it.

On the first start two warnings are normal. `dev_discord` says it hasn't been invited yet, and `dev_admin` says Discord isn't connected. If something says FAIL, sort that out before you go on.

### 6. Invite the bot

The `Discord server` line in the bot's report has an invite link. Open it, check that it shows your server, and choose Authorize.

The link asks for View Channels, Send Messages, Embed Links, Attach Files, Read Message History, Connect, Manage Channels and Manage Roles. It doesn't ask for Administrator and it shouldn't have it.

Setup starts by itself as soon as the bot joins. It creates 15 roles and 53 channels. Discord limits how fast that goes, so give it several minutes and don't rename or move things until a second report appears in the console.

### 7. Check the role order

The bot can only manage roles that are below its own. If the report says its role is too low, open Server Settings > Roles in Discord, drag the bot's role above the ones it created, save, and restart `dev_discord`.

### 8. Tell your members to verify

People who were already in your Discord don't get the Verified Member role automatically. They have to click the button in the verify channel once before they see the new community channels.

## Staff

Whoever owns the Discord server gets the Owner role. Everyone else gets a rank with `/staff add`. The ranks are Helper, Moderator, Admin, Senior Admin and Owner, and nobody can give out their own rank or a higher one. Only the owner of the Discord server can make someone else an Owner.

Adding or removing the role by hand in Discord works too. In-game access follows within seconds either way.

Staff need Discord linked to FiveM. The easy way is to sign in to the Discord desktop app, close FiveM completely and start it again. Players who haven't linked anything can still play, they just can't be staff.

Police, EMS and Developer are ordinary roles. They never give staff access.

### Duty

Staff are clocked on when their character has loaded, so nobody has to remember it. If you only want to play, open the staff menu and choose Clock off, or use `/duty off` in Discord. You then stay off duty until you clock on or rejoin.

After 15 minutes without any input you count as idle. Idle time is shown separately from active time.

### Old admin lines in server.cfg

You may have lines like `add_principal identifier.discord:... group.admin` from before. They give full command access without asking Discord, so taking away someone's role does nothing about them. Leave them in until you've seen staff access work, then remove them one by one. It's fine to keep one for yourself as a spare key.

### If Discord is down

The bot remembers confirmed roles for 10 minutes. After that, staff tools stop working until Discord is back. That's on purpose, because the alternative is guessing who is staff.

If you need in, join the server, find your server ID in the txAdmin player list and type this in the Live Console with your own number:

```cfg
add_principal player.12 group.dd_owner
```

It lasts until you leave or `dev_discord` restarts.

## Commands

| Command | Where | What it does |
| --- | --- | --- |
| `/admin` or F6 | In-game | Opens the staff menu |
| `/report` | In-game | Sends a report to staff |
| `/myreports` | In-game | Shows your own reports and the replies |
| `/reports` | In-game | Lets staff handle open reports |
| `/staff add`, `/staff remove` | Discord | Gives or takes a staff rank |
| `/duty on`, `/duty off`, `/duty hours` | Discord | Clocks on or off, shows hours |
| `/permissions check` | Discord | Explains why someone does or doesn't have access |
| `/permissions sync` | Discord | Reads the roles again |
| `/setup status`, `/setup repair` | Discord, Owner only | Shows the setup, or brings back deleted roles and channels |
| `/help` | Discord | Lists the commands you can use yourself |
| `dev_discord_report` | Server console | Prints the bot's report again |
| `dev_admin_report` | Server console | Prints the admin report again |

The reports don't contain tokens, IP addresses or player identifiers, so you can safely copy them when you ask for help.

## Settings

| File | What's in it |
| --- | --- |
| `dev_discord/config/config.js` | Server name, colors, channel icons, texts, tickets, application questions, duty |
| `dev_discord/config/permissions.cfg` | What each rank can do in the game |
| `dev_admin/config/config.lua` | Menu command, default key, minutes until idle |

After changing `config.js` or `config.lua`, restart that resource. After changing `permissions.cfg`, restart the server.

You don't have to touch permissions at all, since every permission comes with a standard rank. `dev_admin/docs/PERMISSIONS.md` has the full list and shows how to change one. Never put the bot token in any of these files. It only belongs in `server.cfg`.

## Check that it works

1. Type `dev_discord_report` and `dev_admin_report` in the console. Both should end with `0 failed`.
2. Join with your own account and pick a character. You should see "You're on duty".
3. Press F6. The staff menu opens.
4. Have someone without a staff role type `/admin`. They should be told it's for staff only.
5. Make them Helper with `/staff add`, then take it away again. Their access should follow both times without rejoining.
6. Restart both resources. You shouldn't get duplicate channels or a second shift.

`docs/LIVE-TESTS.md` in each resource goes further than this.

## Troubleshooting

Start with the two reports. They catch most of what's below and tell you what to do about it.

### No report in the console

The resource didn't start. Look for a nested folder, a renamed folder or a missing `ensure` line. If you keep resources in a category folder, its name needs square brackets, like `resources/[custom]`.

### Two bot reports, the first one full of errors

`ensure dev_discord` is in `server.cfg` twice. Delete the upper one.

### Discord rejected the bot token

The token was copied wrong, or it was reset after you copied it. Reset it in the Developer Portal, paste the new one and restart the server. The bot doesn't retry a rejected token.

### Server Members intent is off

Turn it on under Bot in the Developer Portal, then restart `dev_discord`.

### The bot is online but nothing gets created

Read the `Discord server`, `Bot permissions` and `Bot role position` lines in the report. It's usually a wrong server ID or a role that sits too low. If you deleted something the bot made, it won't bring it back on its own. Use `/setup repair` for that.

### Someone has the role but no access

Run `/permissions check` for them in Discord, it tells you the reason. Most of the time their Discord isn't linked to FiveM, or it's linked to a different account.

### The staff menu says the staff system isn't running

`dev_admin` starts without the bot, but it refuses every staff action until the bot is there. Check that `dev_discord` is running and is version 1.2.0 or newer. The two reconnect by themselves.

### F6 does nothing

Try `/admin`. If that works, another resource is using F6. Pick a different key in the game under Settings > Key Bindings > FiveM.

### vMenu still shows old options

Rejoin once. vMenu doesn't always pick up a new rank while you're connected.

## Updating

1. Back up `server.cfg`, the database and both `config` folders.
2. Stop the server.
3. Delete the old resource folder and upload the new one. Don't extract over the old files.
4. Put your own `config.js` and `config.lua` back if you changed them.
5. Start the server and read both reports.

Be careful with `permissions.cfg`. Don't put your old copy back as a whole, because old lines in it can override the new standard ranks. Copy over only the lines you added yourself.

If both resources have a new version, update them together. Roles, channels, tickets and hours are kept, since they're stored in Discord and the database.

## Going back

Stop the server, put the old folders and your old `server.cfg` back, and start it. The database can normally stay as it is. Only restore the backup if the old version really can't work with it, because you'd lose everything that happened since.

To switch both off, put a `#` in front of their `ensure` lines. Nothing in Discord is removed. Staff access from Discord stops with them, so make sure you can still get into txAdmin.

## Keeping it safe

Never upload `server.cfg` anywhere public. It has your bot token, database password and license key in it. If the token does get out, reset it in the Developer Portal straight away. Deleting the commit isn't enough.

Ask everyone on staff to turn on two-factor authentication in Discord. Someone who takes over a staff member's Discord account gets their in-game access as well. The same goes for people who can hand out roles, so keep that group small.

## Where things stand

| Part | Version | State |
| --- | --- | --- |
| `dev_discord` | 1.2.0 | Setup, staff access, duty, tickets, applications and reports |
| `dev_admin` | 0.1.0 | Bot connection, automatic duty and staff menu |
| Player tools and panel | | In progress |
| Bans and ban protection | | Planned, not in this version |
