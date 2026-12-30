--sv_logs -- Server-side live log ring buffer & historical log archive reader for XGUI

local logs = {}
local MAX_LIVE_ENTRIES = 500
local PAGE_SIZE = 100

ulx.liveLogBuffer = ulx.liveLogBuffer or {}
logs.subscribers = logs.subscribers or {}
logs.lastRequest = logs.lastRequest or {}

local function classifyLogLine( text, explicitCategory, logToMain )
	if explicitCategory and explicitCategory ~= "" then
		return explicitCategory
	end
	if not text or text == "" then return "other" end

	if text:find( "spawned model ", 1, true )
		or text:find( "spawned ragdoll ", 1, true )
		or text:find( "spawned effect ", 1, true )
		or text:find( "spawned vehicle ", 1, true )
		or text:find( "spawned sent ", 1, true )
		or text:find( "spawned NPC ", 1, true ) then
		return "spawns"
	end

	if text:StartWith( "Client \"" )
		or text:StartWith( "Dropped \"" )
		or text:find( " changed their name to ", 1, true ) then
		return "connections"
	end

	if text:find( " was killed by ", 1, true )
		or text:find( " killed ", 1, true )
		or text:EndsWith( " suicided!" ) then
		return "deaths"
	end

	if text:StartWith( "New map: " )
		or text:StartWith( "Server is shutting down" )
		or text:StartWith( "<Logging continued" ) then
		return "other"
	end

	if logToMain then
		return "admin"
	end

	if text:StartWith( "(TEAM) " ) or text:find( ": ", 1, true ) then
		return "chat"
	end

	return "admin"
end

local function getLogDirPath()
	local cvar = GetConVar( "ulx_logDir" )
	local dir = ( cvar and cvar:GetString() or "ulx_logs" ):gsub( "[\\/]+$", "" )
	if dir == "" then dir = "ulx_logs" end
	return dir
end

local function listLogFiles()
	local dir = getLogDirPath()
	local files = file.Find( dir .. "/*.txt", "DATA" ) or {}
	-- Sort newest first (MM-DD-YY.txt -> sort by YY-MM-DD descending, fallback alpha desc)
	table.sort( files, function( a, b )
		local am, ad, ay = a:match( "^(%d%d)%-(%d%d)%-(%d%d)%.txt$" )
		local bm, bd, by = b:match( "^(%d%d)%-(%d%d)%-(%d%d)%.txt$" )
		if am and bm then
			local ka = ay .. am .. ad
			local kb = by .. bm .. bd
			if ka ~= kb then return ka > kb end
		end
		return a > b
	end )
	return files
end

local function parseArchiveFile( filename )
	if type( filename ) ~= "string" or not filename:match( "^[%w_%-]+%.txt$" ) then
		return nil, "Invalid log filename."
	end
	local path = getLogDirPath() .. "/" .. filename
	if not file.Exists( path, "DATA" ) then
		return nil, "Log file not found."
	end

	local raw = file.Read( path, "DATA" )
	if not raw then
		return nil, "Unable to read log file."
	end

	local entries = {}
	for line in raw:gmatch( "[^\r\n]+" ) do
		local trimmed = line:Trim()
		if trimmed ~= "" then
			local tStr, body = trimmed:match( "^%[(%d%d:%d%d:%d%d)%]%s*(.*)$" )
			if not tStr then
				tStr = "--:--:--"
				body = trimmed
			end
			table.insert( entries, {
				time = tStr,
				category = classifyLogLine( body, nil, false ),
				text = body,
			} )
		end
	end

	-- Reverse so newest entries appear at top
	local reversed = {}
	for i = #entries, 1, -1 do
		table.insert( reversed, entries[i] )
	end
	return reversed
end

