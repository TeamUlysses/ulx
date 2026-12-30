--Logs module for ULX GUI -- Live Activity Feed & Historical Log Archive Browser
--Accessible to admins with "xgui_viewlogs" permission.

local logs = xlib.makepanel{ parent = xgui.null, transparent = true }
logs.xguiResponsive = true

local CATEGORY_META = {
	all         = { label = "All Categories" },
	admin       = { label = "Admin" },
	chat        = { label = "Chat" },
	connections = { label = "Connections" },
	deaths      = { label = "Deaths" },
	spawns      = { label = "Spawns" },
	other       = { label = "Other" },
}
local CATEGORY_ORDER = { "all", "admin", "chat", "connections", "deaths", "spawns", "other" }

local state = {
	source = "live",
	category = "all",
	filter = "",
	page = 1,
	pages = 1,
	total = 0,
	paused = false,
	subscribed = false,
	files = {},
	entries = {},
}

local function getCategoryColor( cat )
	local th = xgui.theme.get()
	if cat == "admin" then return th.accent end
	if cat == "deaths" then return th.danger end
	if cat == "connections" then return th.success end
	if cat == "other" then return th.warning end
	if cat == "spawns" then return th.textMuted end
	return th.text
end

local function extractSteamID( text )
	if not text then return nil end
	return text:match( "(STEAM_%d:%d:%d+)" )
end

local function setSubscribed( want )
	want = want and LocalPlayer():query( "xgui_viewlogs" ) or false
	if state.subscribed == want then return end
	state.subscribed = want
	net.Start( "XGUI.LogsSubscribe" )
		net.WriteBool( want )
	net.SendToServer()
end

function logs.requestData()
	if not IsValid( LocalPlayer() ) or not LocalPlayer():query( "xgui_viewlogs" ) then return end
	net.Start( "XGUI.RequestLogs" )
		net.WriteString( state.source or "live" )
		net.WriteString( state.category or "all" )
		net.WriteString( state.filter or "" )
		net.WriteUInt( math.max( 1, state.page or 1 ), 16 )
	net.SendToServer()
end

---------------------------------
-- Top Toolbar Card
---------------------------------
local toolbar = xlib.makepanel{ dock = TOP, h = 48, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 10, 9, 10, 9 }, card = true, parent = logs }

logs.btnRefresh = xlib.makebutton{ dock = RIGHT, w = 74, dockmargin = { 6, 0, 0, 0 }, font = "XGUI_SmallBold", label = "Refresh", parent = toolbar }
logs.btnRefresh.DoClick = function()
	logs.requestData()
end

logs.btnPause = xlib.makebutton{ dock = RIGHT, w = 78, dockmargin = { 6, 0, 0, 0 }, variant = "primary", font = "XGUI_SmallBold", label = "Live: On", tooltip = "Pause or resume live incoming log updates", parent = toolbar }
logs.btnPause.DoClick = function( self )
	state.paused = not state.paused
	self:SetText( state.paused and "Paused" or "Live: On" )
	self.variant = state.paused and nil or "primary"
	logs.updateFooterStatus()
	if not state.paused and state.source == "live" then
		state.page = 1
		logs.requestData()
	end
end

logs.catBox = xlib.makecombobox{ dock = RIGHT, w = 128, dockmargin = { 6, 0, 0, 0 }, text = "All Categories", parent = toolbar }
for _, cid in ipairs( CATEGORY_ORDER ) do
	logs.catBox:AddChoice( CATEGORY_META[cid].label, cid )
end
logs.catBox.OnSelect = function( self, idx, val, data )
	state.category = data or "all"
	state.page = 1
	logs.requestData()
end

logs.sourceBox = xlib.makecombobox{ dock = LEFT, w = 148, dockmargin = { 0, 0, 6, 0 }, text = "Live Session", parent = toolbar }
logs.sourceBox:AddChoice( "Live Session", "live" )
logs.sourceBox.OnSelect = function( self, idx, val, data )
	state.source = data or "live"
	state.page = 1
	logs.btnPause:SetVisible( state.source == "live" )
	logs.updateFooterStatus()
	logs.requestData()
end

