local CATEGORY_NAME = "Utility"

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

------------------------------ Who ------------------------------
function ulx.who( calling_ply, steamid )
	if not steamid or steamid == "" then
		ULib.console( calling_ply, "ID   Name                            SteamID                Group" )

		local players = player.GetAll()
		for _, ply in ipairs( players ) do
			local id = tostring( ply:UserID() )
			local nick = utf8.force( ply:Nick() )
			local sid = ply:SteamID()
			local grp = ply:GetUserGroup()
			if SERVER and ulx.tempGroups and ulx.tempGroups[ sid ] then
				local rem = math.max( 0, ( tonumber( ulx.tempGroups[ sid ].expires ) or 0 ) - os.time() )
				grp = grp .. " (Temp: " .. ULib.secondsToStringTime( rem ) .. " left)"
			end
			local text = string.format(
				"%s%s %s%s %s%s %s",
				id, string.rep( " ", math.max( 1, 4 - id:len() ) ),
				nick, string.rep( " ", math.max( 1, 31 - utf8.len( nick ) ) ),
				sid, string.rep( " ", math.max( 1, 22 - sid:len() ) ),
				grp
			)

			ULib.console( calling_ply, text )
		end
	else
		steamid = normalizeSteamID( steamid )
		local data = ULib.ucl.getUserInfoFromID( steamid )

		if not data then
			ULib.console( calling_ply, "No information for provided id exists" )
		else
			ULib.console( calling_ply, "   ID: " .. steamid )
			ULib.console( calling_ply, " Name: " .. ( data.name or "<Unknown>" ) )
			ULib.console( calling_ply, "Group: " .. ( data.group or ULib.ACCESS_ALL ) )
			if SERVER and ulx.tempGroups and ulx.tempGroups[ steamid ] then
				local entry = ulx.tempGroups[ steamid ]
				local rem = math.max( 0, ( tonumber( entry.expires ) or 0 ) - os.time() )
				ULib.console( calling_ply, " Temp: Expires in " .. ULib.secondsToStringTime( rem ) .. " (returns to " .. ( entry.return_group or ULib.ACCESS_ALL ) .. ")" )
			end
		end
	end
end
local who = ulx.command( CATEGORY_NAME, "ulx who", ulx.who )
who:addParam{ type=ULib.cmds.StringArg, hint="steamid", ULib.cmds.optional }
who:defaultAccess( ULib.ACCESS_ALL )
who:help( "See information about currently online users." )

------------------------------ Recently Disconnected (Anti-LTAP) ------------------------------
ulx.recentDisconnects = ulx.recentDisconnects or {}
local MAX_RECENT_DISCONNECTS = 30

if SERVER then
	local function addRecentDisconnect( ply )
		if not IsValid( ply ) or ply:IsBot() then return end
		local sid = ply:SteamID()
		if not sid or sid == "" or sid == "BOT" or sid == "NULL" then return end

		for i = #ulx.recentDisconnects, 1, -1 do
			if ulx.recentDisconnects[i].steamid == sid then
				table.remove( ulx.recentDisconnects, i )
			end
		end

		table.insert( ulx.recentDisconnects, 1, {
			name = ply:Nick(),
			steamid = sid,
			time = os.time(),
		} )

		while #ulx.recentDisconnects > MAX_RECENT_DISCONNECTS do
			table.remove( ulx.recentDisconnects )
		end

		if xgui and xgui.sendDataTable then
			xgui.sendDataTable( {}, "recentdisconnects" )
		end
	end
	hook.Add( "PlayerDisconnected", "ULXTrackRecentDisconnects", addRecentDisconnect, HOOK_MONITOR_HIGH )

	local function clearRejoinedDisconnect( ply )
		if not IsValid( ply ) or ply:IsBot() then return end
		local sid = ply:SteamID()
		local changed = false
		for i = #ulx.recentDisconnects, 1, -1 do
			if ulx.recentDisconnects[i].steamid == sid then
				table.remove( ulx.recentDisconnects, i )
				changed = true
			end
		end
		if changed and xgui and xgui.sendDataTable then
			xgui.sendDataTable( {}, "recentdisconnects" )
		end
	end
	hook.Add( "PlayerInitialSpawn", "ULXClearRejoinedDisconnect", clearRejoinedDisconnect, HOOK_MONITOR_HIGH )
end

