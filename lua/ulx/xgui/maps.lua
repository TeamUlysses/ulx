--Maps module for ULX GUI -- Modern Responsive Layout
--Lists maps on server, allows for map voting, changing levels, etc. All players may access this menu.

ulx.votemaps = ulx.votemaps or {}
xgui.prepareDataType( "votemaps", ulx.votemaps )

local maps = xlib.makepanel{ parent = xgui.null, transparent = true }
maps.xguiResponsive = true

---------------------------------
-- Left Card: Searchable Map List
---------------------------------
local leftCard = xlib.makepanel{ dock = LEFT, w = 290, dockmargin = { 0, 0, 12, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = maps }

maps.maplabel = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Server Votemaps", font = "XGUI_Header", parent = leftCard }

local mapFilter = ""
maps.searchbox = xlib.makesearchbox{
	dock = TOP,
	h = 30,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Filter maps (Ctrl+F)...",
	parent = leftCard,
	onSearch = function( val )
		mapFilter = string.lower( string.Trim( val or "" ) )
		maps.updateVoteMaps()
	end
}
maps.xguiSearchBox = maps.searchbox

maps.list = xlib.makelistview{ dock = FILL, multiselect = true, headerheight = 0, rowheight = 24, parent = leftCard }
maps.list:AddColumn( "Map Name" )

---------------------------------
-- Right Card: Preview & Actions
---------------------------------
local rightCard = xlib.makepanel{ dock = FILL, dockpadding = { 16, 14, 16, 14 }, card = true, parent = maps }

-- Preview Header
local previewRow = xlib.makepanel{ dock = TOP, h = 220, dockmargin = { 0, 0, 0, 14 }, transparent = true, parent = rightCard }

local thumbFrame = xlib.makepanel{ dock = LEFT, w = 220, dockmargin = { 0, 0, 16, 0 }, dockpadding = { 6, 6, 6, 6 }, parent = previewRow }
maps.disp = vgui.Create( "DImage", thumbFrame )
maps.disp:Dock( FILL )
maps.disp:SetMaterial( Material( "maps/thumb/noicon.png" ) )

-- Responsive column & thumbnail scaling for small displays
maps.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.36 ), 170, 320 )
	if leftCard:GetWide() ~= lw then leftCard:SetWide( lw ) end
end

previewRow.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local thumbSize = math.Clamp( math.floor( w * 0.38 ), 120, 220 )
	if thumbFrame:GetWide() ~= thumbSize then thumbFrame:SetWide( thumbSize ) end
	if self:GetTall() ~= math.max( 176, thumbSize ) then self:SetTall( math.max( 176, thumbSize ) ) end
end

local infoCol = xlib.makepanel{ dock = FILL, transparent = true, parent = previewRow }
maps.curmap = xlib.makelabel{ dock = TOP, dockmargin = { 0, 4, 0, 6 }, label = "No Map Selected", font = "XGUI_Title", parent = infoCol }
maps.statusBadge = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 14 }, label = "Select a map from the list to vote or change level.", font = "XGUI_Small", muted = true, parent = infoCol }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 4, 0, 4 }, label = "Gamemode Override:", font = "XGUI_SmallBold", muted = true, parent = infoCol }
maps.gamemode = xlib.makecombobox{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 12 }, text = "<default>", parent = infoCol }

