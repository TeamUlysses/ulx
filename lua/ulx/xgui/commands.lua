--Commands module (formerly players module) v3 for ULX GUI -- Modern Responsive Layout
--Handles all user-executable commands, such as kick, slay, ban, etc.

local cmds = xlib.makepanel{ parent = xgui.null, transparent = true }
cmds.xguiResponsive = true
cmds.selcmd = nil
cmds.curargs = {}

---------------------------------
-- Left Column: Command Browser
---------------------------------
local leftCard = xlib.makepanel{ dock = LEFT, w = 235, dockmargin = { 0, 0, 10, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = cmds }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Commands", font = "XGUI_Header", parent = leftCard }

local cmdFilter = ""
cmds.searchbox = xlib.makesearchbox{
	dock = TOP,
	h = 30,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Search commands (Ctrl+F)...",
	parent = leftCard,
	onSearch = function( val )
		cmdFilter = string.lower( string.Trim( val or "" ) )
		cmds.applyCommandFilter()
	end
}
cmds.xguiSearchBox = cmds.searchbox

cmds.cmds = xlib.makelistlayout{ dock = FILL, parent = leftCard, padding = 2, spacing = 4 }

---------------------------------
-- Favorites & Recent Tracking
---------------------------------
cmds.recentCmds = cmds.recentCmds or {}

function cmds.isFavorite( cmdName )
	if not cmdName or not xgui.settings or type( xgui.settings.favoriteCmds ) ~= "table" then return false end
	for _, v in ipairs( xgui.settings.favoriteCmds ) do
		if v == cmdName then return true end
	end
	return false
end

function cmds.toggleFavorite( cmdName )
	if not cmdName then return end
	xgui.settings.favoriteCmds = xgui.settings.favoriteCmds or {}
	local removed = false
	for i = #xgui.settings.favoriteCmds, 1, -1 do
		if xgui.settings.favoriteCmds[i] == cmdName then
			table.remove( xgui.settings.favoriteCmds, i )
			removed = true
		end
	end
	if not removed then
		table.insert( xgui.settings.favoriteCmds, cmdName )
	end
	xgui.saveClientSettings()
	cmds.updateFavButton()
	cmds.refresh()
end

function cmds.recordRecent( cmdName )
	if not cmdName then return end
	-- Normalize opposite command back to its primary ULib command if applicable
	local primary = cmdName
	if ULib.cmds.translatedCmds[cmdName] and ULib.cmds.translatedCmds[cmdName].opposite == cmdName then
		for k, d in pairs( ULib.cmds.translatedCmds ) do
			if d.opposite == cmdName and k ~= cmdName then
				primary = d.cmd
				break
			end
		end
	end
	for i = #cmds.recentCmds, 1, -1 do
		if cmds.recentCmds[i] == primary then
			table.remove( cmds.recentCmds, i )
		end
	end
	table.insert( cmds.recentCmds, 1, primary )
	while #cmds.recentCmds > 6 do
		table.remove( cmds.recentCmds )
	end
	cmds.refresh()
end

---------------------------------
-- Right Column: Details & Args
---------------------------------
local rightCard = xlib.makepanel{ dock = RIGHT, w = 265, dockmargin = { 10, 0, 0, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = cmds }
local argTopRow = xlib.makepanel{ dock = TOP, h = 24, dockmargin = { 0, 0, 0, 4 }, transparent = true, parent = rightCard }
cmds.favBtn = xlib.makebutton{ dock = RIGHT, w = 78, h = 22, label = "Favorite", variant = "ghost", font = "XGUI_SmallBold", visible = false, tooltip = "Pin or unpin this command in Favorites", parent = argTopRow }
cmds.favBtn.DoClick = function()
	if cmds.selcmd then cmds.toggleFavorite( cmds.selcmd ) end
end
cmds.argHeader = xlib.makelabel{ dock = FILL, label = "Command Options", font = "XGUI_Header", parent = argTopRow }
cmds.argSubtitle = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 10 }, label = "Select a command on the left.", font = "XGUI_Small", muted = true, parent = rightCard }

