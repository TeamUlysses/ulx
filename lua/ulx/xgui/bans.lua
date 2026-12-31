--Bans module for ULX GUI -- Modern Responsive Layout
--Manages banned users and shows ban details

xgui.prepareDataType( "bans" )
xgui.prepareDataType( "recentdisconnects" )
xgui.prepareDataType( "activemutes" )
xgui.prepareDataType( "activegags" )
local recentReceivedAt = 0
xgui.hookEvent( "recentdisconnects", "process", function()
	recentReceivedAt = os.time()
end, "bansRecentDisconnectTimestamp" )

local xbans = xlib.makepanel{ parent = xgui.null, transparent = true }
xbans.xguiResponsive = true

---------------------------------
-- Top Segmented View Bar (Bans | Active Mutes | Active Gags)
---------------------------------
local segBar = xlib.makepanel{ dock = TOP, h = 38, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 6, 5, 6, 5 }, card = true, parent = xbans }

local btnTabBans = xlib.makebutton{ dock = LEFT, w = 110, dockmargin = { 0, 0, 6, 0 }, variant = "primary", font = "XGUI_SmallBold", icon = "icon16/exclamation.png", label = "Bans", parent = segBar }
local btnTabMutes = xlib.makebutton{ dock = LEFT, w = 136, dockmargin = { 0, 0, 6, 0 }, variant = "ghost", font = "XGUI_SmallBold", icon = "icon16/comments_delete.png", label = "Active Mutes (0)", parent = segBar }
local btnTabGags = xlib.makebutton{ dock = LEFT, w = 130, dockmargin = { 0, 0, 6, 0 }, variant = "ghost", font = "XGUI_SmallBold", icon = "icon16/sound_mute.png", label = "Active Gags (0)", parent = segBar }

local viewContainer = xlib.makepanel{ dock = FILL, transparent = true, parent = xbans }
local bansView = xlib.makepanel{ dock = FILL, transparent = true, parent = viewContainer }
local mutesView = xlib.makepanel{ dock = FILL, transparent = true, visible = false, parent = viewContainer }
local gagsView = xlib.makepanel{ dock = FILL, transparent = true, visible = false, parent = viewContainer }

local activeSubView = "bans"
local mutesSearchBox, gagsSearchBox

local function switchSubView( which )
	activeSubView = which
	bansView:SetVisible( which == "bans" )
	mutesView:SetVisible( which == "mutes" )
	gagsView:SetVisible( which == "gags" )

	btnTabBans.variant = ( which == "bans" ) and "primary" or "ghost"
	btnTabMutes.variant = ( which == "mutes" ) and "primary" or "ghost"
	btnTabGags.variant = ( which == "gags" ) and "primary" or "ghost"

	if which == "mutes" and IsValid( mutesSearchBox ) then
		xbans.xguiSearchBox = mutesSearchBox
	elseif which == "gags" and IsValid( gagsSearchBox ) then
		xbans.xguiSearchBox = gagsSearchBox
	else
		xbans.xguiSearchBox = xbans.searchbox
	end
end

btnTabBans.DoClick = function() switchSubView( "bans" ) end
btnTabMutes.DoClick = function() switchSubView( "mutes" ) end
btnTabGags.DoClick = function() switchSubView( "gags" ) end

local searchFilter = ""
local sortMode = 0
local sortAsc = false
local hidePerma = 0
local hideIncomplete = 0
local numPages = 1
local pageNumber = 1

---------------------------------
-- Top Toolbar Card (Bans View)
---------------------------------
local toolbar = xlib.makepanel{ dock = TOP, h = 48, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 10, 9, 10, 9 }, card = true, parent = bansView }

