-- This module holds any type of chatting functions
CATEGORY_NAME = "Chat"

local function normalizeSteamID( id )
	if not id then return "" end
	id = string.Trim( tostring( id ) )
	if id:match( "^7656119%d%d%d%d%d%d%d%d%d%d$" ) and util.SteamIDFrom64 then
		local converted = util.SteamIDFrom64( id )
		if converted and converted ~= "STEAM_0:0:0" then
			return converted:upper()
		end
	end
	return id:upper()
end

------------------------------ Psay & Reply ------------------------------
function ulx.psay( calling_ply, target_ply, message )
	if calling_ply:IsValid() and calling_ply:GetNWBool( "ulx_muted", false ) then
		ULib.tsayError( calling_ply, "You are muted, and therefore cannot speak! Use asay for admin chat if urgent.", true )
		return
	end

	if calling_ply:IsValid() and target_ply:IsValid() then
		target_ply.ulx_lastPM = calling_ply
		calling_ply.ulx_lastPM = target_ply
	end

	ulx.fancyLog( { target_ply, calling_ply }, "#P to #P: #s", calling_ply, target_ply, message )
end
local psay = ulx.command( CATEGORY_NAME, "ulx psay", ulx.psay, "!p", true )
psay:addParam{ type=ULib.cmds.PlayerArg, target="!^", ULib.cmds.ignoreCanTarget }
psay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
psay:defaultAccess( ULib.ACCESS_ALL )
psay:help( "Send a private message to target." )

function ulx.reply( calling_ply, message )
	if not calling_ply:IsValid() then
		Msg( "Console cannot use ulx reply.\n" )
		return
	end
	if calling_ply:GetNWBool( "ulx_muted", false ) then
		ULib.tsayError( calling_ply, "You are muted, and therefore cannot speak! Use asay for admin chat if urgent.", true )
		return
	end

	local target_ply = calling_ply.ulx_lastPM
	if not IsValid( target_ply ) then
		ULib.tsayError( calling_ply, "No one has sent you a private message to reply to.", true )
		return
	end

	target_ply.ulx_lastPM = calling_ply
	calling_ply.ulx_lastPM = target_ply
	ulx.fancyLog( { target_ply, calling_ply }, "#P to #P: #s", calling_ply, target_ply, message )
end
local reply = ulx.command( CATEGORY_NAME, "ulx reply", ulx.reply, "!r", true )
reply:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
reply:defaultAccess( ULib.ACCESS_ALL )
reply:help( "Reply to the last player who sent you a private message." )

------------------------------ Asay ------------------------------
local seeasayAccess = "ulx seeasay"
if SERVER then ULib.ucl.registerAccess( seeasayAccess, ULib.ACCESS_OPERATOR, "Ability to see 'ulx asay'", "Other" ) end -- Give operators access to see asays echoes by default

if CLIENT then
	local asaySoundCvar = CreateClientConVar( "ulx_asaySound", "1", true, false, "Play an alert sound when receiving admin chat (@) messages." )
	function ulx.playAsaySound()
		if asaySoundCvar:GetBool() then
			surface.PlaySound( "buttons/blip1.wav" )
		end
	end
end

function ulx.asay( calling_ply, message )
	local format
	local me = "/me "
	if message:sub( 1, me:len() ) == me then
		format = "(ADMINS) *** #P #s"
		message = message:sub( me:len() + 1 )
	else
		format = "#P to admins: #s"
	end

	local players = player.GetAll()
	for i=#players, 1, -1 do
		local v = players[ i ]
		if not ULib.ucl.query( v, seeasayAccess ) and v ~= calling_ply then -- Calling player always gets to see the echo
			table.remove( players, i )
		end
	end

	ulx.fancyLog( players, format, calling_ply, message )

	for _, v in ipairs( players ) do
		if IsValid( v ) and v ~= calling_ply then
			ULib.clientRPC( v, "ulx.playAsaySound" )
		end
	end
end
local asay = ulx.command( CATEGORY_NAME, "ulx asay", ulx.asay, "@", true, true )
asay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
asay:defaultAccess( ULib.ACCESS_ALL )
asay:help( "Send a message to currently connected admins." )