function cmds.updateFavButton()
	if not IsValid( cmds.favBtn ) then return end
	if cmds.selcmd then
		cmds.favBtn:SetVisible( true )
		local isFav = cmds.isFavorite( cmds.selcmd )
		cmds.favBtn:SetText( isFav and "Pinned *" or "+ Pin" )
		cmds.favBtn.variant = isFav and "primary" or "ghost"
	else
		cmds.favBtn:SetVisible( false )
	end
end

cmds.argslist = xlib.makelistlayout{ dock = FILL, parent = rightCard }
cmds.argslist.secondaryPos = nil

---------------------------------
-- Center Column: Target Players
---------------------------------
local centerCard = xlib.makepanel{ dock = FILL, dockpadding = { 10, 10, 10, 10 }, card = true, parent = cmds }
cmds.mask = centerCard

-- Responsive column scaling for small & large displays
cmds.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.29 ), 155, 250 )
	local rw = math.Clamp( math.floor( w * 0.33 ), 175, 290 )
	if leftCard:GetWide() ~= lw then leftCard:SetWide( lw ) end
	if rightCard:GetWide() ~= rw then rightCard:SetWide( rw ) end
end

local playerHeaderBar = xlib.makepanel{ dock = TOP, h = 24, dockmargin = { 0, 0, 0, 6 }, transparent = true, parent = centerCard }
cmds.playerHeader = xlib.makelabel{ dock = LEFT, label = "Target Players", font = "XGUI_Header", parent = playerHeaderBar }

cmds.btnClearPlys = xlib.makebutton{ dock = RIGHT, w = 52, h = 22, label = "Clear", variant = "ghost", font = "XGUI_SmallBold", parent = playerHeaderBar }
cmds.btnClearPlys.DoClick = function()
	cmds.plist:ClearSelection()
	cmds.argslist:Close()
end

cmds.btnAllPlys = xlib.makebutton{ dock = RIGHT, w = 44, h = 22, dockmargin = { 0, 0, 4, 0 }, label = "All", variant = "ghost", font = "XGUI_SmallBold", parent = playerHeaderBar }
cmds.btnAllPlys.DoClick = function()
	if not cmds.plist:GetMultiSelect() then return end
	for _, line in ipairs( cmds.plist:GetLines() ) do
		cmds.plist:SelectItem( line )
	end
	if cmds.selcmd and ULib.cmds.translatedCmds[cmds.selcmd] and #cmds.plist:GetSelected() > 0 then
		cmds.argslist:Open( ULib.cmds.translatedCmds[cmds.selcmd], false )
	end
end

local playerFilter = ""
cmds.plySearch = xlib.makesearchbox{
	dock = TOP,
	h = 30,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Filter players...",
	parent = centerCard,
	onSearch = function( val )
		playerFilter = string.lower( string.Trim( val or "" ) )
		if cmds.selcmd and cmds.plist.open then
			cmds.refreshPlist()
		end
	end
}

cmds.emptyPlayers = xlib.makelabel{
	dock = FILL,
	label = "Select a command on the left to choose targets and arguments.",
	font = "XGUI_Body",
	muted = true,
	align = 5,
	parent = centerCard
}

cmds.plist = xlib.makelistview{ dock = FILL, multiselect = true, rowheight = 26, headerheight = 26, parent = centerCard }
cmds.plist:SetVisible( false )
cmds.plist:AddColumn( "Player" )
cmds.plist:AddColumn( "Group" ):SetFixedWidth( 95 )
cmds.plist.DoDoubleClick = function()
	if cmds.selcmd then cmds.runCmd( cmds.selcmd ) end
end
cmds.plist.OnRowRightClick = function( self, LineID, line )
	if not IsValid( line ) or not IsValid( line.ply ) then return end
	local ply = line.ply
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	if cmds.selcmd then
		menu:AddOption( "Run " .. cmds.selcmd .. " on " .. ply:Nick(), function()
			if not IsValid( ply ) then return end
			cmds.plist:ClearSelection()
			cmds.plist:SelectItem( line )
			cmds.runCmd( cmds.selcmd )
		end ):SetIcon( "icon16/lightning.png" )
		menu:AddSpacer()
	end
	if xgui.addPlayerContextMenu then
		xgui.addPlayerContextMenu( menu, ply:Nick(), ply:SteamID(), ply:SteamID64() )
	end
	menu:Open()