local function banUserList( doFreeze )
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	for _, v in ipairs( player.GetAll() ) do
		menu:AddOption( v:Nick(), function()
			if not v:IsValid() then return end
			xgui.ShowBanWindow( v, v:SteamID(), doFreeze )
		end )
	end
	if not doFreeze and LocalPlayer():query( "ulx banid" ) then
		menu:AddSpacer()
		local recent = xgui.data.recentdisconnects or {}
		if #recent > 0 then
			local sub, subOpt = menu:AddSubMenu( "Recently Disconnected (" .. #recent .. ")" )
			subOpt:SetIcon( "icon16/door_out.png" )
			local elapsedSinceSync = recentReceivedAt > 0 and math.max( 0, os.time() - recentReceivedAt ) or 0
			for _, entry in ipairs( recent ) do
				local totalAge = ( tonumber( entry.age ) or 0 ) + elapsedSinceSync
				local label = ( entry.name or entry.steamid ) .. "  (" .. xgui.ConvertTime( totalAge ) .. " ago)"
				sub:AddOption( label, function()
					xgui.ShowBanWindow( nil, entry.steamid, false, false, nil, entry.name )
				end ):SetTooltip( entry.steamid )
			end
		end
		menu:AddOption( "Ban by STEAMID...", function() xgui.ShowBanWindow() end ):SetIcon( "icon16/key.png" )
	end
	menu:Open()
end

xbans.btnFreezeBan = xlib.makebutton{ dock = RIGHT, w = 100, dockmargin = { 6, 0, 0, 0 }, label = "Freeze Ban...", parent = toolbar }
xbans.btnFreezeBan.DoClick = function() banUserList( true ) end

xbans.btnBan = xlib.makebutton{ dock = RIGHT, w = 78, dockmargin = { 6, 0, 0, 0 }, variant = "danger", font = "XGUI_BodyBold", label = "Ban...", parent = toolbar }
xbans.btnBan.DoClick = function()
	banUserList( false )
end

-- Compact toolbar controls on smaller displays so search remains usable
toolbar.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local compact = w < 660
	if IsValid( xbans.btnFreezeBan ) then xbans.btnFreezeBan:SetWide( compact and 78 or 100 ) end
	if IsValid( xbans.btnBan ) then xbans.btnBan:SetWide( compact and 56 or 78 ) end
	if IsValid( xbans.btnIncomplete ) then xbans.btnIncomplete:SetWide( compact and 92 or 118 ) end
	if IsValid( xbans.btnPerma ) then xbans.btnPerma:SetWide( compact and 92 or 114 ) end
	if IsValid( xbans.sortbox ) then xbans.sortbox:SetWide( compact and 112 or 148 ) end
end

xbans.btnIncomplete = xlib.makebutton{
	dock = RIGHT,
	w = 118,
	dockmargin = { 6, 0, 0, 0 },
	label = "Incomplete: Show",
	font = "XGUI_Small",
	tooltip = "Filters bans that are loaded by ULib, but do not have any metadata associated with them.",
	parent = toolbar
}
xbans.btnIncomplete.DoClick = function( self )
	hideIncomplete = ( hideIncomplete + 1 ) % 3
	if hideIncomplete == 1 then
		self:SetText( "Incomplete: Hide" )
	elseif hideIncomplete == 2 then
		self:SetText( "Incomplete: Only" )
	else
		self:SetText( "Incomplete: Show" )
	end
	xbans.setPage( 1 )
	xbans.retrieveBans()
end

xbans.btnPerma = xlib.makebutton{ dock = RIGHT, w = 114, dockmargin = { 6, 0, 0, 0 }, label = "Permabans: Show", font = "XGUI_Small", parent = toolbar }
xbans.btnPerma.DoClick = function( self )
	hidePerma = ( hidePerma + 1 ) % 3
	if hidePerma == 1 then
		self:SetText( "Permabans: Hide" )
	elseif hidePerma == 2 then
		self:SetText( "Permabans: Only" )
	else
		self:SetText( "Permabans: Show" )
	end
	xbans.setPage( 1 )
	xbans.retrieveBans()
end

xbans.sortbox = xlib.makecombobox{
	dock = RIGHT,
	w = 148,
	dockmargin = { 6, 0, 0, 0 },
	text = "Sort: Date (Desc.)",
	choices = { "Date", "Name", "Steam ID", "Admin", "Reason", "Unban Date", "Ban Length" },
	parent = toolbar
}
function xbans.sortbox:OnSelect( i, v )
	if i - 1 == sortMode then
		sortAsc = not sortAsc
	else
		sortMode = i - 1
		sortAsc = false
	end
	self:SetValue( "Sort: " .. v .. ( sortAsc and " (Asc.)" or " (Desc.)" ) )
	xbans.setPage( 1 )
	xbans.retrieveBans()
end

xbans.searchbox = xlib.makesearchbox{
	dock = FILL,
	placeholder = "Search bans (Ctrl+F, Enter to apply)...",
	parent = toolbar,
	onEnter = function( val )
		searchFilter = val or ""
		xbans.setPage( 1 )
		xbans.retrieveBans()
	end,
	onSearch = function( val )
		if val == "" and searchFilter ~= "" then
			searchFilter = ""
			xbans.setPage( 1 )
			xbans.retrieveBans()
		end
	end
}
xbans.xguiSearchBox = xbans.searchbox
xbans.searchbox.TextEntry.OnLoseFocus = function( pnl )
	local txt = pnl:GetValue() or ""
	if txt ~= searchFilter then
		searchFilter = txt
		xbans.setPage( 1 )
		xbans.retrieveBans()
	end
	hook.Call( "OnTextEntryLoseFocus", nil, pnl )
end

---------------------------------
-- Bottom Pagination Bar
---------------------------------
local footer = xlib.makepanel{ dock = BOTTOM, h = 42, dockmargin = { 0, 10, 0, 0 }, dockpadding = { 10, 7, 10, 7 }, card = true, parent = bansView }

xbans.infoLabel = xlib.makelabel{ dock = LEFT, label = "Double-click or right-click a ban for details & actions", font = "XGUI_Small", muted = true, parent = footer }

xbans.pgright = xlib.makebutton{ dock = RIGHT, w = 28, icon = "icon16/arrow_right.png", centericon = true, disabled = true, parent = footer }
xbans.pgright.DoClick = function()
	xbans.setPage( pageNumber + 1 )
	xbans.retrieveBans()
end

xbans.pageSelector = xlib.makecombobox{ dock = RIGHT, w = 64, dockmargin = { 4, 0, 4, 0 }, text = "1", enableinput = true, parent = footer }
function xbans.pageSelector:OnSelect( index )
	xbans.setPage( index )
	xbans.retrieveBans()
end
function xbans.pageSelector.TextEntry:OnEnter()
	local pg = math.Clamp( tonumber( self:GetValue() ) or 1, 1, numPages )
	xbans.setPage( pg )
	xbans.retrieveBans()
end

xbans.pgleft = xlib.makebutton{ dock = RIGHT, w = 28, icon = "icon16/arrow_left.png", centericon = true, disabled = true, parent = footer }
xbans.pgleft.DoClick = function()
	xbans.setPage( pageNumber - 1 )
	xbans.retrieveBans()
end

xbans.resultCount = xlib.makelabel{ dock = RIGHT, dockmargin = { 0, 0, 12, 0 }, label = "0 results", font = "XGUI_SmallBold", muted = true, parent = footer }
function xbans.setResultCount( count )
	xbans.resultCount:SetText( tostring( count ) .. " results" )
	xbans.resultCount:SizeToContents()
	if IsValid( btnTabBans ) then
		local totalBans = ( xgui.data.bans and xgui.data.bans.count ) or count or 0
		btnTabBans:SetText( "Bans (" .. tostring( totalBans ) .. ")" )
	end
end

---------------------------------
-- Main Ban List Table
---------------------------------
local tableCard = xlib.makepanel{ dock = FILL, dockpadding = { 6, 6, 6, 6 }, card = true, parent = bansView }
xbans.banlist = xlib.makelistview{ dock = FILL, multiselect = false, rowheight = 26, headerheight = 28, parent = tableCard }
xbans.banlist:AddColumn( "Name / SteamID" )
xbans.banlist:AddColumn( "Banned By" )
xbans.banlist:AddColumn( "Unban Date" )
xbans.banlist:AddColumn( "Reason" )

xbans.banlist.DoDoubleClick = function( self, LineID, line )
	xbans.ShowBanDetailsWindow( xgui.data.bans.cache[LineID] )
end
xbans.banlist.OnRowRightClick = function( self, LineID, line )
	local bandata = xgui.data.bans.cache[LineID]
	local sid = line:GetValue( 5 )
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	menu:AddOption( "Details...", function()
		if not line:IsValid() then return end
		xbans.ShowBanDetailsWindow( bandata )
	end ):SetIcon( "icon16/information.png" )
	menu:AddOption( "Edit Ban...", function()
		if not line:IsValid() then return end
		xgui.ShowBanWindow( nil, sid, nil, true, bandata )
	end ):SetIcon( "icon16/pencil.png" )
	menu:AddOption( "Remove", function()
		if not line:IsValid() then return end
		xbans.RemoveBan( sid, bandata )
	end ):SetIcon( "icon16/delete.png" )
	if xgui.addPlayerContextMenu then
		menu:AddSpacer()
		xgui.addPlayerContextMenu( menu, bandata and bandata.name or line:GetColumnText( 1 ), sid )
	end
	menu:Open()
end
xbans.banlist.SortByColumn = function( self, ColumnID, Desc )
	local index = ColumnID == 1 and 2 or
		ColumnID == 2 and 4 or
		ColumnID == 3 and 6 or
		ColumnID == 4 and 5 or
		1
	xbans.sortbox:ChooseOptionID( index )
end

xbans.setPage = function( newPage )
	pageNumber = newPage
	xbans.pgleft:SetDisabled( pageNumber <= 1 )
	xbans.pgright:SetDisabled( pageNumber >= numPages )
	xbans.pageSelector.TextEntry:SetText( pageNumber )
end

function xbans.RemoveBan( ID, bandata )
	local tempstr = "<Unknown>"
	if bandata then tempstr = bandata.name or "<Unknown>" end
	xlib.confirm(
		"Are you sure you would like to unban " .. tempstr .. " (" .. ID .. ")?",
		"Confirm Unban",
		"Unban",
		function()
			RunConsoleCommand( "ulx", "unban", ID )
			xbans.RemoveBanDetailsWindow( ID )
		end,
		"Cancel",
		nil,
		{ danger = true }
	)
end

xbans.openWindows = {}
function xbans.RemoveBanDetailsWindow( ID )
	if xbans.openWindows[ID] then
		if IsValid( xbans.openWindows[ID] ) then xbans.openWindows[ID]:Remove() end
		xbans.openWindows[ID] = nil
	end
end

function xbans.ShowBanDetailsWindow( bandata )
	local wx, wy
	if not bandata then return end

	if xbans.openWindows[bandata.steamID] and IsValid( xbans.openWindows[bandata.steamID] ) then
		wx, wy = xbans.openWindows[bandata.steamID]:GetPos()
		xbans.openWindows[bandata.steamID]:Remove()
	end

	local panel = xlib.makeframe{ label = "Ban Details", x = wx, y = wy, w = 360, h = 356, skin = xgui.settings.skin }
	xbans.openWindows[bandata.steamID] = panel

	local function addRow( y, key, val, tip )
		xlib.makelabel{ x = 14, y = y, w = 96, label = key, font = "XGUI_SmallBold", muted = true, parent = panel }
		return xlib.makelabel{ x = 114, y = y, w = 232, label = val or "", font = "XGUI_Body", tooltip = tip, parent = panel }
	end

	addRow( 44, "Name:", bandata.name or "<Unknown>", bandata.name )
	addRow( 68, "SteamID:", bandata.steamID )
	addRow( 92, "Ban Date:", bandata.time and os.date( "%b %d, %Y - %I:%M:%S %p", tonumber( bandata.time ) ) or "<No metadata>" )
	addRow( 116, "Unban Date:", tonumber( bandata.unban ) == 0 and "Never" or os.date( "%b %d, %Y - %I:%M:%S %p", math.min( tonumber( bandata.unban ), 4294967295 ) ) )
	addRow( 140, "Ban Length:", tonumber( bandata.unban ) == 0 and "Permanent" or xgui.ConvertTime( tonumber( bandata.unban ) - bandata.time ) )
	local timeleft = addRow( 164, "Time Left:", tonumber( bandata.unban ) == 0 and "N/A" or xgui.ConvertTime( tonumber( bandata.unban ) - os.time() ) )
	addRow( 188, "Banned By:", bandata.admin and string.gsub( bandata.admin, "%(STEAM_%w:%w:%w*%)", "" ) or "<Unknown>" )
	if bandata.admin then
		local adminSid = string.match( bandata.admin, "%(STEAM_%w:%w:%w*%)" )
		if adminSid then xlib.makelabel{ x = 114, y = 205, label = adminSid, font = "XGUI_Small", muted = true, parent = panel } end
	end
	addRow( 226, "Reason:", bandata.reason, bandata.reason ~= "" and bandata.reason or nil )
	addRow( 250, "Last Updated:", ( bandata.modified_time == nil ) and "Never" or os.date( "%b %d, %Y - %I:%M:%S %p", tonumber( bandata.modified_time ) ) )
	addRow( 274, "Updated By:", bandata.modified_admin and string.gsub( bandata.modified_admin, "%(STEAM_%w:%w:%w*%)", "" ) or "N/A" )
	if bandata.modified_admin then
		local modSid = string.match( bandata.modified_admin, "%(STEAM_%w:%w:%w*%)" )
		if modSid then xlib.makelabel{ x = 114, y = 291, label = modSid, font = "XGUI_Small", muted = true, parent = panel } end
	end

	panel.data = bandata
	xlib.makebutton{ x = 14, y = 316, w = 104, h = 28, variant = "primary", label = "Edit Ban...", parent = panel }.DoClick = function()
		xgui.ShowBanWindow( nil, panel.data.steamID, nil, true, panel.data )
	end
	xlib.makebutton{ x = 128, y = 316, w = 104, h = 28, variant = "danger", label = "Unban", parent = panel }.DoClick = function()
		xbans.RemoveBan( panel.data.steamID, panel.data )
	end
	xlib.makebutton{ x = 242, y = 316, w = 104, h = 28, label = "Close", parent = panel }.DoClick = function()
		xbans.RemoveBanDetailsWindow( panel.data.steamID )
	end

	panel.btnClose.DoClick = function()
		xbans.RemoveBanDetailsWindow( panel.data.steamID )
	end

	if timeleft:GetValue() ~= "N/A" then
		function panel.OnTimer()
			if IsValid( panel ) and panel:IsVisible() then
				local bantime = tonumber( panel.data.unban ) - os.time()
				if bantime <= 0 then
					xbans.RemoveBanDetailsWindow( panel.data.steamID )
					return
				else
					timeleft:SetText( xgui.ConvertTime( bantime ) )
				end
				timeleft:SizeToContents()
				timer.Simple( 1, panel.OnTimer )
			end
		end
		panel.OnTimer()
	end
end

function xgui.ShowBanWindow( ply, ID, doFreeze, isUpdate, bandata, presetName )
	if not LocalPlayer():query( "ulx ban" ) and not LocalPlayer():query( "ulx banid" ) then return end

	local xgui_banwindow = xlib.makeframe{ label = ( isUpdate and "Edit Ban" or "Ban Player" ), w = 360, h = 242, skin = xgui.settings.skin }
	xlib.makelabel{ x = 16, y = 44, label = "Name:", font = "XGUI_SmallBold", muted = true, parent = xgui_banwindow }
	xlib.makelabel{ x = 16, y = 76, label = "SteamID:", font = "XGUI_SmallBold", muted = true, parent = xgui_banwindow }
	xlib.makelabel{ x = 16, y = 108, label = "Reason:", font = "XGUI_SmallBold", muted = true, parent = xgui_banwindow }
	xlib.makelabel{ x = 16, y = 140, label = "Ban Length:", font = "XGUI_SmallBold", muted = true, parent = xgui_banwindow }

	local reason = xlib.makecombobox{ x = 100, y = 104, w = 244, h = 26, parent = xgui_banwindow, enableinput = true, selectall = true, choices = ULib.cmds.translatedCmds["ulx ban"].args[4].completes }
	local banpanel = ULib.cmds.NumArg.x_getcontrol( ULib.cmds.translatedCmds["ulx ban"].args[3], 2, xgui_banwindow )
	banpanel:SetVisible( false )
	banpanel.interval:SetParent( xgui_banwindow )
	banpanel.interval:SetPos( 100, 136 )
	banpanel.interval:SetSize( 244, 26 )
	banpanel.val:SetParent( xgui_banwindow )
	banpanel.val:SetPos( 100, 166 )
	banpanel.val:SetWidth( 244 )

	local name
	if not isUpdate then
		name = xlib.makecombobox{ x = 100, y = 40, w = 244, h = 26, parent = xgui_banwindow, enableinput = true, selectall = true }
		for _, v in pairs( player.GetAll() ) do
			name:AddChoice( v:Nick(), v:SteamID() )
		end
		name.OnSelect = function( self, index, value, data )
			self.steamIDbox:SetText( data )
		end
	else
		name = xlib.maketextbox{ x = 100, y = 40, w = 244, h = 26, parent = xgui_banwindow, selectall = true }
		if bandata then
			name:SetText( bandata.name or "" )
			reason:SetText( bandata.reason or "" )
			if tonumber( bandata.unban ) ~= 0 then
				local btime = ( tonumber( bandata.unban ) - tonumber( bandata.time ) )
				if btime % 31536000 == 0 then
					if #banpanel.interval.Choices >= 6 then banpanel.interval:ChooseOptionID( 6 ) else banpanel.interval:SetText( "Years" ) end
					btime = btime / 31536000
				elseif btime % 604800 == 0 then
					if #banpanel.interval.Choices >= 5 then banpanel.interval:ChooseOptionID( 5 ) else banpanel.interval:SetText( "Weeks" ) end
					btime = btime / 604800
				elseif btime % 86400 == 0 then
					if #banpanel.interval.Choices >= 4 then banpanel.interval:ChooseOptionID( 4 ) else banpanel.interval:SetText( "Days" ) end
					btime = btime / 86400
				elseif btime % 3600 == 0 then
					if #banpanel.interval.Choices >= 3 then banpanel.interval:ChooseOptionID( 3 ) else banpanel.interval:SetText( "Hours" ) end
					btime = btime / 3600
				else
					btime = btime / 60
					if #banpanel.interval.Choices >= 2 then banpanel.interval:ChooseOptionID( 2 ) else banpanel.interval:SetText( "Minutes" ) end
				end
				banpanel.val:SetValue( btime )
			end
		end
	end

	local steamID = xlib.maketextbox{ x = 100, y = 72, w = 244, h = 26, selectall = true, disabled = ( isUpdate or not LocalPlayer():query( "ulx banid" ) ), parent = xgui_banwindow }
	name.steamIDbox = steamID

	if doFreeze and ply then
		if LocalPlayer():query( "ulx freeze" ) then
			RunConsoleCommand( "ulx", "freeze", "$" .. ULib.getUniqueIDForPlayer( ply ) )
			steamID:SetDisabled( true )
			name:SetDisabled( true )
			xgui_banwindow:ShowCloseButton( false )
		else
			doFreeze = false
		end
	end

	xlib.makebutton{ x = 190, y = 200, w = 154, h = 28, label = "Cancel", parent = xgui_banwindow }.DoClick = function()
		if doFreeze and ply and ply:IsValid() then
			RunConsoleCommand( "ulx", "unfreeze", "$" .. ULib.getUniqueIDForPlayer( ply ) )
		end
		xgui_banwindow:Remove()
	end
	xlib.makebutton{ x = 16, y = 200, w = 158, h = 28, variant = isUpdate and "primary" or "danger", font = "XGUI_BodyBold", label = ( isUpdate and "Update Ban" or "Ban Player" ), parent = xgui_banwindow }.DoClick = function()
		if isUpdate then
			local function performUpdate( btime )
				RunConsoleCommand( "xgui", "updateBan", steamID:GetValue(), btime, reason:GetValue(), name:GetValue() )
				xgui_banwindow:Remove()
			end
			local btime = banpanel:GetMinutes()
			if btime ~= 0 and bandata and btime * 60 + bandata.time < os.time() then
				xlib.confirm(
					"WARNING! The new ban time you have specified will cause this ban to expire.\nThe minimum time required in order to change the ban length successfully is "
						.. xgui.ConvertTime( os.time() - bandata.time ) .. ".\nAre you sure you wish to continue?",
					"Ban Expiration Warning",
					"Expire Ban",
					function()
						performUpdate( btime )
						xbans.RemoveBanDetailsWindow( bandata.steamID )
					end,
					"Cancel",
					nil,
					{ danger = true }
				)
			else
				performUpdate( btime )
			end
			return
		end

		if ULib.isValidSteamID( steamID:GetValue() ) then
			local isOnline = false
			for _, v in ipairs( player.GetAll() ) do
				if v:SteamID() == steamID:GetValue() then
					isOnline = v
					break
				end
			end
			if not isOnline then
				if name:GetValue() == "" then
					RunConsoleCommand( "ulx", "banid", steamID:GetValue(), banpanel:GetValue(), reason:GetValue() )
				else
					RunConsoleCommand( "xgui", "updateBan", steamID:GetValue(), banpanel:GetMinutes(), reason:GetValue(), ( name:GetValue() ~= "" and name:GetValue() or nil ) )
				end
			else
				RunConsoleCommand( "ulx", "ban", "$" .. ULib.getUniqueIDForPlayer( isOnline ), banpanel:GetValue(), reason:GetValue() )
			end
			xgui_banwindow:Remove()
		else
			local targetPly, message = ULib.getUser( name:GetValue() )
			if targetPly then
				RunConsoleCommand( "ulx", "ban", "$" .. ULib.getUniqueIDForPlayer( targetPly ), banpanel:GetValue(), reason:GetValue() )
				xgui_banwindow:Remove()
				return
			end
			xlib.notice( message, "Ban Notice" )
		end
	end

	if ply then
		name:SetText( ply:Nick() )
	elseif presetName and presetName ~= "" then
		name:SetText( presetName )
	end
	if ID then steamID:SetText( ID ) else steamID:SetText( "STEAM_0:" ) end
end

function xgui.ConvertTime( seconds )
	local years = math.floor( seconds / 31536000 )
	seconds = seconds - ( years * 31536000 )
	local weeks = math.floor( seconds / 604800 )
	seconds = seconds - ( weeks * 604800 )
	local days = math.floor( seconds / 86400 )
	seconds = seconds - ( days * 86400 )
	local hours = math.floor( seconds / 3600 )
	seconds = seconds - ( hours * 3600 )
	local minutes = math.floor( seconds / 60 )
	seconds = seconds - ( minutes * 60 )
	local curtime = ""
	if years ~= 0 then curtime = curtime .. years .. " year" .. ( ( years > 1 ) and "s, " or ", " ) end
	if weeks ~= 0 then curtime = curtime .. weeks .. " week" .. ( ( weeks > 1 ) and "s, " or ", " ) end
	if days ~= 0 then curtime = curtime .. days .. " day" .. ( ( days > 1 ) and "s, " or ", " ) end
	curtime = curtime .. ( ( hours < 10 ) and "0" or "" ) .. hours .. ":"
	curtime = curtime .. ( ( minutes < 10 ) and "0" or "" ) .. minutes .. ":"
	return curtime .. ( ( seconds < 10 and "0" or "" ) .. seconds )
end

---Update stuff
function xbans.bansRefreshed()
	xgui.data.bans.cache = {}
	if IsValid( xgui.anchor ) and xgui.anchor:IsVisible() then
		xbans.retrieveBans()
	end
end
xgui.hookEvent( "bans", "process", xbans.bansRefreshed, "bansRefresh" )

function xbans.banPageRecieved( data )
	xgui.data.bans.cache = data
	xbans.clearbans()
	xbans.populateBans()
end
xgui.hookEvent( "bans", "data", xbans.banPageRecieved, "bansGotPage" )

function xbans.checkCache()
	if xgui.data.bans.cache and xgui.data.bans.count ~= 0 and table.Count( xgui.data.bans.cache ) == 0 then
		xbans.retrieveBans()
	end
end
xgui.hookEvent( "onOpen", nil, xbans.checkCache, "bansCheckCache" )

function xbans.clearbans()
	xbans.banlist:Clear()
end

function xbans.retrieveBans()
	RunConsoleCommand( "xgui", "getbans",
		sortMode,
		searchFilter,
		hidePerma,
		hideIncomplete,
		pageNumber,
		sortAsc and 1 or 0 )
end

function xbans.populateBans()
	if xgui.data.bans.cache == nil then return end
	local cache = xgui.data.bans.cache
	local count = cache.count or xgui.data.bans.count or 0
	numPages = math.max( 1, math.ceil( count / 17 ) )

	xbans.setResultCount( count )
	xbans.pageSelector:SetDisabled( numPages == 1 )
	xbans.pageSelector:Clear()
	for i = 1, numPages do
		xbans.pageSelector:AddChoice( i )
	end
	xbans.setPage( math.Clamp( pageNumber, 1, numPages ) )

	cache.count = nil

	for _, baninfo in pairs( cache ) do
		xbans.banlist:AddLine(
			baninfo.name or baninfo.steamID,
			( baninfo.admin ) and string.gsub( baninfo.admin, "%(STEAM_%w:%w:%w*%)", "" ) or "",
			( ( tonumber( baninfo.unban ) ~= 0 ) and os.date( "%c", math.min( tonumber( baninfo.unban ), 4294967295 ) ) ) or "Never",
			baninfo.reason,
			baninfo.steamID,
			tonumber( baninfo.unban )
		)
	end
end
xbans.populateBans() --For autorefresh

local function findConnectedBySteamID( raw )
	raw = string.Trim( tostring( raw or "" ) )
	if raw == "" then return nil, false end

	local sid32 = nil
	local upper = raw:upper()
	if ULib.isValidSteamID( upper ) then
		sid32 = upper
	elseif raw:match( "^7656119%d%d%d%d%d%d%d%d%d%d$" ) and util.SteamIDFrom64 then
		local converted = util.SteamIDFrom64( raw )
		if converted and converted ~= "STEAM_0:0:0" then
			sid32 = converted:upper()
		end
	end

	if not sid32 then
		return nil, false
	end

	for _, p in ipairs( player.GetAll() ) do
		if IsValid( p ) and ( p:SteamID() == sid32 or p:SteamID64() == raw ) then
			return p, true
		end
	end
	return nil, true
end

function xbans.xban( ply, cmd, args, dofreeze )
	if args[1] and args[1] ~= "" then
		local target, wasSteamID = findConnectedBySteamID( args[1] )
		if wasSteamID then
			if target then
				xgui.ShowBanWindow( target, target:SteamID(), dofreeze )
			else
				xgui.ShowBanWindow()
			end
			return
		end

		target = ULib.getUser( args[1] )
		if target then
			xgui.ShowBanWindow( target, target:SteamID(), dofreeze )
		end
	else
		xgui.ShowBanWindow()
	end
end
ULib.cmds.addCommandClient( "xgui xban", xbans.xban )

function xbans.fban( ply, cmd, args )
	xbans.xban( ply, cmd, args, true )
end
ULib.cmds.addCommandClient( "xgui fban", xbans.fban )

---------------------------------
-- Active Mutes & Active Gags Sub-Views
---------------------------------
local function showQuickPunishWindow( mode, targetPly )
	local isMute = ( mode == "mute" )
	local cmdName = isMute and "ulx mute" or "ulx gag"
	local title = isMute and "Mute Player" or "Gag Player"
	local actionLbl = isMute and "Mute" or "Gag"

	local win = xlib.makeframe{ label = title, w = 350, h = 196, skin = xgui.settings.skin }
	xlib.makelabel{ x = 16, y = 46, label = "Player:", font = "XGUI_SmallBold", muted = true, parent = win }
	local plyBox = xlib.makecombobox{ x = 88, y = 42, w = 246, h = 26, parent = win }
	local chosenUid = nil
	for _, p in ipairs( player.GetAll() ) do
		local uid = "$" .. ULib.getUniqueIDForPlayer( p )
		plyBox:AddChoice( p:Nick() .. " (" .. p:GetUserGroup() .. ")", uid )
		if targetPly and p == targetPly then
			plyBox:SetText( p:Nick() .. " (" .. p:GetUserGroup() .. ")" )
			chosenUid = uid
		end
	end
	plyBox.OnSelect = function( self, idx, val, data )
		chosenUid = data
	end

	xlib.makelabel{ x = 16, y = 84, label = "Duration:", font = "XGUI_SmallBold", muted = true, parent = win }
	local cmdObj = ULib.cmds.translatedCmds[cmdName]
	local durCtrl
	if cmdObj and cmdObj.args[3] then
		durCtrl = ULib.cmds.NumArg.x_getcontrol( cmdObj.args[3], 2, win )
		durCtrl:SetVisible( false )
		durCtrl.interval:SetParent( win )
		durCtrl.interval:SetPos( 88, 80 )
		durCtrl.interval:SetSize( 246, 26 )
		durCtrl.val:SetParent( win )
		durCtrl.val:SetPos( 88, 110 )
		durCtrl.val:SetWidth( 246 )
	end

	xlib.makebutton{ x = 180, y = 154, w = 154, h = 28, label = "Cancel", parent = win }.DoClick = function()
		win:Remove()
	end
	xlib.makebutton{ x = 16, y = 154, w = 156, h = 28, variant = "primary", font = "XGUI_BodyBold", label = actionLbl, parent = win }.DoClick = function()
		if not chosenUid then
			xlib.notice( "Please select an online player first.", title )
			return
		end
		local durStr = durCtrl and durCtrl:GetValue() or "0"
		RunConsoleCommand( "ulx", isMute and "mute" or "gag", chosenUid, durStr )
		win:Remove()
	end
end

local function createPunishmentView( parentPanel, cfg )
	local view = { syncedAt = os.time(), filter = "" }

	local bar = xlib.makepanel{ dock = TOP, h = 48, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 10, 9, 10, 9 }, card = true, parent = parentPanel }

	local btnRefresh = xlib.makebutton{ dock = RIGHT, w = 78, dockmargin = { 6, 0, 0, 0 }, font = "XGUI_SmallBold", label = "Refresh", parent = bar }
	btnRefresh.DoClick = function()
		RunConsoleCommand( "xgui", "refreshdata", cfg.dataType )
	end

	local btnAdd = xlib.makebutton{ dock = RIGHT, w = 116, dockmargin = { 6, 0, 0, 0 }, variant = "primary", font = "XGUI_SmallBold", label = cfg.addLabel, parent = bar }
	btnAdd.DoClick = function()
		local menu = DermaMenu()
		menu:SetSkin( xgui.settings.skin )
		local addedAny = false
		for _, p in ipairs( player.GetAll() ) do
			addedAny = true
			menu:AddOption( p:Nick() .. "  |  " .. p:GetUserGroup(), function()
				if IsValid( p ) then showQuickPunishWindow( cfg.mode, p ) end
			end )
		end
		if not addedAny then
			menu:AddOption( "No players online", function() end )
		end
		menu:Open()
	end

	local sbox = xlib.makesearchbox{
		dock = FILL,
		placeholder = "Filter " .. string.lower( cfg.plural ) .. " by name, SteamID, admin (Ctrl+F)...",
		parent = bar,
		onSearch = function( val )
			view.filter = string.lower( string.Trim( val or "" ) )
			view.populate()
		end,
	}
	view.searchbox = sbox

	local foot = xlib.makepanel{ dock = BOTTOM, h = 42, dockmargin = { 0, 10, 0, 0 }, dockpadding = { 10, 7, 10, 7 }, card = true, parent = parentPanel }
	local countLbl = xlib.makelabel{ dock = LEFT, label = "0 active", font = "XGUI_SmallBold", muted = true, parent = foot }
	local btnRemoveSel = xlib.makebutton{ dock = RIGHT, w = 136, variant = "danger", font = "XGUI_SmallBold", label = cfg.removeLabel .. " Selected", disabled = true, parent = foot }

	local card = xlib.makepanel{ dock = FILL, dockpadding = { 6, 6, 6, 6 }, card = true, parent = parentPanel }
	local list = xlib.makelistview{ dock = FILL, multiselect = false, rowheight = 26, headerheight = 28, parent = card }
	list:AddColumn( "Player / SteamID" )
	list:AddColumn( "Status" ):SetFixedWidth( 72 )
	list:AddColumn( cfg.byColumn ):SetFixedWidth( 140 )
	list:AddColumn( "Time Left" ):SetFixedWidth( 130 )

	local function doRemove( sid )
		if not sid or sid == "" then return end
		RunConsoleCommand( "ulx", cfg.removeCmd, sid )
	end

	btnRemoveSel.DoClick = function()
		local sel = list:GetSelected()[1]
		if IsValid( sel ) and sel._entry then
			doRemove( sel._entry.steamid )
		end
	end

	list.OnRowSelected = function()
		btnRemoveSel:SetDisabled( false )
	end

	list.OnRowRightClick = function( self, LineID, line )
		if not IsValid( line ) or not line._entry then return end
		local e = line._entry
		local menu = DermaMenu()
		menu:SetSkin( xgui.settings.skin )
		menu:AddOption( cfg.removeLabel .. " " .. ( e.name or e.steamid ), function()
			doRemove( e.steamid )
		end ):SetIcon( "icon16/accept.png" )

		if LocalPlayer():query( "ulx banid" ) then
			menu:AddOption( "Ban " .. ( e.name or e.steamid ) .. "...", function()
				xgui.ShowBanWindow( nil, e.steamid, false, false, nil, e.name )
			end ):SetIcon( "icon16/exclamation.png" )
		end

		if xgui.addPlayerContextMenu then
			menu:AddSpacer()
			xgui.addPlayerContextMenu( menu, e.name, e.steamid )
		end
		menu:Open()
	end

	local function formatRemaining( entry )
		if entry.permanent then return "Indefinite" end
		local elapsed = math.max( 0, os.time() - view.syncedAt )
		local left = math.max( 0, ( tonumber( entry.remaining ) or 0 ) - elapsed )
		if left <= 0 then return "Expiring..." end
		return xgui.ConvertTime( left )
	end

	function view.populate()
		local raw = xgui.data[cfg.dataType] or {}
		local total = #raw
		cfg.tabBtn:SetText( cfg.tabTitle .. " (" .. tostring( total ) .. ")" )

		local prevSid
		local curSel = list:GetSelected()[1]
		if IsValid( curSel ) and curSel._entry then prevSid = curSel._entry.steamid end

		list:Clear()
		btnRemoveSel:SetDisabled( true )

		local shown = 0
		local th = xgui.theme.get()
		for _, entry in ipairs( raw ) do
			local displayName = ( entry.name and entry.name ~= entry.steamid ) and ( entry.name .. " (" .. entry.steamid .. ")" ) or entry.steamid
			local match = ( view.filter == "" )
				or string.find( string.lower( displayName ), view.filter, 1, true )
				or string.find( string.lower( entry.admin or "" ), view.filter, 1, true )

			if match then
				shown = shown + 1
				local line = list:AddLine(
					displayName,
					entry.online and "Online" or "Offline",
					entry.admin or "Console",
					formatRemaining( entry )
				)
				line._entry = entry
				if IsValid( line.Columns[2] ) then
					line.Columns[2]._xguiCustomColor = true
					line.Columns[2]:SetTextColor( entry.online and th.success or th.textMuted )
				end
				if prevSid and entry.steamid == prevSid then
					list:SelectItem( line )
					btnRemoveSel:SetDisabled( false )
				end
			end
		end

		countLbl:SetText( tostring( shown ) .. " of " .. tostring( total ) .. " active " .. string.lower( cfg.plural ) )
		countLbl:SizeToContents()
	end

	function view.tickCountdowns()
		if not IsValid( parentPanel ) or not parentPanel:IsVisible() then return end
		for _, line in ipairs( list.Lines ) do
			if IsValid( line ) and line._entry and not line._entry.permanent then
				line:SetColumnText( 4, formatRemaining( line._entry ) )
			end
		end
	end

	xgui.hookEvent( cfg.dataType, "process", function()
		view.syncedAt = os.time()
		view.populate()
	end, "bansUpdate_" .. cfg.dataType )

	view.populate()
	return view