maps.nextLevelLabel = xlib.makelabel{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Nextlevel (cvar):", font = "XGUI_SmallBold", muted = true, parent = infoCol }
maps.nextlevel = xlib.makecombobox{ dock = TOP, h = 28, repconvar = "rep_nextlevel", convarblanklabel = "<not specified>", parent = infoCol }

-- Action Buttons
local actionsPanel = xlib.makepanel{ dock = TOP, h = 152, transparent = true, parent = rightCard }

maps.vote = xlib.makebutton{ dock = TOP, h = 34, dockmargin = { 0, 0, 0, 8 }, variant = "primary", font = "XGUI_BodyBold", label = "Vote to play this map", parent = actionsPanel }
maps.vote.DoClick = function()
	if maps.curmap:GetValue() ~= "No Map Selected" then
		RunConsoleCommand( "ulx", "votemap", maps.curmap:GetValue() )
	end
end

maps.svote = xlib.makebutton{ dock = TOP, h = 32, dockmargin = { 0, 0, 0, 8 }, label = "Start server-wide vote for selected map(s)", parent = actionsPanel }
maps.svote.DoClick = function()
	if maps.curmap:GetValue() ~= "No Map Selected" then
		local votemaps = {}
		for k, v in ipairs( maps.list:GetSelected() ) do
			table.insert( votemaps, v:GetColumnText( 1 ) )
		end
		RunConsoleCommand( "ulx", "votemap2", unpack( votemaps ) )
	end
end

maps.changemap = xlib.makebutton{ dock = TOP, h = 32, dockmargin = { 0, 0, 0, 8 }, variant = "danger", disabled = true, label = "Force changelevel to this map", parent = actionsPanel }
maps.changemap.DoClick = function()
	if maps.curmap:GetValue() ~= "No Map Selected" then
		xlib.confirm(
			"Are you sure you would like to change the level to \"" .. maps.curmap:GetValue() .. "\"?",
			"Confirm Map Change",
			"Change Level",
			function()
				RunConsoleCommand( "ulx", "map", maps.curmap:GetValue(), ( maps.gamemode:GetValue() ~= "<default>" ) and maps.gamemode:GetValue() or nil )
			end,
			"Cancel",
			nil,
			{ danger = true }
		)
	end
end

maps.vetomap = xlib.makebutton{ dock = TOP, h = 30, label = "Veto active map vote", parent = actionsPanel }
maps.vetomap.DoClick = function()
	RunConsoleCommand( "ulx", "veto" )
end

maps.list.OnRowSelected = function( self, LineID, Line )
	local mapName = maps.list:GetSelected()[1]:GetColumnText( 1 )
	if ULib.fileExists( "maps/thumb/" .. mapName .. ".png" ) then
		maps.disp:SetMaterial( Material( "maps/thumb/" .. mapName .. ".png" ) )
	else
		maps.disp:SetMaterial( Material( "maps/thumb/noicon.png" ) )
	end
	maps.curmap:SetText( Line:GetColumnText( 1 ) )
	maps.curmap:SizeToContents()
	if Line.isNotVotemap then
		maps.statusBadge:SetText( "Admin Map (not in public votemap list)" )
	else
		maps.statusBadge:SetText( "Public Votemap Eligible" )
	end
	maps.updateButtonStates()
end

function maps.addMaptoList( mapname, lastselected )
	if mapFilter ~= "" and not string.find( string.lower( mapname ), mapFilter, 1, true ) then
		return
	end
	local line = maps.list:AddLine( mapname )
	if table.HasValue( lastselected, mapname ) then
		maps.list:SelectItem( line )
	end
	line.isNotVotemap = nil
	if not table.HasValue( ulx.votemaps, mapname ) then
		line:SetAlpha( 140 )
		line.isNotVotemap = true
	end
end

function maps.updateVoteMaps()
	local lastselected = {}
	for _, Line in pairs( maps.list.Lines ) do
		if Line:IsLineSelected() then table.insert( lastselected, Line:GetColumnText( 1 ) ) end
	end

	maps.list:Clear()
	maps.nextlevel:Clear()

	if LocalPlayer():query( "ulx map" ) then
		maps.maplabel:SetText( "Server Maps (Votemaps highlighted)" )
		maps.nextlevel:AddChoice( "<not specified>" )
		maps.nextlevel.ConVarUpdated( "nextlevel", "rep_nextlevel", nil, nil, GetConVar( "rep_nextlevel" ):GetString() )
		maps.nextLevelLabel:SetVisible( true )
		maps.nextlevel:SetVisible( true )
		maps.nextlevel:SetDisabled( false )
		for _, v in ipairs( ulx.maps ) do
			maps.addMaptoList( v, lastselected )
			maps.nextlevel:AddChoice( v )
		end
	else
		maps.maplabel:SetText( "Server Votemaps" )
		maps.nextLevelLabel:SetVisible( false )
		maps.nextlevel:SetVisible( false )
		maps.nextlevel:SetDisabled( true )
		for _, v in ipairs( ulx.votemaps ) do
			maps.addMaptoList( v, lastselected )
		end
	end
	if not maps.accessVotemap2 then
		local l = maps.list:GetSelected()[1]
		maps.list:ClearSelection()
		if l then maps.list:SelectItem( l ) end
	end
	maps.updateButtonStates()

	if ULib.cmds.translatedCmds["ulx votemap"] then
		ULib.cmds.translatedCmds["ulx votemap"].args[2].completes = xgui.data.votemaps
	end
end

function maps.updateGamemodes()
	local lastselected = maps.gamemode:GetValue()
	maps.gamemode:Clear()
	maps.gamemode:SetText( lastselected )
	maps.gamemode:AddChoice( "<default>" )

	local access, tag = LocalPlayer():query( "ulx map" )
	local restrictions = {}
	ULib.cmds.StringArg.processRestrictions( restrictions, ULib.cmds.translatedCmds["ulx map"].args[3], ulx.getTagArgNum( tag, 2 ) )

	for _, v in ipairs( restrictions.restrictedCompletes ) do
		maps.gamemode:AddChoice( v )
	end
end

function maps.updatePermissions()
	maps.vetomap:SetDisabled( true )
	RunConsoleCommand( "xgui", "getVetoState" )
	maps.accessVotemap = ( GetConVarNumber( "ulx_votemapEnabled" ) == 1 )
	maps.accessVotemap2 = LocalPlayer():query( "ulx votemap2" )
	maps.accessMap = LocalPlayer():query( "ulx map" )
	maps.updateGamemodes()
	maps.updateVoteMaps()
	maps.updateButtonStates()
end

function xgui.updateVetoButton( value )
	maps.vetomap:SetDisabled( not value )
end

function maps.updateButtonStates()
	maps.gamemode:SetDisabled( not maps.accessMap )
	maps.list:SetMultiSelect( maps.accessVotemap2 )
	if maps.list:GetSelectedLine() then
		maps.vote:SetDisabled( maps.list:GetSelected()[1].isNotVotemap or not maps.accessVotemap )
		maps.svote:SetDisabled( not maps.accessVotemap2 )
		maps.changemap:SetDisabled( not maps.accessMap )
	else
		maps.vote:SetDisabled( true )
		maps.svote:SetDisabled( true )
		maps.changemap:SetDisabled( true )
		maps.curmap:SetText( "No Map Selected" )
		maps.statusBadge:SetText( "Select a map from the list to vote or change level." )
		maps.disp:SetMaterial( Material( "maps/thumb/noicon.png" ) )
	end
end
maps.updateVoteMaps()

function maps.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
	if cl_cvar == "ulx_votemapenabled" then
		maps.accessVotemap = ( tonumber( new_val ) == 1 )
		maps.updateButtonStates()
	end
end
hook.Add( "ULibReplicatedCvarChanged", "XGUI_mapsUpdateVotemapEnabled", maps.ConVarUpdated )

xgui.hookEvent( "onProcessModules", nil, maps.updatePermissions, "mapsUpdatePermissions" )
xgui.hookEvent( "votemaps", "process", maps.updateVoteMaps, "mapsUpdateVotemaps" )
xgui.addModule( "Maps", maps, "icon16/map.png" )