end

local function updateCenterChrome( showPlayers, msg )
	cmds.plist:SetVisible( showPlayers )
	cmds.plySearch:SetVisible( showPlayers )
	cmds.btnClearPlys:SetVisible( showPlayers )
	cmds.btnAllPlys:SetVisible( showPlayers and cmds.plist:GetMultiSelect() )
	cmds.emptyPlayers:SetVisible( not showPlayers )
	if msg then
		cmds.emptyPlayers:SetText( msg )
	end
	centerCard:InvalidateLayout( true )
end
updateCenterChrome( false )

---------------------------------
-- Panel Open / Close State
---------------------------------
function cmds.argslist:Open( cmd, secondary )
	self.secondaryPos = secondary
	self.open = true
	cmds.buildArgsList( cmd )
	self.scroll:SetVisible( true )
	self.scroll:SetAlpha( 255 )
end

function cmds.argslist:Close()
	self.open = false
	self.secondaryPos = nil
	self:Clear()
	cmds.curargs = {}
	if cmds.selcmd and cmds.plist.open then
		cmds.argHeader:SetText( cmds.selcmd )
		cmds.argSubtitle:SetText( "Select at least one player to configure." )
	else
		cmds.argHeader:SetText( "Command Options" )
		cmds.argSubtitle:SetText( "Select a command on the left." )
	end
	cmds.updateFavButton()
	self.scroll:SetVisible( false )
end

function cmds.plist:Open( arg )
	self.open = true
	cmds.refreshPlist( arg )
	updateCenterChrome( true )

	local targets = cmds.calculateValidPlayers( arg )
	local playerWillBeSelected = false
	for _, line in ipairs( cmds.plist:GetSelected() ) do
		if table.HasValue( targets, line.ply ) then
			playerWillBeSelected = true
			break
		end
	end
	if playerWillBeSelected then
		cmds.argslist:Open( ULib.cmds.translatedCmds[arg.cmd], false )
	else
		cmds.argslist:Close()
	end
end

function cmds.plist:Close()
	self.open = false
	if cmds.argslist.open then cmds.argslist:Close() end
	updateCenterChrome( false, cmds.selcmd and "This command does not target players.\nConfigure its options on the right." or "Select a command on the left to choose targets and arguments." )
end

---------------------------------
-- Command Selection & Filtering
---------------------------------
cmds.setselected = function( selcat, LineID )
	if selcat.Lines[LineID]:GetColumnText( 2 ) == cmds.selcmd then
		selcat:ClearSelection()
		cmds.selcmd = nil
		if cmds.plist.open then cmds.plist:Close() else cmds.argslist:Close() end
		updateCenterChrome( false, "Select a command on the left to choose targets and arguments." )
		return
	end

	for _, cat in pairs( cmds.cmd_contents ) do
		if cat ~= selcat then
			cat:ClearSelection()
		end
	end
	cmds.selcmd = selcat.Lines[LineID]:GetColumnText( 2 )

	if cmds.permissionChanged then cmds.refreshPlist() return end

	local cmd = ULib.cmds.translatedCmds[cmds.selcmd]
	if not cmd then return end
	if cmd.args[2] and ( cmd.args[2].type == ULib.cmds.PlayersArg or cmd.args[2].type == ULib.cmds.PlayerArg ) then
		cmds.plist:Open( cmd.args[2] )
	else
		cmds.plist:Close()
		updateCenterChrome( false, "No player target required.\nUse the options panel on the right to run \"" .. cmds.selcmd .. "\"." )
		cmds.argslist:Open( cmd, true )
	end
end

