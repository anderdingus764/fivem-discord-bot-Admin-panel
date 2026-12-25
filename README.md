# FiveM Discord Bot + Admin Panel

Two FiveM resources that work together: `dev_discord` handles the Discord side and staff access, while `dev_admin` brings that information into an in-game staff menu.

The menu is still an early version. It currently focuses on staff access and duty; the wider admin tools are still being built.

## What it does

Discord roles are used to manage staff access in FiveM. The bot sets up roles and channels, and keeps track of staff duty and tickets.

Staff with a linked Discord account are clocked in when their character loads and their role is confirmed. They can clock off from the staff menu or use `/duty off` in Discord. `/duty hours` shows their hours, with idle time tracked separately when `dev_admin` is running.

The in-game menu shows a staff member's role, duty status, hours and access. By default, it can be opened with F6 or `/admin`.

## Requirements

The included setup expects a FiveM server with oxmysql, ox_lib, ox_core and ox_inventory, plus a configured database and a Discord bot with Server Members Intent enabled. `dev_admin` needs `dev_discord` 1.2.0 or newer.

## Setup

Place both resources in the server's resources folder. Configure `dev_discord` and its permissions, then start the Ox resources, `dev_discord` and `dev_admin` in that order.

Set the bot token and Discord server ID as server convars using the setup guide. Keep the token out of the repository.

The resource files aren't in this repository yet. Each resource has a `docs/GUIDE.md` and a live-test checklist. Follow those for the full setup and test on a development server before using it live.