function ulx.recent( calling_ply )
	if #ulx.recentDisconnects == 0 then
		ULib.tsay( calling_ply, "No players have disconnected recently.", true )
		return
	end

	ULib.console( calling_ply, "Recently Disconnected Players (newest first):" )
	ULib.console( calling_ply, string.format( "%-28s %-22s %s", "Name", "SteamID", "Left" ) )
	local now = os.time()
	for _, entry in ipairs( ulx.recentDisconnects ) do
		local ago = math.max( 0, now - ( entry.time or now ) )
		local agoStr = ULib.secondsToStringTime( ago ) .. " ago"
		local name = utf8.force( entry.name or "<Unknown>" )
		ULib.console( calling_ply, string.format( "%-28s %-22s %s", name:sub( 1, 28 ), entry.steamid, agoStr ) )
	end
	if IsValid( calling_ply ) then
		ULib.tsay( calling_ply, "Printed " .. #ulx.recentDisconnects .. " recently disconnected player(s) to your console.", true )
	end
end
local recent = ulx.command( CATEGORY_NAME, "ulx recent", ulx.recent, "!recent" )
recent:defaultAccess( ULib.ACCESS_ADMIN )
recent:help( "Lists recently disconnected players and their SteamIDs." )

------------------------------ Version ------------------------------
function ulx.versionCmd( calling_ply )
	ULib.tsay( calling_ply, "ULib " .. ULib.pluginVersionStr("ULib"), true )
	ULib.tsay( calling_ply, "ULX " .. ULib.pluginVersionStr("ULX"), true )
end
local version = ulx.command( CATEGORY_NAME, "ulx version", ulx.versionCmd, "!version" )
version:defaultAccess( ULib.ACCESS_ALL )
version:help( "See version information." )

------------------------------ Map ------------------------------
function ulx.map( calling_ply, map, gamemode )
	if not gamemode or gamemode == "" then
		ulx.fancyLogAdmin( calling_ply, "#A changed the map to #s", map )
	else
		ulx.fancyLogAdmin( calling_ply, "#A changed the map to #s with gamemode #s", map, gamemode )
	end
	if gamemode and gamemode ~= "" then
		game.ConsoleCommand( "gamemode " .. gamemode .. "\n" )
	end
	game.ConsoleCommand( "changelevel " .. map ..  "\n" )
end
local map = ulx.command( CATEGORY_NAME, "ulx map", ulx.map, "!map" )
map:addParam{ type=ULib.cmds.StringArg, completes=ulx.maps, hint="map", error="invalid map \"%s\" specified", ULib.cmds.restrictToCompletes }
map:addParam{ type=ULib.cmds.StringArg, completes=ulx.gamemodes, hint="gamemode", error="invalid gamemode \"%s\" specified", ULib.cmds.restrictToCompletes, ULib.cmds.optional }
map:defaultAccess( ULib.ACCESS_ADMIN )
map:help( "Changes map and gamemode." )

function ulx.kick( calling_ply, target_ply, reason )
	if target_ply:IsListenServerHost() then
		ULib.tsayError( calling_ply, "This player is immune to kicking", true )
		return
	end

	if reason and reason ~= "" then
		ulx.fancyLogAdmin( calling_ply, "#A kicked #T (#s)", target_ply, reason )
	else
		reason = nil
		ulx.fancyLogAdmin( calling_ply, "#A kicked #T", target_ply )
	end
	-- Delay by 1 frame to ensure the chat hook finishes with player intact. Prevents a crash.
	ULib.queueFunctionCall( ULib.kick, target_ply, reason, calling_ply )
end
local kick = ulx.command( CATEGORY_NAME, "ulx kick", ulx.kick, "!kick" )
kick:addParam{ type=ULib.cmds.PlayerArg }
kick:addParam{ type=ULib.cmds.StringArg, hint="reason", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes=ulx.common_kick_reasons }
kick:defaultAccess( ULib.ACCESS_ADMIN )
kick:help( "Kicks target." )

------------------------------ Ban ------------------------------
function ulx.ban( calling_ply, target_ply, minutes, reason )
	if target_ply:IsListenServerHost() or target_ply:IsBot() then
		ULib.tsayError( calling_ply, "This player is immune to banning", true )
		return
	end

	local time = "for #s"
	if minutes == 0 then time = "permanently" end
	local str = "#A banned #T " .. time
	if reason and reason ~= "" then str = str .. " (#s)" end
	ulx.fancyLogAdmin( calling_ply, str, target_ply, minutes ~= 0 and ULib.secondsToStringTime( minutes * 60 ) or reason, reason )
	-- Delay by 1 frame to ensure any chat hook finishes with player intact. Prevents a crash.
	ULib.queueFunctionCall( ULib.kickban, target_ply, minutes, reason, calling_ply )
end
local ban = ulx.command( CATEGORY_NAME, "ulx ban", ulx.ban, "!ban", false, false, true )
ban:addParam{ type=ULib.cmds.PlayerArg }
ban:addParam{ type=ULib.cmds.NumArg, hint="minutes, 0 for perma", ULib.cmds.optional, ULib.cmds.allowTimeString, min=0 }
ban:addParam{ type=ULib.cmds.StringArg, hint="reason", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes=ulx.common_kick_reasons }
ban:defaultAccess( ULib.ACCESS_ADMIN )
ban:help( "Bans target." )

local function groupInheritsFromOrIs( targetGroup, checkGroup )
	if not targetGroup or not checkGroup then return false end
	if targetGroup == checkGroup then return true end
	if checkGroup == ULib.ACCESS_ALL then return true end
	local cur = targetGroup
	local visited = {}
	while cur and not visited[ cur ] do
		visited[ cur ] = true
		if cur == checkGroup then return true end
		cur = ULib.ucl.groupInheritsFrom( cur )
	end
	return false
end

function ulx.canTargetSteamID( calling_ply, steamid, target_ply )
	if not IsValid( calling_ply ) then return true end -- Console can target anyone

	local callerGroup = calling_ply:GetUserGroup()
	local groupInfo = ULib.ucl.groups[ callerGroup ]
	local canTarget = groupInfo and groupInfo.can_target
	if not canTarget or canTarget == "" or canTarget == "*" then
		return true
	end

	-- Online target: use ULib's native target matching
	if IsValid( target_ply ) then
		local allowed = ULib.getUsers( canTarget, true, calling_ply )
		if istable( allowed ) then
			for _, p in ipairs( allowed ) do
				if p == target_ply then return true end
			end
		end
		return false
	end

	-- Offline target: evaluate caller's can_target against registered UCL group
	steamid = normalizeSteamID( steamid )
	local userInfo = ULib.ucl.users[ steamid ]
	local targetGroup = ( userInfo and userInfo.group ) or ULib.ACCESS_ALL
	local isSelf = ( calling_ply:SteamID() == steamid )

	local tokens = string.Explode( ",", canTarget )
	local hasPositiveRule = false
	local matchedPositive = false

	for _, rawTok in ipairs( tokens ) do
		local tok = string.Trim( rawTok )
		if tok ~= "" then
			local negated = ( tok:sub( 1, 1 ) == "!" )
			if negated then tok = tok:sub( 2 ) end

			local matches = false
			if tok == "*" then
				matches = true
			elseif tok == "^" then
				matches = isSelf
			elseif tok:sub( 1, 1 ) == "%" then
				matches = groupInheritsFromOrIs( targetGroup, tok:sub( 2 ) )
			elseif tok:sub( 1, 1 ) == "#" then
				matches = ( targetGroup == tok:sub( 2 ) )
			elseif tok:sub( 1, 1 ) == "$" then
				matches = ( normalizeSteamID( tok:sub( 2 ) ) == steamid )
			end

			if negated then
				if matches then return false end
			else
				hasPositiveRule = true
				if matches then matchedPositive = true end
			end
		end
	end

	if hasPositiveRule and not matchedPositive then
		return false
	end
	return true
end

------------------------------ BanID ------------------------------
function ulx.banid( calling_ply, steamid, minutes, reason )
	steamid = normalizeSteamID( steamid )
	if not ULib.isValidSteamID( steamid ) then
		ULib.tsayError( calling_ply, "Invalid steamid." )
		return
	end

	local name, target_ply
	local plys = player.GetAll()
	for i=1, #plys do
		if plys[ i ]:SteamID() == steamid then
			target_ply = plys[ i ]
			name = target_ply:Nick()
			break
		end
	end

	if target_ply and (target_ply:IsListenServerHost() or target_ply:IsBot()) then
		ULib.tsayError( calling_ply, "This player is immune to banning", true )
		return
	end

	if not ulx.canTargetSteamID( calling_ply, steamid, target_ply ) then
		local display = name or ( ULib.ucl.users[ steamid ] and ULib.ucl.users[ steamid ].name ) or steamid
		ULib.tsayError( calling_ply, "You cannot target " .. display .. "!", true )
		return
	end

	local time = "for #s"
	if minutes == 0 then time = "permanently" end
	local str = "#A banned steamid #s "
	displayid = steamid
	if name then
		displayid = displayid .. "(" .. name .. ") "
	end
	str = str .. time
	if reason and reason ~= "" then str = str .. " (#4s)" end
	ulx.fancyLogAdmin( calling_ply, str, displayid, minutes ~= 0 and ULib.secondsToStringTime( minutes * 60 ) or reason, reason )
	-- Delay by 1 frame to ensure any chat hook finishes with player intact. Prevents a crash.
	ULib.queueFunctionCall( ULib.addBan, steamid, minutes, reason, name, calling_ply )
end
local banid = ulx.command( CATEGORY_NAME, "ulx banid", ulx.banid, "!banid", false, false, true )
banid:addParam{ type=ULib.cmds.StringArg, hint="steamid" }
banid:addParam{ type=ULib.cmds.NumArg, hint="minutes, 0 for perma", ULib.cmds.optional, ULib.cmds.allowTimeString, min=0 }
banid:addParam{ type=ULib.cmds.StringArg, hint="reason", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes=ulx.common_kick_reasons }
banid:defaultAccess( ULib.ACCESS_SUPERADMIN )
banid:help( "Bans steamid." )

function ulx.unban( calling_ply, steamid )
	steamid = normalizeSteamID( steamid )
	if not ULib.isValidSteamID( steamid ) then
		ULib.tsayError( calling_ply, "Invalid steamid." )
		return
	end

	name = ULib.bans[ steamid ] and ULib.bans[ steamid ].name

	ULib.unban( steamid, calling_ply )
	if name then
		ulx.fancyLogAdmin( calling_ply, "#A unbanned steamid #s", steamid .. " (" .. name .. ")" )
	else
		ulx.fancyLogAdmin( calling_ply, "#A unbanned steamid #s", steamid )
	end
end
local unban = ulx.command( CATEGORY_NAME, "ulx unban", ulx.unban, "!unban", false, false, true )
unban:addParam{ type=ULib.cmds.StringArg, hint="steamid" }
unban:defaultAccess( ULib.ACCESS_ADMIN )
unban:help( "Unbans steamid." )

------------------------------ Noclip ------------------------------
function ulx.noclip( calling_ply, target_plys )
	if not target_plys[ 1 ]:IsValid() then
		Msg( "You are god, you are not constrained by walls built by mere mortals.\n" )
		return
	end

	local affected_plys = {}
	for i=1, #target_plys do
		local v = target_plys[ i ]

		if v.NoNoclip then
			ULib.tsayError( calling_ply, v:Nick() .. " can't be noclipped right now.", true )
		else
			if v:GetMoveType() == MOVETYPE_WALK then
				v:SetMoveType( MOVETYPE_NOCLIP )
				table.insert( affected_plys, v )
			elseif v:GetMoveType() == MOVETYPE_NOCLIP then
				v:SetMoveType( MOVETYPE_WALK )
				table.insert( affected_plys, v )
			else -- Ignore if they're an observer
				ULib.tsayError( calling_ply, v:Nick() .. " can't be noclipped right now.", true )
			end
		end
	end

	if #affected_plys > 0 then
		ulx.fancyLogAdmin( calling_ply, "#A toggled noclip on #T", affected_plys )
	end
end
local noclip = ulx.command( CATEGORY_NAME, "ulx noclip", ulx.noclip, "!noclip" )
noclip:addParam{ type=ULib.cmds.PlayersArg, ULib.cmds.optional }
noclip:defaultAccess( ULib.ACCESS_ADMIN )
noclip:help( "Toggles noclip on target(s)." )

if SERVER then
	util.AddNetworkString( "ulx_spectate_state" )
end

local function sendSpectateState( ply, active, target, mode )
	if not IsValid( ply ) then return end
	net.Start( "ulx_spectate_state" )
		net.WriteBool( active )
		if active then
			net.WriteEntity( target )
			net.WriteUInt( mode or OBS_MODE_IN_EYE, 4 )
		end
	net.Send( ply )
end

local function getSpectatablePlayers( calling_ply, exclude_ply )
	local access, tag = ULib.ucl.query( calling_ply, "ulx spectate" )
	local targets = nil
	local cmdObj = ULib.cmds.translatedCmds["ulx spectate"]
	if cmdObj and cmdObj.args[2] then
		local restrictions = {}
		local argTag = tag and ULib.splitArgs( tag, "<", ">" )[1]
		ULib.cmds.PlayerArg.processRestrictions( restrictions, calling_ply, cmdObj.args[2], argTag )
		targets = restrictions.restrictedTargets
	end

	if targets == false then
		return {}
	elseif targets == nil then
		targets = player.GetAll()
	end

	local valid = {}
	for _, p in ipairs( targets ) do
		if IsValid( p ) and p ~= calling_ply and p ~= exclude_ply then
			table.insert( valid, p )
		end
	end
	table.sort( valid, function( a, b ) return string.lower( a:Nick() ) < string.lower( b:Nick() ) end )
	return valid
end

function ulx.spectate( calling_ply, target_ply )
	if not calling_ply:IsValid() then
		Msg( "You can't spectate from dedicated server console.\n" )
		return
	end

	-- Check if player is already spectating. If so, stop spectating so we can start again
	local hookTable = hook.GetTable()["KeyPress"]
	if hookTable and hookTable["ulx_unspectate_" .. calling_ply:EntIndex()] then
		hook.Call( "KeyPress", _, calling_ply, IN_FORWARD )
	end

	if ulx.getExclusive( calling_ply, calling_ply ) then
		ULib.tsayError( calling_ply, ulx.getExclusive( calling_ply, calling_ply ), true )
		return
	end

	ULib.getSpawnInfo( calling_ply )

	local pos = calling_ply:GetPos()
	local ang = calling_ply:GetAngles()
	local wasAlive = calling_ply:Alive()
	local curTarget = target_ply
	local curMode = OBS_MODE_IN_EYE
	local entIdx = calling_ply:EntIndex()

	local function stopSpectate( ply )
		if ply ~= calling_ply then return end

		hook.Remove( "PlayerSpawn", "ulx_unspectatedspawn_" .. entIdx )
		hook.Remove( "KeyPress", "ulx_unspectate_" .. entIdx )
		hook.Remove( "PlayerDisconnected", "ulx_unspectatedisconnect_" .. entIdx )

		if IsValid( ply ) then
			if ply.ULXHasGod then ply:GodEnable() end
			ply:UnSpectate()
			sendSpectateState( ply, false )
			if IsValid( curTarget ) then
				ulx.fancyLogAdmin( calling_ply, true, "#A stopped spectating #T", curTarget )
			else
				ulx.fancyLogAdmin( calling_ply, true, "#A stopped spectating" )
			end
			ulx.clearExclusive( calling_ply )
		end
	end
	hook.Add( "PlayerSpawn", "ulx_unspectatedspawn_" .. entIdx, stopSpectate, HOOK_MONITOR_HIGH )

	local function exitSpectate( ply )
		hook.Remove( "PlayerSpawn", "ulx_unspectatedspawn_" .. entIdx )
		if IsValid( ply ) then
			if wasAlive then
				ULib.spawn( ply, true )
			end
			stopSpectate( ply )
			ply:SetPos( pos )
			ply:SetAngles( ang )
		end
	end

	local function cycleTarget( step, exclude )
		local list = getSpectatablePlayers( calling_ply, exclude )
		if #list == 0 then return false end

		local curIdx = 0
		for i, p in ipairs( list ) do
			if p == curTarget then
				curIdx = i
				break
			end
		end

		local nextIdx
		if curIdx == 0 then
			nextIdx = 1
		else
			nextIdx = ( ( curIdx - 1 + step ) % #list ) + 1
		end

		curTarget = list[nextIdx]
		calling_ply:Spectate( curMode )
		calling_ply:SpectateEntity( curTarget )
		sendSpectateState( calling_ply, true, curTarget, curMode )
		ulx.fancyLogAdmin( calling_ply, true, "#A began spectating #T", curTarget )
		return true
	end

	local function spectateKeyPress( ply, key )
		if calling_ply ~= ply then return end

		if key == IN_ATTACK then
			cycleTarget( 1 )
			return
		elseif key == IN_ATTACK2 then
			cycleTarget( -1 )
			return
		elseif key == IN_RELOAD or key == IN_JUMP then
			curMode = ( curMode == OBS_MODE_IN_EYE ) and OBS_MODE_CHASE or OBS_MODE_IN_EYE
			calling_ply:Spectate( curMode )
			if IsValid( curTarget ) then calling_ply:SpectateEntity( curTarget ) end
			sendSpectateState( calling_ply, true, curTarget, curMode )
			return
		end

		if key ~= IN_FORWARD and key ~= IN_BACK and key ~= IN_MOVELEFT and key ~= IN_MOVERIGHT then return end
		exitSpectate( ply )
	end
	hook.Add( "KeyPress", "ulx_unspectate_" .. entIdx, spectateKeyPress, HOOK_MONITOR_LOW )

	local function disconnect( ply )
		if ply == calling_ply then
			hook.Remove( "PlayerSpawn", "ulx_unspectatedspawn_" .. entIdx )
			hook.Remove( "KeyPress", "ulx_unspectate_" .. entIdx )
			hook.Remove( "PlayerDisconnected", "ulx_unspectatedisconnect_" .. entIdx )
			ulx.clearExclusive( calling_ply )
		elseif ply == curTarget then
			if not cycleTarget( 1, ply ) then
				ULib.tsay( calling_ply, "Spectate target disconnected; exiting spectate.", true )
				exitSpectate( calling_ply )
			else
				ULib.tsay( calling_ply, "Previous target disconnected; switched to " .. curTarget:Nick() .. ".", true )
			end
		end
	end
	hook.Add( "PlayerDisconnected", "ulx_unspectatedisconnect_" .. entIdx, disconnect, HOOK_MONITOR_HIGH )

	calling_ply:Spectate( curMode )
	calling_ply:SpectateEntity( curTarget )
	calling_ply:StripWeapons()
	sendSpectateState( calling_ply, true, curTarget, curMode )

	ULib.tsay( calling_ply, "Spectating " .. curTarget:Nick() .. " — LMB/RMB: cycle targets, R/Space: toggle view, WASD: exit.", true )
	ulx.setExclusive( calling_ply, "spectating" )

	ulx.fancyLogAdmin( calling_ply, true, "#A began spectating #T", curTarget )
end

if CLIENT then
	local spectateHUD = { active = false, target = nil, mode = OBS_MODE_IN_EYE }

	net.Receive( "ulx_spectate_state", function()
		spectateHUD.active = net.ReadBool()
		if spectateHUD.active then
			spectateHUD.target = net.ReadEntity()
			spectateHUD.mode = net.ReadUInt( 4 )
		else
			spectateHUD.target = nil
		end
	end )

	hook.Add( "HUDPaint", "ULXSpectateHUD", function()
		if not spectateHUD.active or not IsValid( spectateHUD.target ) then return end

		local th = ( xgui and xgui.theme and xgui.theme.get ) and xgui.theme.get() or {
			bgWindow = Color( 19, 23, 32, 235 ),
			border = Color( 49, 60, 82 ),
			text = Color( 241, 245, 249 ),
			textMuted = Color( 148, 163, 184 ),
			accent = Color( 56, 189, 248 ),
		}
		local titleFont = ( xgui and xgui.theme ) and "XGUI_BodyBold" or "DermaDefaultBold"
		local subFont = ( xgui and xgui.theme ) and "XGUI_Small" or "DermaDefault"

		local target = spectateHUD.target
		local modeName = ( spectateHUD.mode == OBS_MODE_IN_EYE ) and "First-Person" or "Third-Person"
		local topLine = string.format( "Spectating: %s [%s]  |  %s", target:Nick(), target:GetUserGroup(), modeName )
		local bottomLine = "LMB / RMB: Cycle Target   |   R / Space: Toggle View   |   WASD: Exit"

		surface.SetFont( titleFont )
		local tw1 = surface.GetTextSize( topLine )
		surface.SetFont( subFont )
		local tw2 = surface.GetTextSize( bottomLine )
		local boxW = math.max( tw1, tw2 ) + 36
		local boxH = 52
		local bx = math.floor( ( ScrW() - boxW ) * 0.5 )
		local by = ScrH() - boxH - 28

		draw.RoundedBox( 10, bx, by, boxW, boxH, th.border )
		draw.RoundedBox( 9, bx + 1, by + 1, boxW - 2, boxH - 2, th.bgWindow )
		draw.RoundedBox( 2, bx + 10, by + 10, 3, boxH - 20, th.accent )

		draw.SimpleText( topLine, titleFont, bx + 22, by + 18, th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( bottomLine, subFont, bx + 22, by + 36, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end )
end
local spectate = ulx.command( CATEGORY_NAME, "ulx spectate", ulx.spectate, "!spectate", true )
spectate:addParam{ type=ULib.cmds.PlayerArg, target="!^" }
spectate:defaultAccess( ULib.ACCESS_ADMIN )
spectate:help( "Spectate target." )

function ulx.addForcedDownload( path )
	if ULib.fileIsDir( path ) then
		files = ULib.filesInDir( path )
		for _, v in ipairs( files ) do
			ulx.addForcedDownload( path .. "/" .. v )
		end
	elseif ULib.fileExists( path ) then
		resource.AddFile( path )
	else
		Msg( "[ULX] ERROR: Tried to add nonexistent or empty file to forced downloads '" .. path .. "'\n" )
	end
end

function ulx.debuginfo( calling_ply )
	local str = string.format( "ULX version: %s\nULib version: %s\n", ULib.pluginVersionStr( "ULX" ), ULib.pluginVersionStr( "ULib" ) )
	str = str .. string.format( "Gamemode: %s\nMap: %s\n", GAMEMODE.Name, game.GetMap() )
	str = str .. "Dedicated server: " .. tostring( game.IsDedicated() ) .. "\n\n"

	local players = player.GetAll()
	str = str .. string.format( "Currently connected players:\nNick%s steamid%s uid%s id lsh\n", str.rep( " ", 27 ), str.rep( " ", 12 ), str.rep( " ", 7 ) )
	for _, ply in ipairs( players ) do
		local id = string.format( "%i", ply:EntIndex() )
		local steamid = ply:SteamID()
		local uid = tostring( ply:UniqueID() )
		local name = utf8.force( ply:Nick() )

		local plyline = name .. str.rep( " ", 32 - utf8.len( name ) ) -- Name
		plyline = plyline .. steamid .. str.rep( " ", 20 - steamid:len() ) -- Steamid
		plyline = plyline .. uid .. str.rep( " ", 11 - uid:len() ) -- Steamid
		plyline = plyline .. id .. str.rep( " ", 3 - id:len() ) -- id
		if ply:IsListenServerHost() then
			plyline = plyline .. "y	  "
		else
			plyline = plyline .. "n	  "
		end

		str = str .. plyline .. "\n"
	end

	local gmoddefault = ULib.parseKeyValues( ULib.stripComments( ULib.fileRead( "settings/users.txt", true ), "//" ) ) or {}
	str = str .. "\n\nULib.ucl.users (#=" .. table.Count( ULib.ucl.users ) .. "):\n" .. ulx.dumpTable( ULib.ucl.users, 1 ) .. "\n\n"
	str = str .. "ULib.ucl.groups (#=" .. table.Count( ULib.ucl.groups ) .. "):\n" .. ulx.dumpTable( ULib.ucl.groups, 1 ) .. "\n\n"
	str = str .. "ULib.ucl.authed (#=" .. table.Count( ULib.ucl.authed ) .. "):\n" .. ulx.dumpTable( ULib.ucl.authed, 1 ) .. "\n\n"
	str = str .. "Garrysmod default file (#=" .. table.Count( gmoddefault ) .. "):\n" .. ulx.dumpTable( gmoddefault, 1 ) .. "\n\n"

	str = str .. "Active workshop addons on this server:\n"
	local addons = engine.GetAddons()
	for i=1, #addons do
		local addon = addons[i]
		if addon.mounted then
			local name = utf8.force( addon.title )
			str = str .. string.format( "%s%s workshop ID %s\n", name, str.rep( " ", 32 - utf8.len( name ) ), addon.file:gsub( "%D", "" ) )
		end
	end
	str = str .. "\n"

	str = str .. "Active legacy addons on this server:\n"
	local _, possibleaddons = file.Find( "addons/*", "GAME" )
	for _, addon in ipairs( possibleaddons ) do
		if not ULib.findInTable( {"checkers", "chess", "common", "go", "hearts", "spades"}, addon:lower() ) then -- Not sure what these addon folders are
			local name = addon
			local author, version, date
			if ULib.fileExists( "addons/" .. addon .. "/addon.txt" ) then
				local t = ULib.parseKeyValues( ULib.stripComments( ULib.fileRead( "addons/" .. addon .. "/addon.txt" ), "//" ) )
				if t and t.AddonInfo then
					t = t.AddonInfo
					if t.name then name = t.name end
					if t.version then version = t.version end
					if tonumber( version ) then version = string.format( "%g", version ) end -- Removes innaccuracy in floating point numbers
					if t.author_name then author = t.author_name end
					if t.up_date then date = t.up_date end
				end
			end

			name = utf8.force( name )
			str = str .. name .. str.rep( " ", 32 - utf8.len( name ) )
			if author then
				str = string.format( "%s by %s%s", str, author, version and "," or "" )
			end

			if version then
				str = str .. " version " .. version
			end

			if date then
				str = string.format( "%s (%s)", str, date )
			end
			str = str .. "\n"
		end
	end

	ULib.fileWrite( "data/ulx/debugdump.txt", str )
	Msg( "Debug information written to garrysmod/data/ulx/debugdump.txt on server.\n" )
end
local debuginfo = ulx.command( CATEGORY_NAME, "ulx debuginfo", ulx.debuginfo )
debuginfo:help( "Dump some debug information." )

function ulx.resettodefaults( calling_ply, param )
	if param ~= "FORCE" then
		local str = "Are you SURE about this? It will remove ulx-created temporary bans, configs, groups, EVERYTHING!"
		local str2 = "If you're sure, type \"ulx resettodefaults FORCE\""
		if calling_ply:IsValid() then
			ULib.tsayError( calling_ply, str, true )
			ULib.tsayError( calling_ply, str2, true )
		else
			Msg( str .. "\n" )
			Msg( str2 .. "\n" )
		end
		return
	end

	ULib.fileDelete( "data/ulx/adverts.txt" )
	ULib.fileDelete( "data/ulx/banreasons.txt" )
	ULib.fileDelete( "data/ulx/config.txt" )
	ULib.fileDelete( "data/ulx/downloads.txt" )
	ULib.fileDelete( "data/ulx/gimps.txt" )
	ULib.fileDelete( "data/ulx/sbox_limits.txt" )
	ULib.fileDelete( "data/ulx/votemaps.txt" )
	ULib.fileDelete( "data/ulib/bans.txt" )
	ULib.fileDelete( "data/ulib/groups.txt" )
	ULib.fileDelete( "data/ulib/misc_registered.txt" )
	ULib.fileDelete( "data/ulib/users.txt" )
	
  	if sql.TableExists( "ulib_bans" ) then
    		sql.Query( "DROP TABLE ulib_bans" )
	end
	
  	if sql.TableExists( "ulib_users" ) then
    		sql.Query( "DROP TABLE ulib_users" )
	end

	local str = "Please change levels to finish the reset"
	if calling_ply:IsValid() then
		ULib.tsayError( calling_ply, str, true )
	else
		Msg( str .. "\n" )
	end

	ulx.fancyLogAdmin( calling_ply, "#A reset all ULX and ULib configuration" )
end
local resettodefaults = ulx.command( CATEGORY_NAME, "ulx resettodefaults", ulx.resettodefaults )
resettodefaults:addParam{ type=ULib.cmds.StringArg, ULib.cmds.optional }
resettodefaults:help( "Resets ALL ULX and ULib configuration!" )

if SERVER then
	local ulx_kickAfterNameChanges = 			ulx.convar( "kickAfterNameChanges", "0", "<number> - Players can only change their name x times every ulx_kickAfterNameChangesCooldown seconds. 0 to disable.", ULib.ACCESS_ADMIN )
	local ulx_kickAfterNameChangesCooldown = 	ulx.convar( "kickAfterNameChangesCooldown", "60", "<time> - Players can change their name ulx_kickAfterXNameChanges times every x seconds.", ULib.ACCESS_ADMIN )
	local ulx_kickAfterNameChangesWarning = 	ulx.convar( "kickAfterNameChangesWarning", "1", "<1/0> - Display a warning to users to let them know how many more times they can change their name.", ULib.ACCESS_ADMIN )
	ulx.nameChangeTable = ulx.nameChangeTable or {}

	local function checkNameChangeLimit( ply, oldname, newname )
		local maxAttempts = ulx_kickAfterNameChanges:GetInt()
		local duration = ulx_kickAfterNameChangesCooldown:GetInt()
		local showWarning = ulx_kickAfterNameChangesWarning:GetInt()

		if maxAttempts ~= 0 then
			if not ulx.nameChangeTable[ply:SteamID()] then
				ulx.nameChangeTable[ply:SteamID()] = {}
			end

			for i=#ulx.nameChangeTable[ply:SteamID()], 1, -1 do
				if CurTime() - ulx.nameChangeTable[ply:SteamID()][i] > duration then
					table.remove( ulx.nameChangeTable[ply:SteamID()], i )
				end
			end

			table.insert( ulx.nameChangeTable[ply:SteamID()], CurTime() )

			local curAttempts = #ulx.nameChangeTable[ply:SteamID()]

			if curAttempts >= maxAttempts then
				ULib.kick( ply, "Changed name too many times" )
			else
				if showWarning == 1 then
					ULib.tsay( ply, "Warning: You have changed your name " .. curAttempts .. " out of " .. maxAttempts .. " time" .. ( maxAttempts ~= 1 and "s" ) .. " in the past " .. duration .. " second" .. ( duration ~= 1 and "s" ) )
				end
			end
		end
	end
	hook.Add( "ULibPlayerNameChanged", "ULXCheckNameChangeLimit", checkNameChangeLimit )
end

--------------------
--	   Hooks	  --
--------------------
-- This cvar also exists in DarkRP (thanks, FPtje)
local cl_cvar_pickup = "cl_pickupplayers"
if CLIENT then CreateClientConVar( cl_cvar_pickup, "1", true, true ) end
local function playerPickup( ply, ent )
	local access, tag = ULib.ucl.query( ply, "ulx physgunplayer" )
	if ent:GetClass() == "player" and ULib.isSandbox() and access and not ent.NoNoclip and not ent.frozen and ply:GetInfoNum( cl_cvar_pickup, 1 ) == 1 then
		-- Extra restrictions! UCL wasn't designed to handle this sort of thing so we're putting it in by hand...
		local restrictions = {}
		ULib.cmds.PlayerArg.processRestrictions( restrictions, ply, {}, tag and ULib.splitArgs( tag )[ 1 ] )
		if restrictions.restrictedTargets == false or (restrictions.restrictedTargets and not table.HasValue( restrictions.restrictedTargets, ent )) then
			return
		end

		ent:SetMoveType( MOVETYPE_NONE ) -- So they don't bounce
		return true
	end
end
hook.Add( "PhysgunPickup", "ulxPlayerPickup", playerPickup, HOOK_HIGH ) -- Allow admins to move players. Call before the prop protection hook.
if SERVER then ULib.ucl.registerAccess( "ulx physgunplayer", ULib.ACCESS_ADMIN, "Ability to physgun other players", "Other" ) end

local function playerDrop( ply, ent )
	if ent:GetClass() == "player" then
		ent:SetMoveType( MOVETYPE_WALK )
	end
end
hook.Add( "PhysgunDrop", "ulxPlayerDrop", playerDrop )