logs.searchbox = xlib.makesearchbox{
	dock = FILL,
	placeholder = "Search logs by player, SteamID, command (Ctrl+F, Enter)...",
	parent = toolbar,
	onEnter = function( val )
		state.filter = string.Trim( val or "" )
		state.page = 1
		logs.requestData()
	end,
	onSearch = function( val )
		if val == "" and state.filter ~= "" then
			state.filter = ""
			state.page = 1
			logs.requestData()
		end
	end,
}
logs.xguiSearchBox = logs.searchbox
logs.searchbox.TextEntry.OnLoseFocus = function( pnl )
	local txt = string.Trim( pnl:GetValue() or "" )
	if txt ~= state.filter then
		state.filter = txt
		state.page = 1
		logs.requestData()
	end
	hook.Call( "OnTextEntryLoseFocus", nil, pnl )
end

toolbar.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local compact = w < 660
	logs.sourceBox:SetWide( compact and 112 or 148 )
	logs.catBox:SetWide( compact and 98 or 128 )
	logs.btnPause:SetWide( compact and 64 or 78 )
	logs.btnRefresh:SetWide( compact and 58 or 74 )
end

---------------------------------
-- Bottom Footer / Pagination Bar
---------------------------------
local footer = xlib.makepanel{ dock = BOTTOM, h = 42, dockmargin = { 0, 10, 0, 0 }, dockpadding = { 10, 7, 10, 7 }, card = true, parent = logs }

logs.statusLabel = xlib.makelabel{ dock = LEFT, dockmargin = { 0, 0, 10, 0 }, label = "Live Session", font = "XGUI_SmallBold", accent = true, parent = footer }

logs.btnCopyPage = xlib.makebutton{ dock = LEFT, w = 96, font = "XGUI_Small", label = "Copy Visible", tooltip = "Copy all visible log lines on this page to clipboard", parent = footer }
logs.btnCopyPage.DoClick = function( self )
	if #state.entries == 0 then return end
	local out = {}
	for _, e in ipairs( state.entries ) do
		table.insert( out, string.format( "[%s] [%s] %s", e.t or "--:--:--", string.upper( e.c or "other" ), e.m or "" ) )
	end
	SetClipboardText( table.concat( out, "\n" ) )
	self:SetText( "Copied!" )
	timer.Simple( 1.2, function()
		if IsValid( self ) then self:SetText( "Copy Visible" ) end
	end )
end

logs.btnNext = xlib.makebutton{ dock = RIGHT, w = 28, icon = "icon16/arrow_right.png", centericon = true, disabled = true, parent = footer }
logs.btnNext.DoClick = function()
	if state.page < state.pages then
		state.page = state.page + 1
		logs.requestData()
	end
end

logs.pageLabel = xlib.makelabel{ dock = RIGHT, dockmargin = { 8, 0, 8, 0 }, label = "Page 1 / 1", font = "XGUI_SmallBold", muted = true, parent = footer }

logs.btnPrev = xlib.makebutton{ dock = RIGHT, w = 28, icon = "icon16/arrow_left.png", centericon = true, disabled = true, parent = footer }
logs.btnPrev.DoClick = function()
	if state.page > 1 then
		state.page = state.page - 1
		logs.requestData()
	end
end

logs.countLabel = xlib.makelabel{ dock = RIGHT, dockmargin = { 0, 0, 12, 0 }, label = "0 entries", font = "XGUI_Small", muted = true, parent = footer }

function logs.updateFooterStatus()
	if state.source == "live" then
		logs.statusLabel:SetText( state.paused and "Live (Paused)" or "Live Stream" )
	else
		logs.statusLabel:SetText( "Archive: " .. state.source )
	end
	logs.statusLabel:SizeToContents()

	logs.countLabel:SetText( tostring( state.total ) .. " entries" )
	logs.countLabel:SizeToContents()

	logs.pageLabel:SetText( "Page " .. tostring( state.page ) .. " / " .. tostring( state.pages ) )
	logs.pageLabel:SizeToContents()

	logs.btnPrev:SetDisabled( state.page <= 1 )
	logs.btnNext:SetDisabled( state.page >= state.pages )
end

