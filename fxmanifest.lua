fx_version 'cerulean'
game 'gta5'

description 'fd-driftemu'
version '2.1.4'
author 'fulldevs (RealSly)'

use_experimental_fxv2_oal 'yes'

shared_scripts {
	'@ox_lib/init.lua',
    'config.lua'
}

lua54 'yes'

server_script {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua'
}