function logs.init()
	ULib.ucl.registerAccess( "xgui_viewlogs", ULib.ACCESS_ADMIN, "Allows viewing live and historical ULX logs in XGUI.", "XGUI" )

	util.AddNetworkString( "XGUI.RequestLogs" )
	util.AddNetworkString( "XGUI.LogsResponse" )
	util.AddNetworkString( "XGUI.LogsSubscribe" )
	util.AddNetworkString( "XGUI.LogLiveEntry" )

	hook.Add( "ULXLogEntry", "XGUI_CaptureLiveLogs", function( timeStr, text, category, logToMain )
		if not text or text == "" then return end
		local cat = classifyLogLine( text, category, logToMain )
		local entry = {
			time = timeStr or os.date( "%H:%M:%S" ),
			category = cat,
			text = text,
		}

		table.insert( ulx.liveLogBuffer, 1, entry )
		while #ulx.liveLogBuffer > MAX_LIVE_ENTRIES do
			table.remove( ulx.liveLogBuffer )
		end

		-- Stream live entry only to currently subscribed authorized admins
		local recipients = {}
		for ply, active in pairs( logs.subscribers ) do
			if active and IsValid( ply ) and ULib.ucl.query( ply, "xgui_viewlogs" ) then
				table.insert( recipients, ply )
			else
				logs.subscribers[ply] = nil
			end
		end

		if #recipients > 0 then
			net.Start( "XGUI.LogLiveEntry" )
				net.WriteString( entry.time )
				net.WriteString( entry.category )
				net.WriteString( entry.text:sub( 1, 512 ) )
			net.Send( recipients )
		end
	end )

	hook.Add( "PlayerDisconnected", "XGUI_ClearLogSubscriber", function( ply )
		logs.subscribers[ply] = nil
		logs.lastRequest[ply] = nil
	end )

	net.Receive( "XGUI.LogsSubscribe", function( len, ply )
		if not IsValid( ply ) then return end
		local sub = net.ReadBool()
		if sub and ULib.ucl.query( ply, "xgui_viewlogs" ) then
			logs.subscribers[ply] = true
		else
			logs.subscribers[ply] = nil
		end
	end )

	net.Receive( "XGUI.RequestLogs", function( len, ply )
		if not IsValid( ply ) then return end
		if not ULib.ucl.query( ply, "xgui_viewlogs" ) then return end

		local now = CurTime()
		if logs.lastRequest[ply] and ( now - logs.lastRequest[ply] ) < 0.15 then return end
		logs.lastRequest[ply] = now

		local source = net.ReadString()
		local category = net.ReadString()
		local filter = string.lower( string.Trim( net.ReadString() or "" ) )
		local page = math.max( 1, net.ReadUInt( 16 ) )

		local files = listLogFiles()
		local entries, errMsg
		if source == "" or source == "live" then
			source = "live"
			entries = ulx.liveLogBuffer
		else
			entries, errMsg = parseArchiveFile( source )
			if not entries then
				entries = {}
			end
		end

		local filtered = {}
		for _, entry in ipairs( entries ) do
			local catOk = ( category == "" or category == "all" or entry.category == category )
			if catOk then
				if filter == "" or string.find( string.lower( entry.text ), filter, 1, true ) or string.find( string.lower( entry.time ), filter, 1, true ) then
					table.insert( filtered, entry )
				end
			end
		end

		local totalCount = #filtered
		local totalPages = math.max( 1, math.ceil( totalCount / PAGE_SIZE ) )
		page = math.Clamp( page, 1, totalPages )

		local startIdx = ( page - 1 ) * PAGE_SIZE + 1
		local endIdx = math.min( totalCount, startIdx + PAGE_SIZE - 1 )
		local pageEntries = {}
		for i = startIdx, endIdx do
			local e = filtered[i]
			table.insert( pageEntries, {
				t = e.time,
				c = e.category,
				m = e.text:sub( 1, 512 ),
			} )
		end

		local payload = util.Compress( util.TableToJSON( {
			source = source,
			files = files,
			total = totalCount,
			page = page,
			pages = totalPages,
			err = errMsg,
			entries = pageEntries,
		} ) or "{}" )

		net.Start( "XGUI.LogsResponse" )
			net.WriteUInt( #payload, 32 )
			net.WriteData( payload, #payload )
		net.Send( ply )
	end )
end

xgui.addSVModule( "logs", logs.init )
