fx_version 'cerulean'
game 'gta5'

name 'dev_admin'
description 'Staff panel with Discord-role permissions and automatic duty'
version '0.1.0'

-- No "dependency" lines on purpose. With them, restarting dev_discord would stop dev_admin and leave it
-- stopped. The self-check in the console names anything that is missing instead.

shared_script 'config/config.lua'

server_scripts {
    'server/core.lua',
    'server/database.lua',
    'server/permissions.lua',
    'server/access.lua',
    'server/guard.lua',
    'server/duty.lua',
    'server/selfcheck.lua',
    'server/main.lua',
}

client_scripts {
    'client/ui.lua',
    'client/activity.lua',
    'client/main.lua',
}