---------------------------------
-- Entry Details Popup
---------------------------------
function logs.showEntryDetails( entry )
	if not entry then return end
	local sid = extractSteamID( entry.m )
	local frame = xlib.makeframe{ label = "Log Entry Details", w = 480, h = 236, skin = xgui.settings.skin }

	local metaLine = string.format( "Time: %s    |    Category: %s", entry.t or "--:--:--", ( CATEGORY_META[entry.c] and CATEGORY_META[entry.c].label ) or tostring( entry.c ) )
	xlib.makelabel{ x = 14, y = 42, w = 452, label = metaLine, font = "XGUI_SmallBold", muted = true, parent = frame }

	local msgBox = xlib.maketextbox{ x = 14, y = 66, w = 452, h = 114, multiline = true, text = entry.m or "", font = "XGUI_Mono", parent = frame }
	msgBox:SetEditable( false )

	local btnY = 192
	local btnCopy = xlib.makebutton{ x = 14, y = btnY, w = 104, h = 28, variant = "primary", font = "XGUI_SmallBold", label = "Copy Line", parent = frame }
	btnCopy.DoClick = function( self )
		SetClipboardText( string.format( "[%s] %s", entry.t or "--:--:--", entry.m or "" ) )
		self:SetText( "Copied!" )
		timer.Simple( 1.2, function() if IsValid( self ) then self:SetText( "Copy Line" ) end end )
	end

	if sid then
		xlib.makebutton{ x = 124, y = btnY, w = 112, h = 28, font = "XGUI_Small", label = "Copy SteamID", parent = frame }.DoClick = function()
			SetClipboardText( sid )
		end

		if LocalPlayer():query( "ulx banid" ) then
			xlib.makebutton{ x = 242, y = btnY, w = 116, h = 28, variant = "danger", font = "XGUI_SmallBold", label = "Ban SteamID...", parent = frame }.DoClick = function()
				frame:Remove()
				xgui.ShowBanWindow( nil, sid, false, false )
			end
		end
	end

	xlib.makebutton{ x = 382, y = btnY, w = 84, h = 28, label = "Close", parent = frame }.DoClick = function()
		frame:Remove()
	end
end

---------------------------------
-- Main Log Table Card
---------------------------------
local tableCard = xlib.makepanel{ dock = FILL, dockpadding = { 6, 6, 6, 6 }, card = true, parent = logs }
logs.list = xlib.makelistview{ dock = FILL, multiselect = false, rowheight = 24, headerheight = 26, parent = tableCard }
logs.list:AddColumn( "Time" ):SetFixedWidth( 74 )
logs.list:AddColumn( "Category" ):SetFixedWidth( 96 )
logs.list:AddColumn( "Message" )

-- Disable default client-side sorting (server already orders newest-first across pages)
for _, col in ipairs( logs.list.Columns ) do
	col.DoClick = function() end
end

local function styleLogRow( line, cat )
	if not IsValid( line ) then return end
	if IsValid( line.Columns[1] ) then
		line.Columns[1]:SetFont( "XGUI_Mono" )
	end
	if IsValid( line.Columns[2] ) then
		line.Columns[2]:SetFont( "XGUI_SmallBold" )
		line.Columns[2]._xguiCustomColor = true
		line.Columns[2]:SetTextColor( getCategoryColor( cat ) )
	end
end

local function addLogLine( entry, atTop )
	local catName = ( CATEGORY_META[entry.c] and CATEGORY_META[entry.c].label ) or tostring( entry.c or "Other" )
	local line = logs.list:AddLine( entry.t or "--:--:--", catName, entry.m or "" )
	line._logEntry = entry
	styleLogRow( line, entry.c )

	if atTop and #logs.list.Lines > 1 then
		-- Move newly appended line to top of table
		local last = table.remove( logs.list.Lines )
		table.insert( logs.list.Lines, 1, last )
		for idx, l in ipairs( logs.list.Lines ) do
			l:SetID( idx )
			l:SetAltLine( idx % 2 == 0 )
		end
		logs.list:SetDirty( true )
		logs.list:InvalidateLayout()
	end
	return line
end

logs.list.DoDoubleClick = function( self, LineID, line )
	if IsValid( line ) and line._logEntry then
		logs.showEntryDetails( line._logEntry )
	end
end