function cmds.refreshPlist( arg )
	if not arg and cmds.selcmd and ULib.cmds.translatedCmds[cmds.selcmd] then
		arg = ULib.cmds.translatedCmds[cmds.selcmd].args[2]
	end
	if not arg or ( arg.type ~= ULib.cmds.PlayersArg and arg.type ~= ULib.cmds.PlayerArg ) then return end

	local lastplys = {}
	for _, Line in pairs( cmds.plist.Lines ) do
		if Line:IsLineSelected() then table.insert( lastplys, Line:GetColumnText( 1 ) ) end
	end

	local targets = cmds.calculateValidPlayers( arg )

	cmds.plist:Clear()
	local isMulti = ( arg.type == ULib.cmds.PlayersArg )
	cmds.plist:SetMultiSelect( isMulti )
	cmds.btnAllPlys:SetVisible( isMulti and cmds.plist.open )

	for _, ply in ipairs( targets ) do
		local nick = ply:Nick()
		local grp = ply:GetUserGroup()
		if playerFilter == "" or string.find( string.lower( nick ), playerFilter, 1, true ) or string.find( string.lower( grp ), playerFilter, 1, true ) then
			local line = cmds.plist:AddLine( nick, grp )
			line.ply = ply
			line.OnSelect = function()
				if cmds.permissionChanged then return end
				if not cmds.argslist.open and cmds.selcmd and ULib.cmds.translatedCmds[cmds.selcmd] then
					cmds.argslist:Open( ULib.cmds.translatedCmds[cmds.selcmd], false )
				end
			end

			if table.HasValue( lastplys, nick ) then
				cmds.plist:SelectItem( line )
			end
		end
	end

	cmds.plist:SortByColumn( 1, false )

	if not cmds.plist:GetMultiSelect() then
		local firstSelected = cmds.plist:GetSelected()[1]
		cmds.plist:ClearSelection()
		if firstSelected then cmds.plist:SelectItem( firstSelected ) end
	end

	if not cmds.plist:GetSelectedLine() then
		if cmds.argslist.open then
			cmds.argslist:Close()
		end
	end
end

function cmds.calculateValidPlayers( arg )
	if not arg then arg = ULib.cmds.translatedCmds[cmds.selcmd].args[2] end

	local access, tag = LocalPlayer():query( arg.cmd )
	local restrictions = {}
	ULib.cmds.PlayerArg.processRestrictions( restrictions, LocalPlayer(), arg, ulx.getTagArgNum( tag, 1 ) )

	local targets = restrictions.restrictedTargets
	if targets == false then
		targets = {}
	elseif targets == nil then
		targets = player.GetAll()
	end
	return targets
end