local logChatCvar
local function isLogChatEnabled()
	if not logChatCvar then logChatCvar = GetConVar( "ulx_logChat" ) end
	return logChatCvar and logChatCvar:GetBool() or false
end

------------------------------ Tsay ------------------------------
function ulx.tsay( calling_ply, message )
	ULib.tsay( _, message )

	if isLogChatEnabled() then
		ulx.logString( string.format( "(tsay from %s) %s", calling_ply:IsValid() and calling_ply:Nick() or "Console", message ) )
	end
end
local tsay = ulx.command( CATEGORY_NAME, "ulx tsay", ulx.tsay, "@@", true, true )
tsay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
tsay:defaultAccess( ULib.ACCESS_ADMIN )
tsay:help( "Send a message to everyone in the chat box." )

------------------------------ Csay ------------------------------
function ulx.csay( calling_ply, message )
	ULib.csay( _, message )

	if isLogChatEnabled() then
		ulx.logString( string.format( "(csay from %s) %s", calling_ply:IsValid() and calling_ply:Nick() or "Console", message ) )
	end
end
local csay = ulx.command( CATEGORY_NAME, "ulx csay", ulx.csay, "@@@", true, true )
csay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
csay:defaultAccess( ULib.ACCESS_ADMIN )
csay:help( "Send a message to everyone in the middle of their screen." )

------------------------------ Thetime ------------------------------
local waittime = 60
local lasttimeusage = -waittime
function ulx.thetime( calling_ply )
	if lasttimeusage + waittime > CurTime() then
		ULib.tsayError( calling_ply, "I just told you what time it is! Please wait " .. waittime .. " seconds before using this command again", true )
		return
	end

	lasttimeusage = CurTime()
	ulx.fancyLog( "The time is now #s.", os.date( "%I:%M %p") )
end
local thetime = ulx.command( CATEGORY_NAME, "ulx thetime", ulx.thetime, "!thetime" )
thetime:defaultAccess( ULib.ACCESS_ALL )
thetime:help( "Shows you the server time." )


------------------------------ Adverts ------------------------------
ulx.adverts = ulx.adverts or {}
local adverts = ulx.adverts -- For XGUI, too lazy to change all refs