logs.list.OnRowRightClick = function( self, LineID, line )
	if not IsValid( line ) or not line._logEntry then return end
	local entry = line._logEntry
	local sid = extractSteamID( entry.m )

	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	menu:AddOption( "View Full Entry...", function()
		logs.showEntryDetails( entry )
	end ):SetIcon( "icon16/magnifier.png" )
	menu:AddOption( "Copy Log Line", function()
		SetClipboardText( string.format( "[%s] %s", entry.t or "--:--:--", entry.m or "" ) )
	end ):SetIcon( "icon16/page_copy.png" )

	if sid then
		menu:AddSpacer()
		menu:AddOption( "Filter Logs by " .. sid, function()
			state.filter = sid
			state.page = 1
			logs.searchbox:SetValue( sid )
			logs.requestData()
		end ):SetIcon( "icon16/zoom.png" )

		if LocalPlayer():query( "ulx banid" ) then
			menu:AddOption( "Ban " .. sid .. "...", function()
				xgui.ShowBanWindow( nil, sid, false, false )
			end ):SetIcon( "icon16/exclamation.png" )
		end

		if xgui.addPlayerContextMenu then
			menu:AddSpacer()
			xgui.addPlayerContextMenu( menu, nil, sid )
		end
	end
	menu:Open()
end

---------------------------------
-- Network Receivers
---------------------------------
net.Receive( "XGUI.LogsResponse", function()
	local byteLen = net.ReadUInt( 32 )
	local compressed = net.ReadData( byteLen )
	local jsonStr = util.Decompress( compressed )
	if not jsonStr then return end

	local data = util.JSONToTable( jsonStr )
	if type( data ) ~= "table" then return end

	state.source = data.source or "live"
	state.total = tonumber( data.total ) or 0
	state.page = tonumber( data.page ) or 1
	state.pages = tonumber( data.pages ) or 1
	state.files = data.files or {}
	state.entries = data.entries or {}

	-- Update source dropdown with available archive files
	logs.sourceBox:Clear()
	logs.sourceBox:AddChoice( "Live Session", "live" )
	for _, fname in ipairs( state.files ) do
		logs.sourceBox:AddChoice( fname, fname )
	end
	logs.sourceBox:SetText( state.source == "live" and "Live Session" or state.source )

	logs.list:Clear()
	for _, entry in ipairs( state.entries ) do
		addLogLine( entry, false )
	end

	logs.updateFooterStatus()
end )

net.Receive( "XGUI.LogLiveEntry", function()
	local tStr = net.ReadString()
	local cat = net.ReadString()
	local msg = net.ReadString()

	if state.source ~= "live" or state.paused or state.page ~= 1 then return end
	if state.category ~= "all" and state.category ~= cat then return end
	if state.filter ~= "" then
		local fl = string.lower( state.filter )
		if not string.find( string.lower( msg ), fl, 1, true ) and not string.find( string.lower( tStr ), fl, 1, true ) then
			return
		end
	end

	local entry = { t = tStr, c = cat, m = msg }
	table.insert( state.entries, 1, entry )
	state.total = state.total + 1
	addLogLine( entry, true )

	while #logs.list.Lines > 100 do
		logs.list:RemoveLine( #logs.list.Lines )
		table.remove( state.entries )
	end
	logs.updateFooterStatus()
end )

---------------------------------
-- Visibility & Lifecycle Hooks
---------------------------------
local wasVisible = false
local oldSetVisible = logs.SetVisible
function logs:SetVisible( vis )
	oldSetVisible( self, vis )
	vis = tobool( vis )
	if vis == wasVisible then return end
	wasVisible = vis
	if vis and IsValid( xgui.anchor ) and xgui.anchor:IsVisible() then
		setSubscribed( true )
		logs.requestData()
	elseif not vis then
		setSubscribed( false )
	end
end

xgui.hookEvent( "onOpen", nil, function()
	if IsValid( logs ) and logs:IsVisible() then
		setSubscribed( true )
		logs.requestData()
	end
end, "logsOnOpen" )

xgui.hookEvent( "onClose", nil, function()
	setSubscribed( false )
end, "logsOnClose" )

hook.Add( "XGUIThemeChanged", "xgui_LogsThemeRefresh", function()
	if not IsValid( logs.list ) then return end
	for _, line in ipairs( logs.list.Lines ) do
		if IsValid( line ) and line._logEntry then
			styleLogRow( line, line._logEntry.c )
		end
	end
end )

xgui.addModule( "Logs", logs, "icon16/page_white_text.png", "xgui_viewlogs", "View live server activity and historical ULX log files" )