function cmds.buildArgsList( cmd )
	cmds.argslist:Clear()
	cmds.curargs = {}

	cmds.argHeader:SetText( cmd.cmd )
	cmds.argHeader:SizeToContents()
	cmds.argSubtitle:SetText( cmd.category and ( "Category: " .. cmd.category ) or "ULX Command" )
	cmds.argSubtitle:SizeToContents()
	cmds.updateFavButton()

	local argnum = 0
	local zpos = 0
	local expectingplayers = cmd.args[2] and ( ( cmd.args[2].type == ULib.cmds.PlayersArg ) or ( cmd.args[2].type == ULib.cmds.PlayerArg ) ) or false

	for _, arg in ipairs( cmd.args ) do
		if not arg.type.invisible then
			argnum = argnum + 1
			if not ( argnum == 1 and expectingplayers ) then
				if arg.invisible ~= true then
					local curitem = arg
					if curitem.repeat_min then
						local panel = xlib.makepanel{ h = 28, transparent = true, parent = cmds.argslist }
						panel:DockMargin( 0, 0, 0, 6 )
						local choices = {}
						panel.argnum = argnum
						panel.xguiIgnore = true
						panel.arg = curitem
						panel.addbutton = xlib.makebutton{ label = "+ Add", dock = LEFT, w = 110, h = 26, parent = panel }
						panel.addbutton.DoClick = function( self )
							local parent = self:GetParent()
							local ctrl = parent.arg.type.x_getcontrol( parent.arg, parent.argnum, cmds.argslist )
							ctrl:DockMargin( 0, 0, 0, 6 )
							cmds.argslist:Add( ctrl )
							if IsValid( choices[#choices] ) then ctrl:MoveToAfter( choices[#choices] ) end
							table.insert( choices, ctrl )
							table.insert( cmds.curargs, ctrl )
							panel.removebutton:SetDisabled( false )
							if parent.arg.repeat_max and #choices >= parent.arg.repeat_max then self:SetDisabled( true ) end
						end
						panel.removebutton = xlib.makebutton{ label = "- Remove", dock = RIGHT, w = 110, h = 26, disabled = true, parent = panel }
						panel.PerformLayout = function( self, w, h )
							if w <= 0 then return end
							local half = math.floor( ( w - 6 ) * 0.5 )
							panel.addbutton:SetWide( half )
							panel.removebutton:SetWide( w - half - 6 )
						end
						panel.removebutton.DoClick = function( self )
							local parent = self:GetParent()
							local ctrl = choices[#choices]
							if IsValid( ctrl ) then ctrl:Remove() end
							table.remove( choices )
							table.remove( cmds.curargs )
							panel.addbutton:SetDisabled( false )
							if #choices <= parent.arg.repeat_min then self:SetDisabled( true ) end
						end
						cmds.argslist:Add( panel )
						panel:SetZPos( zpos )
						zpos = zpos + 1
						for i = 1, curitem.repeat_min do
							local ctrl = arg.type.x_getcontrol( arg, argnum, cmds.argslist )
							ctrl:DockMargin( 0, 0, 0, 6 )
							cmds.argslist:Add( ctrl )
							ctrl:SetZPos( zpos )
							zpos = zpos + 1
							table.insert( choices, ctrl )
							table.insert( cmds.curargs, ctrl )
						end
					else
						local panel = arg.type.x_getcontrol( arg, argnum, cmds.argslist )
						panel:DockMargin( 0, 0, 0, 8 )
						table.insert( cmds.curargs, panel )
						if curitem.type == ULib.cmds.NumArg and IsValid( panel.TextArea ) then
							panel.TextArea.OnEnter = function( self )
								cmds.runCmd( cmd.cmd )
							end
						elseif curitem.type == ULib.cmds.StringArg then
							panel.OnEnter = function( self )
								cmds.runCmd( cmd.cmd )
							end
						end
						cmds.argslist:Add( panel )
						panel:SetZPos( zpos )
						zpos = zpos + 1
					end
				end
			end
		end
	end

	if LocalPlayer():query( cmd.cmd ) then
		local panel = xlib.makebutton{ label = "Run: " .. cmd.cmd, h = 32, variant = "primary", font = "XGUI_BodyBold", parent = cmds.argslist }
		panel:DockMargin( 0, 6, 0, 6 )
		panel.xguiIgnore = true
		panel.DoClick = function()
			cmds.runCmd( cmd.cmd )
		end
		cmds.argslist:Add( panel )
		panel:SetZPos( zpos )
		zpos = zpos + 1
	end
	if cmd.opposite and LocalPlayer():query( cmd.opposite ) then
		local panel = xlib.makebutton{ label = "Run: " .. cmd.opposite, h = 30, font = "XGUI_Body", parent = cmds.argslist }
		panel:DockMargin( 0, 0, 0, 8 )
		panel.DoClick = function()
			cmds.runCmd( cmd.opposite )
		end
		panel.xguiIgnore = true
		cmds.argslist:Add( panel )
		panel:SetZPos( zpos )
		zpos = zpos + 1
	end
	if cmd.helpStr then
		local helpCard = xlib.makepanel{ dockpadding = { 8, 8, 8, 8 }, parent = cmds.argslist }
		helpCard:DockMargin( 0, 4, 0, 4 )
		helpCard.xguiIgnore = true
		local lbl = xlib.makelabel{ dock = TOP, label = cmd.helpStr, wrap = true, font = "XGUI_Small", muted = true, parent = helpCard }
		helpCard.PerformLayout = function( self, w, h )
			if IsValid( lbl ) then
				local targetH = math.max( 24, lbl:GetTall() + 18 )
				if self:GetTall() ~= targetH then self:SetTall( targetH ) end
			end
		end
		helpCard:SetTall( 40 )
		cmds.argslist:Add( helpCard )
		helpCard:SetZPos( zpos )
		zpos = zpos + 1
	end
end

function cmds.runCmd( cmd )
	local cmdParts = string.Explode( " ", cmd )
	if cmds.plist:IsVisible() then
		local plys = {}
		for _, line in ipairs( cmds.plist:GetSelected() ) do
			table.insert( plys, "$" .. ULib.getUniqueIDForPlayer( line.ply ) )
			table.insert( plys, "," )
		end
		table.remove( plys )
		table.insert( cmdParts, table.concat( plys ) )
	end

	for _, arg in ipairs( cmds.curargs ) do
		if not arg.xguiIgnore and IsValid( arg ) then
			table.insert( cmdParts, arg:GetValue() )
		end
	end
	RunConsoleCommand( unpack( cmdParts ) )
	cmds.recordRecent( cmd )
end

function cmds.playerNameChanged( ply, old, new )
	for _, line in ipairs( cmds.plist.Lines ) do
		if line:GetColumnText( 1 ) == old then
			line:SetColumnText( 1, new )
		end
	end
end

function cmds.applyCommandFilter()
	cmds.refresh()
end

cmds.refresh = function( permissionChanged )
	local lastcmd = cmds.selcmd
	cmds.cmds:Clear()
	cmds.cmd_contents = {}
	cmds.expandedcat = nil
	cmds.selcmd = nil
	cmds.permissionChanged = true

	local newcategories = {}
	local sortcategories = {}
	local matchedCmdFound = false
	local rowH = 24

	local function makeCategoryList( catKey, displayTitle, expandedByDefault )
		local list = xlib.makelistview{ headerheight = 0, multiselect = false, rowheight = rowH, h = 136 }
		list.OnRowSelected = function( self, LineID ) cmds.setselected( self, LineID ) end
		list.OnRowRightClick = function( self, LineID, line )
			if not IsValid( line ) then return end
			local fullCmd = line:GetColumnText( 2 )
			local menu = DermaMenu()
			menu:SetSkin( xgui.settings.skin )
			local isFav = cmds.isFavorite( fullCmd )
			menu:AddOption( isFav and "Remove from Favorites" or "Add to Favorites", function()
				cmds.toggleFavorite( fullCmd )
			end ):SetIcon( isFav and "icon16/star.png" or "icon16/add.png" )
			menu:Open()
		end
		list:AddColumn( "" )
		local cat = xlib.makecat{ label = displayTitle, contents = list, expanded = expandedByDefault, headerheight = 26, parent = xgui.null }
		cat:DockMargin( 0, 0, 0, 4 )
		function cat.Header:OnMousePressed( mcode )
			if mcode == MOUSE_LEFT then
				self:GetParent():Toggle()
				if cmdFilter == "" and catKey ~= "__favorites" and catKey ~= "__recent" then
					if cmds.expandedcat then
						if cmds.expandedcat ~= self:GetParent() then
							cmds.expandedcat:Toggle()
						else
							cmds.expandedcat = nil
							return
						end
					end
					cmds.expandedcat = self:GetParent()
				end
				return
			end
			return self:GetParent():OnMousePressed( mcode )
		end
		cmds.cmd_contents[catKey] = list
		return cat, list
	end

	local function canAccessCmd( data )
		if not data then return false end
		local opposite = data.opposite
		return LocalPlayer():query( data.cmd ) or ( opposite and LocalPlayer():query( opposite ) )
	end

	local function matchesCmdFilter( data, catname )
		local shortName = string.gsub( data.cmd, "ulx ", "" )
		return ( cmdFilter == "" )
			or string.find( string.lower( shortName ), cmdFilter, 1, true )
			or string.find( string.lower( data.cmd ), cmdFilter, 1, true )
			or string.find( string.lower( catname or "" ), cmdFilter, 1, true )
			or ( data.helpStr and string.find( string.lower( data.helpStr ), cmdFilter, 1, true ) )
	end

	-- Pinned Favorites category
	if xgui.settings and type( xgui.settings.favoriteCmds ) == "table" and #xgui.settings.favoriteCmds > 0 then
		local favCat, favList
		for _, favCmd in ipairs( xgui.settings.favoriteCmds ) do
			local data = ULib.cmds.translatedCmds[favCmd]
			if data and canAccessCmd( data ) and matchesCmdFilter( data, "Favorites" ) then
				if not favCat then
					favCat, favList = makeCategoryList( "__favorites", "Favorites", true )
				end
				local shortName = string.gsub( data.cmd, "ulx ", "" )
				local line = favList:AddLine( "* " .. shortName, data.cmd )
				if data.cmd == lastcmd then
					favList:SelectItem( line )
					matchedCmdFound = true
				end
			end
		end
		if favCat then
			local count = #favList:GetLines()
			favCat:SetLabel( "Favorites (" .. count .. ")" )
			cmds.cmds:Add( favCat )
			favList:SetHeight( rowH * count + 2 )
		end
	end

	-- Recent Commands category
	if #cmds.recentCmds > 0 and cmdFilter == "" then
		local recCat, recList
		for _, recCmd in ipairs( cmds.recentCmds ) do
			local data = ULib.cmds.translatedCmds[recCmd]
			if data and canAccessCmd( data ) then
				if not recCat then
					recCat, recList = makeCategoryList( "__recent", "Recent", false )
				end
				local shortName = string.gsub( data.cmd, "ulx ", "" )
				recList:AddLine( shortName, data.cmd )
			end
		end
		if recCat then
			local count = #recList:GetLines()
			recCat:SetLabel( "Recent (" .. count .. ")" )
			cmds.cmds:Add( recCat )
			recList:SetHeight( rowH * count + 2 )
		end
	end

	for cmd, data in pairs( ULib.cmds.translatedCmds ) do
		local opposite = data.opposite
		if opposite ~= cmd and canAccessCmd( data ) then
			local shortName = string.gsub( data.cmd, "ulx ", "" )
			local catname = data.category
			if catname == nil or catname == "" then catname = "_Uncategorized" end

			if matchesCmdFilter( data, catname ) then
				if not cmds.cmd_contents[catname] then
					local cat = makeCategoryList( catname, catname, ( cmdFilter ~= "" ) )
					newcategories[catname] = cat
					table.insert( sortcategories, catname )
				end
				local line = cmds.cmd_contents[catname]:AddLine( shortName, data.cmd )
				if data.cmd == lastcmd and not matchedCmdFound then
					cmds.cmd_contents[catname]:SelectItem( line )
					cmds.expandedcat = cmds.cmd_contents[catname]:GetParent()
					cmds.expandedcat:SetExpanded( true )
					matchedCmdFound = true
				end
			end
		end
	end

	if not matchedCmdFound then
		if cmds.plist.open then
			cmds.plist:Close()
		elseif cmds.argslist.open then
			cmds.argslist:Close()
		end
	else
		cmds.selcmd = lastcmd
	end
	cmds.updateFavButton()

	table.sort( sortcategories )
	for _, catname in ipairs( sortcategories ) do
		local cat = newcategories[catname]
		local count = #cat.Contents:GetLines()
		cat:SetLabel( catname .. " (" .. count .. ")" )
		cmds.cmds:Add( cat )
		cat.Contents:SortByColumn( 1 )
		cat.Contents:SetHeight( rowH * count + 2 )
	end
	cmds.cmds:InvalidateLayout( true )
	cmds.permissionChanged = nil
end

cmds.refresh()
hook.Add( "UCLChanged", "xgui_RefreshPlayerCmds", cmds.refresh )
hook.Add( "ULibPlayerNameChanged", "xgui_plyUpdateCmds", cmds.playerNameChanged )
xgui.addModule( "Cmds", cmds, "icon16/user_gray.png" )