local function doAdvert( group, id )

	if adverts[ group ][ id ] == nil then
		if adverts[ group ].removed_last then
			adverts[ group ].removed_last = nil
			id = 1
		else
			id = #adverts[ group ]
		end
	end

	local info = adverts[ group ][ id ]

	local message = string.gsub( info.message, "%%curmap%%", game.GetMap() )
	message = string.gsub( message, "%%host%%", GetConVarString( "hostname" ) )
	message = string.gsub( message, "%%ulx_version%%", ULib.pluginVersionStr( "ULX" ) )

	if not info.len then -- tsay
		local lines = ULib.explode( "\\n", message )

		for i, line in ipairs( lines ) do
			local trimmed = line:Trim()
			if trimmed:len() > 0 then
				ULib.tsayColor( _, true, info.color, trimmed ) -- Delaying runs one message every frame (to ensure correct order)
			end
		end
	else
		ULib.csay( _, message, info.color, info.len )
	end

	ULib.queueFunctionCall( function()
		local nextid = math.fmod( id, #adverts[ group ] ) + 1
		timer.Remove( "ULXAdvert" .. type( group ) .. group )
		timer.Create( "ULXAdvert" .. type( group ) .. group, adverts[ group ][ nextid ].rpt, 1, function() doAdvert( group, nextid ) end )
	end )
end

-- Whether or not it's a csay is determined by whether there's a value specified in "len"
function ulx.addAdvert( message, rpt, group, color, len )
	local t

	if group then
		t = adverts[ tostring( group ) ]
		if not t then
			t = {}
			adverts[ tostring( group ) ] = t
		end
	else
		group = table.insert( adverts, {} )
		t = adverts[ group ]
	end

	local id = table.insert( t, { message=message, rpt=rpt, color=color, len=len } )

	if not timer.Exists( "ULXAdvert" .. type( group ) .. group ) then
		timer.Create( "ULXAdvert" .. type( group ) .. group, rpt, 1, function() doAdvert( group, id ) end )
	end
end

------------------------------ Gimp ------------------------------
ulx.gimpSays = ulx.gimpSays or {} -- Holds gimp says
local gimpSays = ulx.gimpSays -- For XGUI, too lazy to change all refs
local ID_GIMP = 1
local ID_MUTE = 2

function ulx.addGimpSay( say )
	table.insert( gimpSays, say )
end

function ulx.clearGimpSays()
	table.Empty( gimpSays )
end

function ulx.gimp( calling_ply, target_plys, should_ungimp )
	for i=1, #target_plys do
		local v = target_plys[ i ]
		if should_ungimp then
			v.gimp = nil
		else
			v.gimp = ID_GIMP
		end
		v:SetNWBool("ulx_gimped", not should_ungimp)
	end

	if not should_ungimp then
		ulx.fancyLogAdmin( calling_ply, "#A gimped #T", target_plys )
	else
		ulx.fancyLogAdmin( calling_ply, "#A ungimped #T", target_plys )
	end
end
local gimp = ulx.command( CATEGORY_NAME, "ulx gimp", ulx.gimp, "!gimp" )
gimp:addParam{ type=ULib.cmds.PlayersArg }
gimp:addParam{ type=ULib.cmds.BoolArg, invisible=true }
gimp:defaultAccess( ULib.ACCESS_ADMIN )
gimp:help( "Gimps target(s) so they are unable to chat normally." )
gimp:setOpposite( "ulx ungimp", {_, _, true}, "!ungimp" )

------------------------------ Persistent Timed Mute & Gag ------------------------------
ulx.persistentMutes = ulx.persistentMutes or {}
ulx.persistentGags = ulx.persistentGags or {}

local MUTES_FILE = "data/ulx/mutes.txt"
local GAGS_FILE = "data/ulx/gags.txt"

if SERVER then
	local function findPlayerBySteamID( sid )
		for _, ply in ipairs( player.GetAll() ) do
			if IsValid( ply ) and ply:SteamID() == sid then
				return ply
			end
		end
		return nil
	end

	local function savePunishments( filePath, tbl, headerComment )
		if not ULib.fileIsDir( "data/ulx" ) then
			ULib.fileCreateDir( "data/ulx" )
		end
		local now = os.time()
		local clean = {}
		for sid, data in pairs( tbl ) do
			local exp = tonumber( data.expires ) or 0
			if exp == 0 or exp > now then
				clean[sid] = {
					expires = exp,
					name = data.name or sid,
					admin = data.admin or "Console",
					time = tonumber( data.time ) or now,
				}
			else
				tbl[sid] = nil
			end
		end
		ULib.fileWrite( filePath, "// " .. headerComment .. "\n" .. ULib.makeKeyValues( clean ) )
	end

	local function loadPunishments( filePath, targetTbl )
		if not ULib.fileExists( filePath ) then return end
		local raw = ULib.fileRead( filePath )
		if not raw then return end
		raw = raw:match( "^.-\n(.*)$" ) or raw
		local parsed = ULib.parseKeyValues( raw )
		if type( parsed ) ~= "table" then return end

		local now = os.time()
		local pruned = false
		table.Empty( targetTbl )
		for sid, data in pairs( parsed ) do
			if type( data ) == "table" then
				local exp = tonumber( data.expires ) or 0
				if exp == 0 or exp > now then
					targetTbl[sid] = {
						expires = exp,
						name = data.name or sid,
						admin = data.admin or "Console",
						time = tonumber( data.time ) or now,
					}
				else
					pruned = true
				end
			end
		end
		if pruned then
			savePunishments( filePath, targetTbl, "ULX persistent chat/voice restrictions." )
		end
	end

	loadPunishments( MUTES_FILE, ulx.persistentMutes )
	loadPunishments( GAGS_FILE, ulx.persistentGags )

	local function scheduleMuteExpiry( sid, expires )
		local timerName = "ULX_AutoUnmute_" .. sid
		timer.Remove( timerName )
		if not expires or expires == 0 then return end

		local remaining = expires - os.time()
		if remaining <= 0 then
			ulx.persistentMutes[sid] = nil
			savePunishments( MUTES_FILE, ulx.persistentMutes, "ULX persistent mutes." )
			local ply = findPlayerBySteamID( sid )
			if IsValid( ply ) then
				if ply.gimp == ID_MUTE then ply.gimp = nil end
				ply.ulx_mute_expires = nil
				ply:SetNWBool( "ulx_muted", false )
				ULib.tsay( ply, "Your mute has expired.", true )
			end
			return
		end

		local delay = math.min( remaining, 86400 )
		timer.Create( timerName, delay, 1, function()
			scheduleMuteExpiry( sid, expires )
		end )
	end

	local function scheduleGagExpiry( sid, expires )
		local timerName = "ULX_AutoUngag_" .. sid
		timer.Remove( timerName )
		if not expires or expires == 0 then return end

		local remaining = expires - os.time()
		if remaining <= 0 then
			ulx.persistentGags[sid] = nil
			savePunishments( GAGS_FILE, ulx.persistentGags, "ULX persistent gags." )
			local ply = findPlayerBySteamID( sid )
			if IsValid( ply ) then
				ply.ulx_gagged = false
				ply.ulx_gag_expires = nil
				ply:SetNWBool( "ulx_gagged", false )
				ULib.tsay( ply, "Your gag has expired.", true )
			end
			return
		end

		local delay = math.min( remaining, 86400 )
		timer.Create( timerName, delay, 1, function()
			scheduleGagExpiry( sid, expires )
		end )
	end

	function ulx._applyMuteState( ply, muted, minutes, caller )
		local sid = not ply:IsBot() and ply:SteamID() or nil
		if muted then
			local expires = ( minutes and minutes > 0 ) and ( os.time() + math.floor( minutes * 60 ) ) or 0
			ply.gimp = ID_MUTE
			ply.ulx_mute_expires = expires
			ply:SetNWBool( "ulx_muted", true )
			if sid and sid ~= "" and sid ~= "BOT" and sid ~= "NULL" then
				ulx.persistentMutes[sid] = {
					expires = expires,
					name = ply:Nick(),
					admin = IsValid( caller ) and caller:Nick() or "Console",
					time = os.time(),
				}
				scheduleMuteExpiry( sid, expires )
			end
		else
			if ply.gimp == ID_MUTE then ply.gimp = nil end
			ply.ulx_mute_expires = nil
			ply:SetNWBool( "ulx_muted", false )
			if sid then
				ulx.persistentMutes[sid] = nil
				timer.Remove( "ULX_AutoUnmute_" .. sid )
			end
		end
	end

	function ulx._applyGagState( ply, gagged, minutes, caller )
		local sid = not ply:IsBot() and ply:SteamID() or nil
		if gagged then
			local expires = ( minutes and minutes > 0 ) and ( os.time() + math.floor( minutes * 60 ) ) or 0
			ply.ulx_gagged = true
			ply.ulx_gag_expires = expires
			ply:SetNWBool( "ulx_gagged", true )
			if sid and sid ~= "" and sid ~= "BOT" and sid ~= "NULL" then
				ulx.persistentGags[sid] = {
					expires = expires,
					name = ply:Nick(),
					admin = IsValid( caller ) and caller:Nick() or "Console",
					time = os.time(),
				}
				scheduleGagExpiry( sid, expires )
			end
		else
			ply.ulx_gagged = false
			ply.ulx_gag_expires = nil
			ply:SetNWBool( "ulx_gagged", false )
			if sid then
				ulx.persistentGags[sid] = nil
				timer.Remove( "ULX_AutoUngag_" .. sid )
			end
		end
	end

	function ulx._saveMutes()
		savePunishments( MUTES_FILE, ulx.persistentMutes, "ULX persistent mutes." )
		if xgui and xgui.sendDataTable then
			xgui.sendDataTable( {}, "activemutes" )
		end
	end

	function ulx._saveGags()
		savePunishments( GAGS_FILE, ulx.persistentGags, "ULX persistent gags." )
		if xgui and xgui.sendDataTable then
			xgui.sendDataTable( {}, "activegags" )
		end
	end

	hook.Add( "PlayerInitialSpawn", "ULXRestorePersistentMuteGag", function( ply )
		if not IsValid( ply ) or ply:IsBot() then return end
		local sid = ply:SteamID()
		local now = os.time()

		local mData = ulx.persistentMutes[sid]
		if mData then
			local exp = tonumber( mData.expires ) or 0
			if exp == 0 or exp > now then
				ply.gimp = ID_MUTE
				ply.ulx_mute_expires = exp
				ply:SetNWBool( "ulx_muted", true )
				if exp > 0 then
					scheduleMuteExpiry( sid, exp )
					timer.Simple( 3, function()
						if IsValid( ply ) and ply.gimp == ID_MUTE then
							ULib.tsay( ply, "You are muted for another " .. ULib.secondsToStringTime( math.max( 1, exp - os.time() ) ) .. ".", true )
						end
					end )
				else
					timer.Simple( 3, function()
						if IsValid( ply ) and ply.gimp == ID_MUTE then
							ULib.tsay( ply, "You are currently muted.", true )
						end
					end )
				end
			else
				ulx.persistentMutes[sid] = nil
				ulx._saveMutes()
			end
		end

		local gData = ulx.persistentGags[sid]
		if gData then
			local exp = tonumber( gData.expires ) or 0
			if exp == 0 or exp > now then
				ply.ulx_gagged = true
				ply.ulx_gag_expires = exp
				ply:SetNWBool( "ulx_gagged", true )
				if exp > 0 then
					scheduleGagExpiry( sid, exp )
					timer.Simple( 3.5, function()
						if IsValid( ply ) and ply.ulx_gagged then
							ULib.tsay( ply, "You are gagged for another " .. ULib.secondsToStringTime( math.max( 1, exp - os.time() ) ) .. ".", true )
						end
					end )
				else
					timer.Simple( 3.5, function()
						if IsValid( ply ) and ply.ulx_gagged then
							ULib.tsay( ply, "You are currently gagged.", true )
						end
					end )
				end
			else
				ulx.persistentGags[sid] = nil
				ulx._saveGags()
			end
		end
	end, HOOK_MONITOR_HIGH )
end

------------------------------ Mute ------------------------------
function ulx.mute( calling_ply, target_plys, minutes, should_unmute )
	-- Backwards compatibility if called externally as ulx.mute( caller, plys, true )
	if type( minutes ) == "boolean" then
		should_unmute = minutes
		minutes = 0
	end
	minutes = tonumber( minutes ) or 0

	for i = 1, #target_plys do
		local v = target_plys[i]
		ulx._applyMuteState( v, not should_unmute, minutes, calling_ply )
	end
	ulx._saveMutes()

	if not should_unmute then
		if minutes > 0 then
			ulx.fancyLogAdmin( calling_ply, "#A muted #T for #s", target_plys, ULib.secondsToStringTime( minutes * 60 ) )
		else
			ulx.fancyLogAdmin( calling_ply, "#A muted #T", target_plys )
		end
	else
		ulx.fancyLogAdmin( calling_ply, "#A unmuted #T", target_plys )
	end
end
local mute = ulx.command( CATEGORY_NAME, "ulx mute", ulx.mute, "!mute" )
mute:addParam{ type=ULib.cmds.PlayersArg }
mute:addParam{ type=ULib.cmds.NumArg, hint="minutes, 0 for indefinite", default=0, min=0, ULib.cmds.optional, ULib.cmds.allowTimeString }
mute:addParam{ type=ULib.cmds.BoolArg, invisible=true }
mute:defaultAccess( ULib.ACCESS_ADMIN )
mute:help( "Mutes target(s) so they are unable to chat (supports optional duration and persists across reconnects)." )
mute:setOpposite( "ulx unmute", {_, _, _, true}, "!unmute" )

function ulx.unmuteid( calling_ply, steamid )
	steamid = normalizeSteamID( steamid )
	if not ULib.isValidSteamID( steamid ) then
		ULib.tsayError( calling_ply, "Invalid SteamID.", true )
		return
	end
	local hadEntry = ulx.persistentMutes[steamid] ~= nil
	local target
	for _, p in ipairs( player.GetAll() ) do
		if p:SteamID() == steamid then target = p break end
	end
	if target then
		ulx._applyMuteState( target, false, 0, calling_ply )
		ulx._saveMutes()
		ulx.fancyLogAdmin( calling_ply, "#A unmuted #T", target )
		return
	end
	if not hadEntry then
		ULib.tsayError( calling_ply, "No active mute found for " .. steamid .. ".", true )
		return
	end
	local name = ulx.persistentMutes[steamid].name or steamid
	ulx.persistentMutes[steamid] = nil
	timer.Remove( "ULX_AutoUnmute_" .. steamid )
	ulx._saveMutes()
	ulx.fancyLogAdmin( calling_ply, "#A unmuted steamid #s (#s)", steamid, name )
end
local unmuteid = ulx.command( CATEGORY_NAME, "ulx unmuteid", ulx.unmuteid, "!unmuteid" )
unmuteid:addParam{ type=ULib.cmds.StringArg, hint="steamid" }
unmuteid:defaultAccess( ULib.ACCESS_ADMIN )
unmuteid:help( "Removes a persistent mute by SteamID." )

if SERVER then
	local function gimpCheck( ply, strText )
		if ply.gimp == ID_MUTE then
			if ply.ulx_mute_expires and ply.ulx_mute_expires > 0 and ply.ulx_mute_expires <= os.time() then
				ulx._applyMuteState( ply, false, 0 )
				ulx._saveMutes()
				return
			end
			return ""
		end
		if ply.gimp == ID_GIMP then
			if #gimpSays < 1 then return nil end
			return gimpSays[ math.random( #gimpSays ) ]
		end
	end
	hook.Add( "PlayerSay", "ULXGimpCheck", gimpCheck, HOOK_LOW )
end

------------------------------ Gag ------------------------------
function ulx.gag( calling_ply, target_plys, minutes, should_ungag )
	if type( minutes ) == "boolean" then
		should_ungag = minutes
		minutes = 0
	end
	minutes = tonumber( minutes ) or 0

	for i = 1, #target_plys do
		local v = target_plys[i]
		ulx._applyGagState( v, not should_ungag, minutes, calling_ply )
	end
	ulx._saveGags()

	if not should_ungag then
		if minutes > 0 then
			ulx.fancyLogAdmin( calling_ply, "#A gagged #T for #s", target_plys, ULib.secondsToStringTime( minutes * 60 ) )
		else
			ulx.fancyLogAdmin( calling_ply, "#A gagged #T", target_plys )
		end
	else
		ulx.fancyLogAdmin( calling_ply, "#A ungagged #T", target_plys )
	end
end
local gag = ulx.command( CATEGORY_NAME, "ulx gag", ulx.gag, "!gag" )
gag:addParam{ type=ULib.cmds.PlayersArg }
gag:addParam{ type=ULib.cmds.NumArg, hint="minutes, 0 for indefinite", default=0, min=0, ULib.cmds.optional, ULib.cmds.allowTimeString }
gag:addParam{ type=ULib.cmds.BoolArg, invisible=true }
gag:defaultAccess( ULib.ACCESS_ADMIN )
gag:help( "Gags target(s), disabling their microphone (supports optional duration and persists across reconnects)." )
gag:setOpposite( "ulx ungag", {_, _, _, true}, "!ungag" )

function ulx.ungagid( calling_ply, steamid )
	steamid = normalizeSteamID( steamid )
	if not ULib.isValidSteamID( steamid ) then
		ULib.tsayError( calling_ply, "Invalid SteamID.", true )
		return
	end
	local hadEntry = ulx.persistentGags[steamid] ~= nil
	local target
	for _, p in ipairs( player.GetAll() ) do
		if p:SteamID() == steamid then target = p break end
	end
	if target then
		ulx._applyGagState( target, false, 0, calling_ply )
		ulx._saveGags()
		ulx.fancyLogAdmin( calling_ply, "#A ungagged #T", target )
		return
	end
	if not hadEntry then
		ULib.tsayError( calling_ply, "No active gag found for " .. steamid .. ".", true )
		return
	end
	local name = ulx.persistentGags[steamid].name or steamid
	ulx.persistentGags[steamid] = nil
	timer.Remove( "ULX_AutoUngag_" .. steamid )
	ulx._saveGags()
	ulx.fancyLogAdmin( calling_ply, "#A ungagged steamid #s (#s)", steamid, name )
end
local ungagid = ulx.command( CATEGORY_NAME, "ulx ungagid", ulx.ungagid, "!ungagid" )
ungagid:addParam{ type=ULib.cmds.StringArg, hint="steamid" }
ungagid:defaultAccess( ULib.ACCESS_ADMIN )
ungagid:help( "Removes a persistent gag by SteamID." )

local function gagHook( listener, talker )
	if talker.ulx_gagged then
		if SERVER and talker.ulx_gag_expires and talker.ulx_gag_expires > 0 and talker.ulx_gag_expires <= os.time() then
			ulx._applyGagState( talker, false, 0 )
			ulx._saveGags()
			return
		end
		return false
	end
end
hook.Add( "PlayerCanHearPlayersVoice", "ULXGag", gagHook )

-- Anti-spam stuff
if SERVER then
	local chattime_cvar = ulx.convar( "chattime", "1.5", "<time> - Players can only chat every x seconds (anti-spam). 0 to disable.", ULib.ACCESS_ADMIN )
	local function playerSay( ply )
		if not ply.lastChatTime then ply.lastChatTime = 0 end

		local chattime = chattime_cvar:GetFloat()
		if chattime <= 0 then return end

		if ply.lastChatTime + chattime > CurTime() then
			return ""
		else
			ply.lastChatTime = CurTime()
			return
		end
	end
	hook.Add( "PlayerSay", "ulxPlayerSay", playerSay, HOOK_LOW )

	local meChatCvar = ulx.convar( "meChatEnabled", "1", "Allow players to use '/me' in chat. 0 = Disabled, 1 = Sandbox only (Default), 2 = Enabled", ULib.ACCESS_ADMIN )
	local welcomeMsgCvar = ulx.convar( "welcomemessage", "", "<msg> - This is shown to players on join.", ULib.ACCESS_ADMIN )

	local function meCheck( ply, strText, bTeam )
		local meChatEnabled = meChatCvar:GetInt()

		if ply.gimp or meChatEnabled == 0 or (meChatEnabled ~= 2 and GAMEMODE.Name ~= "Sandbox") then return end -- Don't mess

		if strText:sub( 1, 4 ) == "/me " then
			strText = string.format( "*** %s %s", ply:Nick(), strText:sub( 5 ) )
			if not bTeam then
				ULib.tsay( _, strText )
			else
				strText = "(TEAM) " .. strText
				local teamid = ply:Team()
				local players = team.GetPlayers( teamid )
				for _, ply2 in ipairs( players ) do
					ULib.tsay( ply2, strText )
				end
			end

			if game.IsDedicated() then
				Msg( strText .. "\n" ) -- Log to console
			end
			if isLogChatEnabled() then
				ulx.logString( strText )
			end

			return ""
		end

	end
	hook.Add( "PlayerSay", "ULXMeCheck", meCheck, HOOK_LOW ) -- Extremely low priority

	local function showWelcome( ply )
		local message = welcomeMsgCvar:GetString()
		if not message or message == "" then return end

		message = string.gsub( message, "%%curmap%%", game.GetMap() )
		message = string.gsub( message, "%%host%%", GetConVarString( "hostname" ) )
		message = string.gsub( message, "%%ulx_version%%", ULib.pluginVersionStr( "ULX" ) )

		ply:ChatPrint( message ) -- We're not using tsay because ULib might not be loaded yet. (client side)
	end
	hook.Add( "PlayerInitialSpawn", "ULXWelcome", showWelcome )
end