end

local mutesManager = createPunishmentView( mutesView, {
	mode = "mute",
	dataType = "activemutes",
	plural = "Mutes",
	tabBtn = btnTabMutes,
	tabTitle = "Active Mutes",
	addLabel = "Mute Player...",
	removeLabel = "Unmute",
	removeCmd = "unmuteid",
	byColumn = "Muted By",
} )
mutesSearchBox = mutesManager.searchbox

local gagsManager = createPunishmentView( gagsView, {
	mode = "gag",
	dataType = "activegags",
	plural = "Gags",
	tabBtn = btnTabGags,
	tabTitle = "Active Gags",
	addLabel = "Gag Player...",
	removeLabel = "Ungag",
	removeCmd = "ungagid",
	byColumn = "Gagged By",
} )
gagsSearchBox = gagsManager.searchbox

timer.Create( "XGUI_PunishmentCountdowns", 1, 0, function()
	if not IsValid( xgui.anchor ) or not xgui.anchor:IsVisible() then return end
	if activeSubView == "mutes" then
		mutesManager.tickCountdowns()
	elseif activeSubView == "gags" then
		gagsManager.tickCountdowns()
	end
end )

function xbans.UCLChanged()
	xbans.btnFreezeBan:SetDisabled( not LocalPlayer():query( "ulx freeze" ) )
	local canMute = LocalPlayer():query( "ulx mute" )
	local canGag = LocalPlayer():query( "ulx gag" )
	btnTabMutes:SetVisible( canMute )
	btnTabGags:SetVisible( canGag )
	if activeSubView == "mutes" and not canMute then switchSubView( "bans" ) end
	if activeSubView == "gags" and not canGag then switchSubView( "bans" ) end
end
hook.Add( "UCLChanged", "xgui_RefreshBansMenu", xbans.UCLChanged )
xbans.UCLChanged()

xgui.addModule( "Bans", xbans, "icon16/exclamation.png", "xgui_managebans" )
