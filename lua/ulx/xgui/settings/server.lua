--Server settings module for ULX GUI -- Modern Responsive Layout
--A settings module for modifying server and ULX based settings. Also has the base code for loading server settings submodules.

local server = xlib.makepanel{ parent = xgui.null, transparent = true }
server.xguiResponsive = true

--------------------------GMOD Settings (Left Card)--------------------------
local gmodCard = xlib.makepanel{ dock = LEFT, w = 215, dockmargin = { 0, 0, 10, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = server }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "GMod Server", font = "XGUI_Header", parent = gmodCard }

local sidepanel = xlib.makescrollpanel{ dock = FILL, parent = gmodCard }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Alltalk setting:", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makecombobox{ dock = TOP, dockmargin = { 0, 0, 6, 8 }, h = 26, repconvar = "rep_sv_alltalk", isNumberConvar = true, choices = { "Team near you", "Team only", "Everyone near you", "Everyone" }, parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 10 }, label = "Enable Voice Chat", convar = xlib.ifListenHost( "sv_voiceenable" ), repconvar = xlib.ifNotListenHost( "rep_sv_voiceenable" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Disable AI", convar = xlib.ifListenHost( "ai_disabled" ), repconvar = xlib.ifNotListenHost( "rep_ai_disabled" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "AI Ignore Players", convar = xlib.ifListenHost( "ai_ignoreplayers" ), repconvar = xlib.ifNotListenHost( "rep_ai_ignoreplayers" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 10 }, label = "Keep Corpses", convar = xlib.ifListenHost( "ai_serverragdolls" ), repconvar = xlib.ifNotListenHost( "rep_ai_serverragdolls" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Stick to ground", convar = xlib.ifListenHost( "sv_sticktoground" ), repconvar = xlib.ifNotListenHost( "rep_sv_sticktoground" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "USE key prop pickups", convar = xlib.ifListenHost( "sv_playerpickupallowed" ), repconvar = xlib.ifNotListenHost( "rep_sv_playerpickupallowed" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Realistic fall damage", convar = xlib.ifListenHost( "mp_falldamage" ), repconvar = xlib.ifNotListenHost( "rep_mp_falldamage" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 10 }, label = "HEV Suit functionality", convar = xlib.ifListenHost( "gmod_suit" ), repconvar = xlib.ifNotListenHost( "rep_gmod_suit" ), parent = sidepanel }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Gravity", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = -1000, max = 1000, convar = xlib.ifListenHost( "sv_gravity" ), repconvar = xlib.ifNotListenHost( "rep_sv_gravity" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Ground Friction", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = -2, max = 16, convar = xlib.ifListenHost( "sv_friction" ), repconvar = xlib.ifNotListenHost( "rep_sv_friction" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Physics Timescale", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = 0, max = 4, decimal = 2, convar = xlib.ifListenHost( "phys_timescale" ), repconvar = xlib.ifNotListenHost( "rep_phys_timescale" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Weapon Deploy Speed", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = 0.1, max = 10, decimal = 2, convar = xlib.ifListenHost( "sv_defaultdeployspeed" ), repconvar = xlib.ifNotListenHost( "rep_sv_defaultdeployspeed" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Noclip Speed", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = 1, max = 10, convar = xlib.ifListenHost( "sv_noclipspeed" ), repconvar = xlib.ifNotListenHost( "rep_sv_noclipspeed" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Ammo Limit", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = 0, max = 9999, convar = xlib.ifListenHost( "gmod_maxammo" ), repconvar = xlib.ifNotListenHost( "rep_gmod_maxammo" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Physics Iterations", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = 0, max = 10, convar = xlib.ifListenHost( "gmod_physiterations" ), repconvar = xlib.ifNotListenHost( "rep_gmod_physiterations" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Client Timeout", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 175, min = 60, max = 300, convar = xlib.ifListenHost( "sv_timeout" ), repconvar = xlib.ifNotListenHost( "rep_sv_timeout" ), parent = sidepanel, fixclip = true }

------------------------ULX Category Menu (Middle Card)------------------------
local catCard = xlib.makepanel{ dock = LEFT, w = 195, dockmargin = { 0, 0, 10, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = server }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "ULX Modules", font = "XGUI_Header", parent = catCard }

local modFilter = ""
server.searchbox = xlib.makesearchbox{
	dock = TOP,
	h = 28,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Filter modules (Ctrl+F)...",
	parent = catCard,
	onSearch = function( val )
		modFilter = string.lower( string.Trim( val or "" ) )
		server.processModules()
	end
}
server.xguiSearchBox = server.searchbox

server.catList = xlib.makelistview{ dock = FILL, rowheight = 26, headerheight = 0, parent = catCard }
server.catList:AddColumn( "Server Setting Modules" )
server.catList.Columns[1].DoClick = function() end

-- Responsive column scaling for small displays
server.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local gw = math.Clamp( math.floor( w * 0.26 ), 145, 225 )
	local cw = math.Clamp( math.floor( w * 0.24 ), 135, 205 )
	if gmodCard:GetWide() ~= gw then gmodCard:SetWide( gw ) end
	if catCard:GetWide() ~= cw then catCard:SetWide( cw ) end
end

------------------------Active Submodule Card (Right Card)------------------------
server.mask = xlib.makepanel{ dock = FILL, dockpadding = { 12, 10, 12, 10 }, card = true, parent = server }
server.activeTitle = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Select a Module", font = "XGUI_Header", parent = server.mask }

server.panel = xlib.makepanel{ dock = FILL, transparent = true, parent = server.mask }
server.emptyHint = xlib.makelabel{ dock = FILL, label = "Choose a ULX server setting module from the list.", font = "XGUI_Body", muted = true, align = 5, parent = server.panel }

server.catList.OnRowSelected = function( self, LineID, Line )
	local mod = xgui.modules.submodule[Line:GetValue( 2 )]
	if not mod then return end
	local nPanel = mod.panel
	if nPanel ~= server.curPanel then
		if IsValid( server.curPanel ) then
			server.curPanel:SetVisible( false )
		end
		server.curPanel = nPanel
		server.activeTitle:SetText( mod.name )
		server.activeTitle:SizeToContents()
		server.emptyHint:SetVisible( false )
		nPanel:SetVisible( true )
		nPanel:SetAlpha( 255 )
		if nPanel.onOpen then nPanel.onOpen() end
	else
		server.curPanel = nil
		self:ClearSelection()
		nPanel:SetVisible( false )
		server.activeTitle:SetText( "Select a Module" )
		server.activeTitle:SizeToContents()
		server.emptyHint:SetVisible( true )
	end
end

function xgui.openServerModule( name )
	name = string.lower( name )
	for i = 1, #xgui.modules.submodule do
		local module = xgui.modules.submodule[i]
		if module.mtype == "server" and string.lower( module.name ) == name then
			if module.panel ~= server.curPanel then
				server.catList:ClearSelection()
				for j = 1, #server.catList.Lines do
					local line = server.catList.Lines[j]
					if string.lower( line:GetColumnText( 1 ) ) == name then
						server.catList:SelectItem( line )
						break
					end
				end
			end
			break
		end
	end
end

function server.processModules()
	server.catList:Clear()
	for i, module in ipairs( xgui.modules.submodule ) do
		if module.mtype == "server" and ( not module.access or LocalPlayer():query( module.access ) ) then
			local w, h = module.panel:GetSize()
			if w == 0 and h == 0 then module.panel:SetSize( 285, 322 ) end

			if module.panel.scroll then
				module.panel.scroll.panel = module.panel
				module.panel = module.panel.scroll
			end
			module.panel:SetParent( server.panel )

			if module.panel.xguiResponsive or module.panel.panel then
				module.panel:Dock( FILL )
			else
				module.panel:Dock( NODOCK )
				module.panel:SetPos( 0, 0 )
			end

			if modFilter == "" or string.find( string.lower( module.name ), modFilter, 1, true ) then
				local line = server.catList:AddLine( module.name, i )
				if module.panel == server.curPanel then
					server.curPanel = nil
					server.catList:SelectItem( line )
				else
					module.panel:SetVisible( false )
				end
			else
				if module.panel ~= server.curPanel then
					module.panel:SetVisible( false )
				end
			end
		end
	end
	server.catList:SortByColumn( 1, false )
end
server.processModules()

xgui.hookEvent( "onProcessModules", nil, server.processModules, "serverSettingsProcessModules" )
xgui.addSettingModule( "Server", server, "icon16/server.png", "xgui_svsettings" )


---------------------------
--Server Settings Modules--
---------------------------

-------------------------Admin Votemaps--------------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makelabel{ label = "Ratio of votes needed to accept a mapchange", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 1, decimal = 2, repconvar = "ulx_votemap2Successratio" } )
plist:Add( xlib.makelabel{ label = "\nMinimum votes for a successful mapchange", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 10, repconvar = "ulx_votemap2Minvotes" } )
xgui.addSubModule( "ULX Admin Votemaps", plist, nil, "server" )

-----------------------------Adverts-----------------------------
xgui.prepareDataType( "adverts" )
local adverts = xlib.makepanel{ parent = xgui.null, transparent = true }
adverts.xguiResponsive = true

local advLeft = xlib.makepanel{ dock = LEFT, w = 155, dockmargin = { 0, 0, 10, 0 }, transparent = true, parent = adverts }
adverts.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.36 ), 115, 185 )
	if advLeft:GetWide() ~= lw then advLeft:SetWide( lw ) end
end
local advLeftBtns = xlib.makepanel{ dock = BOTTOM, h = 26, dockmargin = { 0, 6, 0, 0 }, transparent = true, parent = advLeft }
adverts.removebutton = xlib.makebutton{ dock = FILL, dockmargin = { 0, 0, 4, 0 }, variant = "danger", label = "Remove", disabled = true, parent = advLeftBtns }
adverts.nodedown = xlib.makebutton{ dock = RIGHT, w = 24, icon = "icon16/bullet_arrow_down.png", centericon = true, parent = advLeftBtns, disabled = true }
adverts.nodeup = xlib.makebutton{ dock = RIGHT, w = 24, dockmargin = { 0, 0, 2, 0 }, icon = "icon16/bullet_arrow_up.png", centericon = true, parent = advLeftBtns, disabled = true }
adverts.tree = xlib.maketree{ dock = FILL, parent = advLeft }

local advRight = xlib.makescrollpanel{ dock = FILL, parent = adverts }
adverts.seloffset = 0
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Advert Message:", font = "XGUI_Small", muted = true, parent = advRight }
adverts.message = xlib.maketextbox{ dock = TOP, h = 26, dockmargin = { 0, 0, 6, 8 }, text = "Enter a message...", parent = advRight, selectall = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Time until advert repeats (sec):", font = "XGUI_Small", muted = true, parent = advRight }
adverts.time = xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 8 }, label = "<--->", value = 60, min = 1, max = 1000, tooltip = "Time in seconds till the advert is shown/repeated.", parent = advRight }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Advert Group:", font = "XGUI_Small", muted = true, parent = advRight }
adverts.group = xlib.makecombobox{ dock = TOP, h = 26, dockmargin = { 0, 0, 6, 8 }, enableinput = true, parent = advRight, tooltip = "Select or create a new advert group." }
local colorHolder = xlib.makepanel{ dock = TOP, h = 140, dockmargin = { 0, 0, 6, 8 }, transparent = true, parent = advRight }
adverts.color = xlib.makecolorpicker{ x = 0, y = 0, parent = colorHolder }

local csayContents = xlib.makelistlayout{ w = 150, h = 50, spacing = 4, parent = xgui.null, enablescroll = false }
csayContents:Add( xlib.makelabel{ label = "Display Time (seconds)", font = "XGUI_Small", muted = true } )
adverts.display = xlib.makeslider{ label = "<--->", min = 1, max = 60, value = 10, tooltip = "The time in seconds the CSay advert is displayed" }
csayContents:Add( adverts.display )
adverts.csay = xlib.makecat{ dock = TOP, dockmargin = { 0, 0, 6, 10 }, label = "Display in center (CSay)", checkbox = true, contents = csayContents, parent = advRight, expanded = false }

local advActions = xlib.makepanel{ dock = TOP, h = 30, dockmargin = { 0, 0, 6, 6 }, transparent = true, parent = advRight }
adverts.updatebutton = xlib.makebutton{ dock = LEFT, w = 95, h = 28, dockmargin = { 0, 0, 6, 0 }, label = "Update", parent = advActions, disabled = true }
local createAdvBtn = xlib.makebutton{ dock = LEFT, w = 95, h = 28, variant = "primary", label = "Create", parent = advActions }

adverts.tree.DoClick = function( self, node )
	adverts.removebutton:SetDisabled( false )
	adverts.updatebutton:SetDisabled( not node.data )
	adverts.nodeup:SetDisabled( not node.data or type( node.group ) == "number" )
	adverts.nodedown:SetDisabled( not node.data or not type( node.group ) == "number" or adverts.isBottomNode( node ) )
	adverts.group:SetText( type( node.group ) ~= "number" and node.group or "<No Group>" )
	if node.data then
		adverts.message:SetText( node.data.message )
		adverts.time:SetValue( node.data.rpt )
		adverts.color:SetColor( node.data.color )
		adverts.csay:SetOpen( node.data.len )
		adverts.csay:InvalidateLayout()
		adverts.display:SetValue( node.data.len or 10 )
	end
end

function adverts.isBottomNode( node )
	local parentnode = node:GetParentNode()
	local parentchildren = parentnode.ChildNodes:GetChildren()

	if parentnode:GetParentNode().ChildNodes then
		local parentparentchildren = parentnode:GetParentNode().ChildNodes:GetChildren()
		return parentchildren[#parentchildren] == node and parentparentchildren[#parentparentchildren] == parentnode
	else
		return not adverts.hasGroups or parentchildren[#parentchildren] == node
	end
end

function adverts.getNodePos( node )
	if type( node.group ) == "number" then return 1 end
	local parentchildren = node:GetParentNode().ChildNodes:GetChildren()
	local output = 0
	if parentchildren[#parentchildren] == node then output = 1 end
	if parentchildren[1] == node then output = output + 2 end
	return output
end

adverts.tree.DoRightClick = function( self, node )
	self:SetSelectedItem( node )
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	if not node.data then
		menu:AddOption( "Rename Group...", function() adverts.RenameAdvert( node:GetText() ) end )
	end
	menu:AddOption( "Delete", function() adverts.removeAdvert( node ) end )
	menu:Open()
end

createAdvBtn.DoClick = function()
	local col = adverts.color:GetColor()
	local rpt = tonumber( adverts.time:GetValue() )
	RunConsoleCommand( "xgui", "addAdvert", adverts.message:GetValue(), ( rpt < 0.1 ) and 0.1 or rpt, adverts.group:GetValue(), col.r, col.g, col.b, adverts.csay:GetExpanded() and adverts.display:GetValue() or nil )
end

adverts.removebutton.DoClick = function()
	adverts.removeAdvert( adverts.tree:GetSelectedItem() )
end

adverts.updatebutton.DoClick = function()
	local node = adverts.tree:GetSelectedItem()
	local col = adverts.color:GetColor()
	if ( ( ( type( node.group ) == "number" ) and "<No Group>" or node.group ) == adverts.group:GetValue() ) then
		RunConsoleCommand( "xgui", "updateAdvert", type( node.group ), node.group, node.number, adverts.message:GetValue(), ( adverts.time:GetValue() < 0.1 ) and 0.1 or adverts.time:GetValue(), col.r, col.g, col.b, adverts.csay:GetExpanded() and adverts.display:GetValue() or nil )
	else
		RunConsoleCommand( "xgui", "removeAdvert", node.group, node.number, type( node.group ), "hold" )
		RunConsoleCommand( "xgui", "addAdvert", adverts.message:GetValue(), ( adverts.time:GetValue() < 0.1 ) and 0.1 or adverts.time:GetValue(), adverts.group:GetValue(), col.r, col.g, col.b, adverts.csay:GetExpanded() and adverts.display:GetValue() or nil )
		adverts.selnewgroup = adverts.group:GetValue()
		if xgui.data.adverts[adverts.group:GetValue()] then
			adverts.seloffset = #xgui.data.adverts[adverts.group:GetValue()] + 1
		else
			adverts.seloffset = 1
		end
	end
end

adverts.nodeup.DoClick = function()
	adverts.nodedown:SetDisabled( true )
	adverts.nodeup:SetDisabled( true )
	local node = adverts.tree:GetSelectedItem()
	local state = adverts.getNodePos( node )
	if state <= 1 then
		RunConsoleCommand( "xgui", "moveAdvert", type( node.group ), node.group, node.number, node.number - 1 )
		adverts.seloffset = adverts.seloffset - 1
	else
		local parentnode = node:GetParentNode()
		local parentparentchildren = parentnode:GetParentNode().ChildNodes:GetChildren()
		local newgroup = "<No Group>"
		for i, v in ipairs( parentparentchildren ) do
			if v == parentnode then
				if parentparentchildren[i - 1] and type( parentparentchildren[i - 1].group ) ~= "number" then
					newgroup = parentparentchildren[i - 1].group
					adverts.selnewgroup = newgroup
					adverts.seloffset = #xgui.data.adverts[newgroup] + 1
				end
				break
			end
		end
		RunConsoleCommand( "xgui", "removeAdvert", node.group, node.number, type( node.group ), "hold" )
		RunConsoleCommand( "xgui", "addAdvert", node.data.message, node.data.rpt, newgroup, node.data.color.r, node.data.color.g, node.data.color.b, node.data.len )
		if newgroup == "<No Group>" then
			adverts.selnewgroup = #xgui.data.adverts + 1
			adverts.seloffset = 1
		end
	end
end

adverts.nodedown.DoClick = function()
	adverts.nodedown:SetDisabled( true )
	adverts.nodeup:SetDisabled( true )
	local node = adverts.tree:GetSelectedItem()
	local state = adverts.getNodePos( node )
	if state == 1 or state == 3 then
		local parentnode = type( node.group ) == "string" and node:GetParentNode() or node
		local parentchildren = parentnode:GetParentNode().ChildNodes:GetChildren()
		local newgroup = "<No Group>"
		for index, v in ipairs( parentchildren ) do
			if v == parentnode then
				local temp = 1
				while ( type( parentchildren[index + temp].group ) == "number" ) do
					temp = temp + 1
				end
				if type( parentchildren[index + temp].group ) ~= "number" then
					newgroup = parentchildren[index + temp].group
					adverts.selnewgroup = newgroup
					adverts.seloffset = 1
				end
				break
			end
		end
		RunConsoleCommand( "xgui", "removeAdvert", node.group, node.number, type( node.group ), "hold" )
		RunConsoleCommand( "xgui", "addAdvert", node.data.message, node.data.rpt, newgroup, node.data.color.r, node.data.color.g, node.data.color.b, node.data.len or "", "hold" )
		RunConsoleCommand( "xgui", "moveAdvert", type( newgroup ), newgroup, #xgui.data.adverts[newgroup] + 1, 1 )
	else
		RunConsoleCommand( "xgui", "moveAdvert", type( node.group ), node.group, node.number, node.number + 1 )
		adverts.seloffset = adverts.seloffset + 1
	end
end

function adverts.removeAdvert( node )
	if node then
		xlib.confirm(
			"Are you sure you want to delete this " .. ( node.data and "advert?" or "advert group?" ),
			"Confirm Deletion",
			"Delete",
			function()
				if node.data then
					RunConsoleCommand( "xgui", "removeAdvert", node.group, node.number, type( node.group ) )
				else
					RunConsoleCommand( "xgui", "removeAdvertGroup", node.group, type( node.group ) )
				end
				adverts.tree:SetSelectedItem( nil )
			end,
			"Cancel",
			nil,
			{ danger = true }
		)
	end
end

function adverts.RenameAdvert( old )
	local advertRename = xlib.makeframe{ label = "Rename Advert Group - " .. old, w = 380, h = 104, showclose = true, skin = xgui.settings.skin }
	advertRename.text = xlib.maketextbox{ x = 12, y = 40, w = 356, h = 26, text = old, parent = advertRename }
	advertRename.text.OnEnter = function( self )
		RunConsoleCommand( "xgui", "renameAdvertGroup", old, self:GetValue() )
		advertRename:Remove()
	end
	xlib.makebutton{ x = 150, y = 72, w = 80, h = 24, variant = "primary", label = "Save", parent = advertRename }.DoClick = function()
		advertRename.text:OnEnter()
	end
end

function adverts.updateAdverts()
	adverts.updatebutton:SetDisabled( true )
	adverts.nodeup:SetDisabled( true )
	adverts.nodedown:SetDisabled( true )
	adverts.removebutton:SetDisabled( true )
	local lastNode = adverts.tree:GetSelectedItem()
	if adverts.selnewgroup and lastNode then
		lastNode.group = adverts.selnewgroup
		lastNode.number = adverts.seloffset
		adverts.selnewgroup = nil
		adverts.seloffset = 0
	end
	local groupStates = {}
	if adverts.tree.RootNode.ChildNodes then
		for _, node in ipairs( adverts.tree.RootNode.ChildNodes:GetChildren() ) do
			if node.m_bExpanded then groupStates[node:GetText()] = true end
		end
	end
	adverts.hasGroups = false
	adverts.tree:Clear()
	adverts.group:Clear()
	adverts.group:AddChoice( "<No Group>" )
	adverts.group:ChooseOptionID( 1 )

	local sortGroups = {}
	local sortSingle = {}
	for group, advertgroup in pairs( xgui.data.adverts ) do
		if type( group ) == "string" then
			table.insert( sortGroups, group )
		else
			table.insert( sortSingle, { group = group, message = advertgroup[1].message } )
		end
	end
	table.sort( sortSingle, function( a, b ) return string.lower( a.message ) < string.lower( b.message ) end )
	table.sort( sortGroups, function( a, b ) return string.lower( a ) < string.lower( b ) end )
	for _, advert in ipairs( sortSingle ) do
		adverts.createNode( adverts.tree, xgui.data.adverts[advert.group][1], advert.group, 1, xgui.data.adverts[advert.group][1].message, lastNode )
	end
	for _, group in ipairs( sortGroups ) do
		local advertgroup = xgui.data.adverts[group]
		adverts.hasGroups = true
		local foldernode = adverts.tree:AddNode( group, "icon16/folder.png" )
		adverts.group:AddChoice( group )
		foldernode.group = group
		if lastNode and not lastNode.data and lastNode:GetValue() == group then
			adverts.tree:SetSelectedItem( foldernode )
			adverts.removebutton:SetDisabled( false )
		end
		for advert, data in ipairs( advertgroup ) do
			adverts.createNode( foldernode, data, group, advert, data.message, lastNode )
		end
		if groupStates[group] then foldernode:SetExpanded( true, true ) end
	end

	adverts.tree:InvalidateLayout()
	local node = adverts.tree:GetSelectedItem()
	if node then
		if adverts.seloffset ~= 0 then
			for i, v in ipairs( node:GetParentNode().ChildNodes:GetChildren() ) do
				if v == node then
					node = node:GetParentNode().ChildNodes:GetChildren()[i + adverts.seloffset]
					adverts.tree:SetSelectedItem( node )
					break
				end
			end
			adverts.seloffset = 0
		end
		if adverts.isBottomNode( node ) then adverts.nodedown:SetDisabled( true ) end
		adverts.nodeup:SetDisabled( type( node.group ) == "number" )
	end
end

function adverts.createNode( parent, data, group, number, message, lastNode )
	local node = parent:AddNode( message, data.len and "icon16/style.png" or "icon16/text_smallcaps.png" )
	node.data = data
	node.group = group
	node.number = number
	node:SetTooltip( xlib.wordWrap( message, 250, "Default" ) )
	if lastNode and lastNode.data then
		if lastNode.group == group and lastNode.number == number then
			adverts.tree:SetSelectedItem( node )
			adverts.group:SetText( type( node.group ) ~= "number" and node.group or "<No Group>" )
			adverts.updatebutton:SetDisabled( false )
			adverts.nodeup:SetDisabled( false )
			adverts.nodedown:SetDisabled( false )
			adverts.removebutton:SetDisabled( false )
		end
	end
end

function adverts.onOpen()
	ULib.queueFunctionCall( adverts.tree.InvalidateLayout, adverts.tree )
end
adverts.updateAdverts()
xgui.hookEvent( "adverts", "process", adverts.updateAdverts, "serverUpdateAdverts" )
xgui.addSubModule( "ULX Adverts", adverts, nil, "server" )

---------------------------Ban Message---------------------------
xgui.prepareDataType( "banmessage" )
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makelabel{ label = "Message Shown to Banned Users", font = "XGUI_Small", muted = true, zpos = 1 } )
plist.txtBanMessage = xlib.maketextbox{ zpos = 2, h = 210, multiline = true, dockmargin = { 0, 4, 0, 8 } }
plist:Add( plist.txtBanMessage )
plist:Add( xlib.makelabel{ label = "Insert variable:", font = "XGUI_Small", muted = true, zpos = 3 } )
plist.variablePicker = xlib.makecombobox{ h = 26, dockmargin = { 0, 4, 0, 8 }, choices = { "Banned By - Admin:SteamID who created the ban", "Ban Start - Date/Time the ban was created", "Reason", "Time Left", "SteamID (excluding non-number characters)", "SteamID64 (useful for constructing URLs for appealing bans)" }, zpos = 4 }
plist:Add( plist.variablePicker )

plist.btnPreview = xlib.makebutton{ h = 28, dockmargin = { 0, 2, 0, 6 }, label = "Preview Ban Message", zpos = 5 }
plist.btnPreview.DoClick = function()
	net.Start( "XGUI.PreviewBanMessage" )
		net.WriteString( plist.txtBanMessage:GetText() )
	net.SendToServer()
end
xgui.handleBanPreview = function( message )
	local preview = xlib.makeframe{ label = "Ban Message Preview", w = 400, h = 200 }
	local msgLbl = xlib.makelabel{ x = 20, y = 42, label = message, textcolor = Color( 191, 191, 191, 255 ), font = "DefaultLarge", parent = preview }
	msgLbl:SizeToContents()
	local close = xlib.makebutton{ x = 304, y = msgLbl:GetTall() + 50, w = 80, h = 26, variant = "primary", label = "Close", parent = preview }
	close.DoClick = function() preview:Remove() end
	preview:SetTall( msgLbl:GetTall() + 92 )
end
plist:Add( plist.btnPreview )

plist.btnSave = xlib.makebutton{ h = 30, variant = "primary", label = "Save Ban Message", zpos = 6 }
plist.btnSave.DoClick = function()
	net.Start( "XGUI.SaveBanMessage" )
		net.WriteString( plist.txtBanMessage:GetText() )
	net.SendToServer()
end
plist:Add( plist.btnSave )

plist.variablePicker.OnSelect = function( self, index )
	self:SetValue( "" )
	local vars = { "{{BANNED_BY}}", "{{BAN_START}}", "{{REASON}}", "{{TIME_LEFT}}", "{{STEAMID}}", "{{STEAMID64}}" }
	plist.txtBanMessage:SetText( plist.txtBanMessage:GetText() .. ( vars[index] or "" ) )
end

plist.updateBanMessage = function()
	plist.txtBanMessage:SetText( xgui.data.banmessage.message or "" )
end
plist.updateBanMessage()
xgui.hookEvent( "banmessage", "process", plist.updateBanMessage, "serverUpdateBanMessage" )
xgui.addSubModule( "ULX Ban Message", plist, nil, "server" )

------------------------------Echo-------------------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null }
plist:Add( xlib.makecheckbox{ label = "Echo players vote choices", repconvar = "ulx_voteEcho", dockmargin = { 0, 0, 0, 6 } } )
plist:Add( xlib.makecombobox{ h = 26, dockmargin = { 0, 0, 0, 6 }, repconvar = "ulx_logEcho", isNumberConvar = true, choices = { "Do not echo admin commands", "Echo admin commands anonymously", "Echo commands and identify admin", "Echo commands to admins only" } } )
plist:Add( xlib.makecombobox{ h = 26, dockmargin = { 0, 0, 0, 6 }, repconvar = "ulx_logSpawnsEcho", isNumberConvar = true, choices = { "Do not echo spawns", "Echo spawns to admins only", "Echo spawns to everyone" } } )
plist:Add( xlib.makecheckbox{ label = "Enable colored event echoes", repconvar = "ulx_logEchoColors", dockmargin = { 0, 0, 0, 8 } } )

plist:Add( xlib.makelabel{ label = "Default text color", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecolorpicker{ repconvar = "ulx_logEchoColorDefault", noalphamodetwo = true } )
plist:Add( xlib.makelabel{ label = "Color for console", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecolorpicker{ repconvar = "ulx_logEchoColorConsole", noalphamodetwo = true } )
plist:Add( xlib.makelabel{ label = "Color for self", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecolorpicker{ repconvar = "ulx_logEchoColorSelf", noalphamodetwo = true } )
plist:Add( xlib.makelabel{ label = "Color for everyone", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecolorpicker{ repconvar = "ulx_logEchoColorEveryone", noalphamodetwo = true } )
plist:Add( xlib.makecheckbox{ label = "Show team colors for players", repconvar = "ulx_logEchoColorPlayerAsGroup", dockmargin = { 0, 4, 0, 4 } } )
plist:Add( xlib.makelabel{ label = "Color for players (when above is disabled)", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecolorpicker{ repconvar = "ulx_logEchoColorPlayer", noalphamodetwo = true } )
plist:Add( xlib.makelabel{ label = "Color for everything else", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecolorpicker{ repconvar = "ulx_logEchoColorMisc", noalphamodetwo = true } )
xgui.addSubModule( "ULX Command/Event Echoes", plist, nil, "server" )

------------------------General Settings-------------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makeslider{ label = "Chat spam time", min = 0, max = 5, decimal = 1, repconvar = "ulx_chattime" } )
plist:Add( xlib.makelabel{ label = "\nAllow '/me' chat feature", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makecombobox{ h = 26, repconvar = "ulx_meChatEnabled", isNumberConvar = true, choices = { "Disabled", "Sandbox Only", "Enabled" } } )
plist:Add( xlib.makelabel{ label = "\nWelcome Message", font = "XGUI_Small", muted = true } )
plist:Add( xlib.maketextbox{ h = 26, repconvar = "ulx_welcomemessage", selectall = true } )
plist:Add( xlib.makelabel{ label = "Allowed variables: %curmap%, %host%", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makelabel{ label = "\nAuto Name-Changing Kicker", font = "XGUI_BodyBold" } )
plist:Add( xlib.makelabel{ label = "Number of name changes till kicked (0 disables)", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 10, decimal = 0, repconvar = "ulx_kickAfterNameChanges" } )
plist:Add( xlib.makeslider{ label = "Cooldown time (sec)", min = 0, max = 600, decimal = 0, repconvar = "ulx_kickAfterNameChangesCooldown" } )
plist:Add( xlib.makecheckbox{ label = "Warn players how many name-changes remain", repconvar = "ulx_kickAfterNameChangesWarning", dockmargin = { 0, 6, 0, 0 } } )
xgui.addSubModule( "ULX General Settings", plist, nil, "server" )

------------------------------Gimps------------------------------
xgui.prepareDataType( "gimps" )
local gimps = xlib.makepanel{ parent = xgui.null, transparent = true }
gimps.xguiResponsive = true
local gimpTop = xlib.makepanel{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 8 }, transparent = true, parent = gimps }
gimps.button = xlib.makebutton{ dock = RIGHT, w = 72, dockmargin = { 6, 0, 0, 0 }, variant = "primary", label = "Add", parent = gimpTop }
gimps.textbox = xlib.maketextbox{ dock = FILL, placeholder = "Add a gimp saying...", parent = gimpTop, selectall = true }
gimps.textbox.OnEnter = function( self )
	if self:GetValue() and self:GetValue() ~= "" then
		RunConsoleCommand( "xgui", "addGimp", self:GetValue() )
		self:SetText( "" )
	end
end
gimps.textbox.OnGetFocus = function( self )
	gimps.button:SetText( "Add" )
	self:SelectAllText()
	xgui.anchor:SetKeyboardInputEnabled( true )
end
gimps.button.DoClick = function( self )
	if self:GetValue() == "Add" then
		gimps.textbox:OnEnter()
	elseif gimps.list:GetSelectedLine() then
		RunConsoleCommand( "xgui", "removeGimp", gimps.list:GetSelected()[1]:GetColumnText( 1 ) )
	end
end
gimps.list = xlib.makelistview{ dock = FILL, multiselect = false, headerheight = 0, rowheight = 24, parent = gimps }
gimps.list:AddColumn( "Gimp Sayings" )
gimps.list.OnRowSelected = function() gimps.button:SetText( "Remove" ) end
gimps.updateGimps = function()
	gimps.list:Clear()
	for _, v in pairs( xgui.data.gimps ) do gimps.list:AddLine( v ) end
end
gimps.updateGimps()
xgui.hookEvent( "gimps", "process", gimps.updateGimps, "serverUpdateGimps" )
xgui.addSubModule( "ULX Gimps", gimps, nil, "server" )

------------------------Kick/Ban Reasons-------------------------
xgui.prepareDataType( "banreasons", ulx.common_kick_reasons )
local panel = xlib.makepanel{ parent = xgui.null, transparent = true }
panel.xguiResponsive = true
local reasonTop = xlib.makepanel{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 8 }, transparent = true, parent = panel }
panel.button = xlib.makebutton{ dock = RIGHT, w = 72, dockmargin = { 6, 0, 0, 0 }, variant = "primary", label = "Add", parent = reasonTop }
panel.textbox = xlib.maketextbox{ dock = FILL, placeholder = "Add a kick/ban reason...", parent = reasonTop, selectall = true }
panel.textbox.OnEnter = function( self )
	if self:GetValue() and self:GetValue() ~= "" then
		RunConsoleCommand( "xgui", "addBanReason", self:GetValue() )
		self:SetText( "" )
	end
end
panel.textbox.OnGetFocus = function( self )
	panel.button:SetText( "Add" )
	self:SelectAllText()
	xgui.anchor:SetKeyboardInputEnabled( true )
end
panel.button.DoClick = function( self )
	if self:GetValue() == "Add" then
		panel.textbox:OnEnter()
	elseif panel.list:GetSelectedLine() then
		RunConsoleCommand( "xgui", "removeBanReason", panel.list:GetSelected()[1]:GetColumnText( 1 ) )
	end
end
panel.list = xlib.makelistview{ dock = FILL, multiselect = false, headerheight = 0, rowheight = 24, parent = panel }
panel.list:AddColumn( "Kick/Ban Reasons" )
panel.list.OnRowSelected = function() panel.button:SetText( "Remove" ) end
panel.updateBanReasons = function()
	panel.list:Clear()
	for _, v in pairs( ulx.common_kick_reasons ) do panel.list:AddLine( v ) end
end
panel.updateBanReasons()
xgui.hookEvent( "banreasons", "process", panel.updateBanReasons, "serverUpdateBanReasons" )
xgui.addSubModule( "ULX Kick/Ban Reasons", panel, "xgui_managebans", "server" )

--------------------------Log Settings---------------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makecheckbox{ label = "Enable Logging to Files", repconvar = "ulx_logFile", dockmargin = { 0, 0, 0, 6 } } )
plist:Add( xlib.makecheckbox{ label = "Log Chat", repconvar = "ulx_logChat", dockmargin = { 0, 0, 0, 6 } } )
plist:Add( xlib.makecheckbox{ label = "Log Player Events (Connects, Deaths, etc.)", repconvar = "ulx_logEvents", dockmargin = { 0, 0, 0, 6 } } )
plist:Add( xlib.makecheckbox{ label = "Log Spawns (Props, Effects, Ragdolls, etc.)", repconvar = "ulx_logSpawns", dockmargin = { 0, 0, 0, 12 } } )
plist:Add( xlib.makelabel{ label = "Save log files to this directory:", font = "XGUI_Small", muted = true } )
local logdirbutton = xlib.makebutton{ h = 28, dockmargin = { 0, 4, 0, 0 } }
xlib.checkRepCvarCreated( "ulx_logdir" )
logdirbutton:SetText( "data/" .. GetConVar( "ulx_logDir" ):GetString() )
function logdirbutton.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
	if cl_cvar == "ulx_logdir" then
		logdirbutton:SetText( "data/" .. new_val )
	end
end
hook.Add( "ULibReplicatedCvarChanged", "XGUI_ulx_logDir", logdirbutton.ConVarUpdated )
plist:Add( logdirbutton )
xgui.addSubModule( "ULX Logs", plist, nil, "server" )

------------------------------Motd-------------------------------
xgui.prepareDataType( "motdsettings" )
local motdpnl = xlib.makepanel{ parent = xgui.null, transparent = true }
motdpnl.xguiResponsive = true

local motdFooter = xlib.makepanel{ dock = BOTTOM, h = 32, dockmargin = { 0, 8, 0, 0 }, transparent = true, parent = motdpnl }
local plist = xlib.makelistlayout{ dock = FILL, parent = motdpnl }

local fontWeights = { "normal", "bold", "100", "200", "300", "400", "500", "600", "700", "800", "900", "lighter", "bolder" }
local commonFonts = { "Arial", "Arial Black", "Calibri", "Candara", "Cambria", "Consolas", "Courier New", "Fraklin Gothic Medium", "Futura", "Georgia", "Helvetica", "Impact", "Lucida Console", "Segoe UI", "Tahoma", "Times New Roman", "Trebuchet MS", "Verdana" }

plist:Add( xlib.makelabel{ label = "MOTD Mode:", font = "XGUI_Small", muted = true, zpos = 0 } )
plist:Add( xlib.makecombobox{ h = 26, dockmargin = { 0, 2, 0, 6 }, repconvar = "ulx_showmotd", isNumberConvar = true, choices = { "0 - Disabled", "1 - Local File", "2 - MOTD Generator", "3 - URL" }, zpos = 1 } )
plist.txtMotdFile = xlib.maketextbox{ h = 26, repconvar = "ulx_motdfile", zpos = 2 }
plist:Add( plist.txtMotdFile )
plist.txtMotdURL = xlib.maketextbox{ h = 26, repconvar = "ulx_motdurl", zpos = 3 }
plist:Add( plist.txtMotdURL )
plist.lblDescription = xlib.makelabel{ font = "XGUI_Small", muted = true, zpos = 4 }
plist:Add( plist.lblDescription )

local function unitToNumber( value )
	return tonumber( string.gsub( value, "[^%d]", "" ) )
end
local function hexToColor( value )
	value = string.gsub( value, "#", "" )
	return Color( tonumber( "0x" .. value:sub( 1, 2 ) ), tonumber( "0x" .. value:sub( 3, 4 ) ), tonumber( "0x" .. value:sub( 5, 6 ) ) )
end
local function colorToHex( color )
	return string.format( "#%02x%02x%02x", color.r, color.g, color.b )
end

local didPressEnter = false
local selectedPanelTag = nil
local function registerMOTDChangeEventsTextbox( textbox, setting, sendTable )
	textbox.hasChanged = false
	textbox.OnEnter = function() didPressEnter = true end
	textbox.OnLoseFocus = function( self )
		selectedPanelTag = nil
		hook.Call( "OnTextEntryLoseFocus", nil, self )
		if didPressEnter then didPressEnter = false return end
		if self:GetValue() and textbox.hasChanged then
			textbox.hasChanged = false
			if sendTable then
				net.Start( "XGUI.SetMotdData" )
					net.WriteString( setting )
					net.WriteTable( ULib.explode( "\n", self:GetValue() ) )
				net.SendToServer()
			else
				net.Start( "XGUI.UpdateMotdData" )
					net.WriteString( setting )
					net.WriteString( self:GetValue() )
				net.SendToServer()
			end
		end
	end
	textbox:SetUpdateOnType( true )
	textbox.OnValueChange = function() textbox.hasChanged = true end
	textbox.OnGetFocus = function( self )
		hook.Run( "OnTextEntryGetFocus", self )
		selectedPanelTag = setting
	end
	if selectedPanelTag == setting then
		timer.Simple( 0, function() if IsValid( textbox ) then textbox:RequestFocus() end end )
	end
end

local function registerMOTDChangeEventsCombobox( combobox, setting )
	registerMOTDChangeEventsTextbox( combobox.TextEntry, setting )
	combobox.OnSelect = function( self )
		net.Start( "XGUI.UpdateMotdData" )
			net.WriteString( setting )
			net.WriteString( self:GetValue() )
		net.SendToServer()
	end
end

local function registerMOTDChangeEventsSlider( slider, setting )
	registerMOTDChangeEventsTextbox( slider.TextArea, setting )
	local tmpfunc = slider.Slider.SetDragging
	slider.Slider.SetDragging = function( self, bval )
		tmpfunc( self, bval )
		if not bval then
			net.Start( "XGUI.UpdateMotdData" )
				net.WriteString( setting )
				net.WriteString( slider.TextArea:GetValue() )
			net.SendToServer()
		end
	end
	local tmpfunc2 = slider.Scratch.OnMouseReleased
	slider.Scratch.OnMouseReleased = function( self, mousecode )
		tmpfunc2( self, mousecode )
		net.Start( "XGUI.UpdateMotdData" )
			net.WriteString( setting )
			net.WriteString( slider.TextArea:GetValue() )
		net.SendToServer()
	end
end

local function registerMOTDChangeEventsColor( colorpicker, setting )
	colorpicker.OnChange = function( self, color )
		net.Start( "XGUI.UpdateMotdData" )
			net.WriteString( setting )
			net.WriteString( colorToHex( color ) )
		net.SendToServer()
	end
end

local function performMOTDInfoUpdate( data, setting )
	net.Start( "XGUI.SetMotdData" )
		net.WriteString( setting )
		net.WriteTable( data )
	net.SendToServer()
end

plist.generator = xlib.makelistlayout{ w = 255, h = 250, zpos = 6, enablescroll = false }
plist:Add( plist.generator )
plist.generator:SetVisible( false )

plist.generator:Add( xlib.makelabel{ label = "MOTD Generator Title:", font = "XGUI_Small", muted = true, zpos = -2 } )
local txtServerDescription = xlib.maketextbox{ h = 26, zpos = -1 }
plist.generator:Add( txtServerDescription )

plist.generator:Add( xlib.makelabel{ label = "\nMOTD Generator Info", font = "XGUI_BodyBold" } )
local pnlInfo = xlib.makelistlayout{ w = 271, enablescroll = false }
plist.generator:Add( pnlInfo )
plist.generator:Add( xlib.makelabel{} )

local btnAddSection = xlib.makebutton{ h = 28, variant = "primary", label = "+ Add a New Section..." }
btnAddSection.DoClick = function()
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	menu:AddOption( "Text Content", function()
		local info = xgui.data.motdsettings.info
		table.insert( info, { type = "text", title = "About This Server", contents = { "Enter server description here!" } } )
		performMOTDInfoUpdate( info[#info], "info[" .. #info .. "]" )
	end )
	menu:AddOption( "Bulleted List", function()
		local info = xgui.data.motdsettings.info
		table.insert( info, { type = "list", title = "Example List", contents = { "Each newline becomes its own bullet point.", "You can add as many as you need!" } } )
		performMOTDInfoUpdate( info[#info], "info[" .. #info .. "]" )
	end )
	menu:AddOption( "Numbered List", function()
		local info = xgui.data.motdsettings.info
		table.insert( info, { type = "ordered_list", title = "Example Numbered List", contents = { "Each newline becomes its own numbered item.", "You can add as many as you need!" } } )
		performMOTDInfoUpdate( info[#info], "info[" .. #info .. "]" )
	end )
	menu:AddOption( "Installed Addons", function()
		local info = xgui.data.motdsettings.info
		table.insert( info, { type = "mods", title = "Installed Addons" } )
		performMOTDInfoUpdate( info[#info], "info[" .. #info .. "]" )
	end )
	menu:AddOption( "List Users in Group", function()
		local info = xgui.data.motdsettings.info
		table.insert( info, { type = "admins", title = "Our Admins", contents = { "superadmin", "admin" } } )
		performMOTDInfoUpdate( info[#info], "info[" .. #info .. "]" )
	end )
	menu:Open()
end
plist.generator:Add( btnAddSection )

plist.generator:Add( xlib.makelabel{ label = "\nMOTD Generator Fonts", font = "XGUI_BodyBold" } )

local function makeFontBlock( title )
	plist.generator:Add( xlib.makelabel{ label = "\n" .. title, font = "XGUI_SmallBold", muted = true } )
	local p = xlib.makepanel{ h = 88, parent = xgui.null }
	xlib.makelabel{ x = 6, y = 8, label = "Font", font = "XGUI_Small", muted = true, parent = p }
	p.name = xlib.makecombobox{ x = 65, y = 5, w = 190, h = 24, enableinput = true, selectall = true, choices = commonFonts, parent = p }
	p.size = xlib.makeslider{ x = 6, y = 32, w = 250, label = "Size (px)", value = 16, min = 4, max = 72, parent = p }
	xlib.makelabel{ x = 6, y = 62, label = "Weight", font = "XGUI_Small", muted = true, parent = p }
	p.weight = xlib.makecombobox{ x = 65, y = 58, w = 190, h = 24, enableinput = true, selectall = true, choices = fontWeights, parent = p }
	p.PerformLayout = function( self, w, h )
		if w <= 0 then return end
		p.name:SetWide( math.max( 80, w - 72 ) )
		p.size:SetWide( math.max( 120, w - 12 ) )
		p.weight:SetWide( math.max( 80, w - 72 ) )
	end
	plist.generator:Add( p )
	return p
end

local pnlFontServerName = makeFontBlock( "Server Name (Title)" )
local pnlFontSubtitle = makeFontBlock( "Server Description (Subtitle)" )
local pnlFontSection = makeFontBlock( "Section Title" )
local pnlFontRegular = makeFontBlock( "Regular Text" )

plist.generator:Add( xlib.makelabel{ label = "\nMOTD Generator Colors\n", font = "XGUI_BodyBold" } )
plist.generator:Add( xlib.makelabel{ label = "Background Color", font = "XGUI_Small", muted = true } )
local pnlColorBackground = xlib.makecolorpicker{ noalphamodetwo = true }
plist.generator:Add( pnlColorBackground )
plist.generator:Add( xlib.makelabel{ label = "Header Color", font = "XGUI_Small", muted = true } )
local pnlColorHeaderBackground = xlib.makecolorpicker{ noalphamodetwo = true }
plist.generator:Add( pnlColorHeaderBackground )
plist.generator:Add( xlib.makelabel{ label = "Header Text Color", font = "XGUI_Small", muted = true } )
local pnlColorHeader = xlib.makecolorpicker{ noalphamodetwo = true }
plist.generator:Add( pnlColorHeader )
plist.generator:Add( xlib.makelabel{ label = "Section Header Text Color", font = "XGUI_Small", muted = true } )
local pnlColorSection = xlib.makecolorpicker{ noalphamodetwo = true }
plist.generator:Add( pnlColorSection )
plist.generator:Add( xlib.makelabel{ label = "Default Text Color", font = "XGUI_Small", muted = true } )
local pnlColorText = xlib.makecolorpicker{ noalphamodetwo = true }
plist.generator:Add( pnlColorText )

plist.generator:Add( xlib.makelabel{ label = "\nMOTD Generator Borders\n", font = "XGUI_BodyBold" } )
local pnlBorderThickness = xlib.makeslider{ label = "Border Thickness (px)", w = 200, value = 1, min = 0, max = 32 }
plist.generator:Add( pnlBorderThickness )
plist.generator:Add( xlib.makelabel{ label = "Border Color", font = "XGUI_Small", muted = true } )
local pnlBorderColor = xlib.makecolorpicker{ noalphamodetwo = true }
plist.generator:Add( pnlBorderColor )

registerMOTDChangeEventsTextbox( txtServerDescription, "info.description" )
registerMOTDChangeEventsCombobox( pnlFontServerName.name, "style.fonts.server_name.family" )
registerMOTDChangeEventsSlider( pnlFontServerName.size, "style.fonts.server_name.size" )
registerMOTDChangeEventsCombobox( pnlFontServerName.weight, "style.fonts.server_name.weight" )
registerMOTDChangeEventsCombobox( pnlFontSubtitle.name, "style.fonts.subtitle.family" )
registerMOTDChangeEventsSlider( pnlFontSubtitle.size, "style.fonts.subtitle.size" )
registerMOTDChangeEventsCombobox( pnlFontSubtitle.weight, "style.fonts.subtitle.weight" )
registerMOTDChangeEventsCombobox( pnlFontSection.name, "style.fonts.section_title.family" )
registerMOTDChangeEventsSlider( pnlFontSection.size, "style.fonts.section_title.size" )
registerMOTDChangeEventsCombobox( pnlFontSection.weight, "style.fonts.section_title.weight" )
registerMOTDChangeEventsCombobox( pnlFontRegular.name, "style.fonts.regular.family" )
registerMOTDChangeEventsSlider( pnlFontRegular.size, "style.fonts.regular.size" )
registerMOTDChangeEventsCombobox( pnlFontRegular.weight, "style.fonts.regular.weight" )
registerMOTDChangeEventsColor( pnlColorBackground, "style.colors.background_color" )
registerMOTDChangeEventsColor( pnlColorHeaderBackground, "style.colors.header_color" )
registerMOTDChangeEventsColor( pnlColorHeader, "style.colors.header_text_color" )
registerMOTDChangeEventsColor( pnlColorSection, "style.colors.section_text_color" )
registerMOTDChangeEventsColor( pnlColorText, "style.colors.text_color" )
registerMOTDChangeEventsColor( pnlBorderColor, "style.borders.border_color" )
registerMOTDChangeEventsSlider( pnlBorderThickness, "style.borders.border_thickness" )

plist.updateGeneratorSettings = function( data )
	if not data then data = xgui.data.motdsettings end
	if not data or not data.style or not data.info then return end
	if not plist.generator:IsVisible() then return end

	local borders = data.style.borders
	local colors = data.style.colors
	local fonts = data.style.fonts

	txtServerDescription:SetText( data.info.description )
	pnlInfo:Clear()
	for i = 1, #data.info do
		local section = data.info[i]
		local sectionPanel = xlib.makelistlayout{ w = 270, enablescroll = false }

		if section.type == "text" or section.type == "ordered_list" or section.type == "list" then
			local typeNames = { text = "Text Content", ordered_list = "Numbered List", list = "Bulleted List" }
			sectionPanel:Add( xlib.makelabel{ label = "\n" .. i .. ": " .. typeNames[section.type], font = "XGUI_SmallBold", muted = true, zpos = 0 } )
			local sectionTitle = xlib.maketextbox{ h = 24, zpos = 1 }
			registerMOTDChangeEventsTextbox( sectionTitle, "info[" .. i .. "].title" )
			sectionTitle:SetText( section.title )
			sectionPanel:Add( sectionTitle )

			local sectionBody = xlib.maketextbox{ h = 100, multiline = true, zpos = 2 }
			registerMOTDChangeEventsTextbox( sectionBody, "info[" .. i .. "].contents", true )
			sectionBody:SetText( table.concat( section.contents, "\n" ) )
			sectionPanel:Add( sectionBody )
		elseif section.type == "mods" then
			sectionPanel:Add( xlib.makelabel{ label = "\n" .. i .. ": Installed Addons", font = "XGUI_SmallBold", muted = true } )
			local modsTitle = xlib.maketextbox{ h = 24, zpos = 1 }
			registerMOTDChangeEventsTextbox( modsTitle, "info[" .. i .. "].title" )
			modsTitle:SetText( section.title )
			sectionPanel:Add( modsTitle )
		elseif section.type == "admins" then
			sectionPanel:Add( xlib.makelabel{ label = "\n" .. i .. ": List Users in Group", font = "XGUI_SmallBold", muted = true } )
			local adminsTitle = xlib.maketextbox{ h = 24, zpos = 1 }
			registerMOTDChangeEventsTextbox( adminsTitle, "info[" .. i .. "].title" )
			adminsTitle:SetText( section.title )
			sectionPanel:Add( adminsTitle )

			for j = 1, #section.contents do
				local group = section.contents[j]
				local adminPnl = xlib.makepanel{ h = 24, zpos = i + j }
				local adminBtn = xlib.makebutton{ dock = RIGHT, w = 64, h = 22, variant = "danger", label = "Remove", parent = adminPnl }
				xlib.makelabel{ dock = FILL, dockmargin = { 4, 0, 6, 0 }, label = group, parent = adminPnl }
				adminBtn.DoClick = function()
					table.remove( section.contents, j )
					performMOTDInfoUpdate( section.contents, "info[" .. i .. "].contents" )
				end
				sectionPanel:Add( adminPnl )
			end

			local adminAddPnl = xlib.makepanel{ h = 24, w = 270, zpos = 99 }
			local adminBtn = xlib.makebutton{ w = 110, h = 22, label = "Add Group...", parent = adminAddPnl }
			adminBtn.DoClick = function()
				local menu = DermaMenu()
				menu:SetSkin( xgui.settings.skin )
				for j = 1, #xgui.data.groups do
					local group = xgui.data.groups[j]
					if not table.HasValue( section.contents, group ) then
						menu:AddOption( group, function()
							table.insert( section.contents, group )
							performMOTDInfoUpdate( section.contents, "info[" .. i .. "].contents" )
						end )
					end
				end
				menu:Open()
			end
			sectionPanel:Add( adminAddPnl )
		end

		local actionPnl = xlib.makepanel{ h = 26, zpos = 100 }
		local btnRemove = xlib.makebutton{ dock = LEFT, w = 115, h = 24, variant = "danger", label = "Remove Section", parent = actionPnl }
		btnRemove.DoClick = function()
			xlib.confirm(
				"Are you sure you want to remove the section \"" .. section.title .. "\"?",
				"Confirm Section Removal",
				"Remove Section",
				function()
					table.remove( data.info, i )
					performMOTDInfoUpdate( data.info, "info" )
				end,
				"Cancel",
				nil,
				{ danger = true }
			)
		end
		local btnDown = xlib.makebutton{ dock = RIGHT, w = 24, h = 24, icon = "icon16/bullet_arrow_down.png", centericon = true, disabled = ( i == #data.info ), parent = actionPnl }
		btnDown.DoClick = function()
			local tmp = data.info[i + 1]
			data.info[i + 1] = data.info[i]
			data.info[i] = tmp
			performMOTDInfoUpdate( data.info, "info" )
		end
		local btnUp = xlib.makebutton{ dock = RIGHT, w = 24, h = 24, dockmargin = { 0, 0, 4, 0 }, icon = "icon16/bullet_arrow_up.png", centericon = true, disabled = ( i == 1 ), parent = actionPnl }
		btnUp.DoClick = function()
			local tmp = data.info[i - 1]
			data.info[i - 1] = data.info[i]
			data.info[i] = tmp
			performMOTDInfoUpdate( data.info, "info" )
		end
		sectionPanel:Add( actionPnl )
		pnlInfo:Add( sectionPanel )
	end

	pnlFontServerName.name:SetText( fonts.server_name.family )
	pnlFontServerName.size:SetValue( unitToNumber( fonts.server_name.size ) )
	pnlFontServerName.weight:SetText( fonts.server_name.weight )
	pnlFontSubtitle.name:SetText( fonts.subtitle.family )
	pnlFontSubtitle.size:SetValue( unitToNumber( fonts.subtitle.size ) )
	pnlFontSubtitle.weight:SetText( fonts.subtitle.weight )
	pnlFontSection.name:SetText( fonts.section_title.family )
	pnlFontSection.size:SetValue( unitToNumber( fonts.section_title.size ) )
	pnlFontSection.weight:SetText( fonts.section_title.weight )
	pnlFontRegular.name:SetText( fonts.regular.family )
	pnlFontRegular.size:SetValue( unitToNumber( fonts.regular.size ) )
	pnlFontRegular.weight:SetText( fonts.regular.weight )

	pnlColorBackground:SetColor( hexToColor( colors.background_color ) )
	pnlColorHeaderBackground:SetColor( hexToColor( colors.header_color ) )
	pnlColorHeader:SetColor( hexToColor( colors.header_text_color ) )
	pnlColorSection:SetColor( hexToColor( colors.section_text_color ) )
	pnlColorText:SetColor( hexToColor( colors.text_color ) )

	pnlBorderThickness:SetValue( unitToNumber( borders.border_thickness ) )
	pnlBorderColor:SetColor( hexToColor( borders.border_color ) )
end
xgui.hookEvent( "motdsettings", "process", plist.updateGeneratorSettings, "serverUpdateGeneratorSettings" )
plist.updateGeneratorSettings()

plist.btnPreview = xlib.makebutton{ dock = FILL, variant = "primary", label = "Preview MOTD", parent = motdFooter }
plist.btnPreview.DoClick = function() RunConsoleCommand( "ulx", "motd" ) end

function plist.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
	if string.lower( cl_cvar ) == "ulx_showmotd" then
		local previewDisabled = false
		local showMotdFile = false
		local showGenerator = false
		local showURL = false

		if new_val == "0" then
			previewDisabled = true
			plist.lblDescription:SetText( "MOTD is completely disabled.\n" )
		elseif new_val == "1" then
			showMotdFile = true
			plist.lblDescription:SetText( "MOTD is the contents of the given file.\nFile is located in the server's garrysmod root.\n" )
		elseif new_val == "2" then
			showGenerator = true
			plist.lblDescription:SetText( "MOTD is generated using a basic template and the\nsettings below.\n" )
		elseif new_val == "3" then
			showURL = true
			plist.lblDescription:SetText( "MOTD is the given URL.\nYou can use %curmap% and %steamid%\n(eg, server.com/?map=%curmap%&id=%steamid%)\n" )
		end

		plist.btnPreview:SetDisabled( previewDisabled )
		plist.txtMotdFile:SetVisible( showMotdFile )
		plist.generator:SetVisible( showGenerator )
		plist.txtMotdURL:SetVisible( showURL )
		plist.lblDescription:SizeToContents()
		plist.updateGeneratorSettings()
		plist.scroll:InvalidateChildren()
	end
end
hook.Add( "ULibReplicatedCvarChanged", "XGUI_ulx_showMotd", plist.ConVarUpdated )

xlib.checkRepCvarCreated( "ulx_showMotd" )
plist.ConVarUpdated( nil, "ulx_showMotd", nil, nil, GetConVar( "ulx_showMotd" ):GetString() )
xgui.addSubModule( "ULX MOTD", motdpnl, "ulx showmotd", "server" )

-----------------------Player Votemap List-----------------------
xgui.prepareDataType( "votemaps", ulx.votemaps )
local vmpnl = xlib.makepanel{ parent = xgui.null, transparent = true }
vmpnl.xguiResponsive = true

vmpnl.votemapmode = xlib.makecombobox{ dock = BOTTOM, h = 26, dockmargin = { 0, 8, 0, 0 }, repconvar = "ulx_votemapMapmode", isNumberConvar = true, numOffset = 0, choices = { "Include new maps by default", "Exclude new maps by default" }, parent = vmpnl }

local vmCols = xlib.makepanel{ dock = FILL, transparent = true, parent = vmpnl }
local vmLeft = xlib.makepanel{ transparent = true, parent = vmCols }
local vmRight = xlib.makepanel{ transparent = true, parent = vmCols }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Allowed Votemaps", font = "XGUI_SmallBold", muted = true, parent = vmLeft }
vmpnl.remove = xlib.makebutton{ dock = BOTTOM, h = 26, dockmargin = { 0, 6, 0, 0 }, label = "Exclude -->", disabled = true, parent = vmLeft }
vmpnl.votemaps = xlib.makelistview{ dock = FILL, multiselect = true, headerheight = 0, rowheight = 22, parent = vmLeft }
vmpnl.votemaps:AddColumn( "" )

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Excluded Votemaps", font = "XGUI_SmallBold", muted = true, parent = vmRight }
vmpnl.add = xlib.makebutton{ dock = BOTTOM, h = 26, dockmargin = { 0, 6, 0, 0 }, variant = "primary", label = "<-- Allow", disabled = true, parent = vmRight }
vmpnl.remainingmaps = xlib.makelistview{ dock = FILL, multiselect = true, headerheight = 0, rowheight = 22, parent = vmRight }
vmpnl.remainingmaps:AddColumn( "" )

vmCols.PerformLayout = function( self, w, h )
	local half = math.floor( ( w - 8 ) * 0.5 )
	vmLeft:SetPos( 0, 0 )
	vmLeft:SetSize( half, h )
	vmRight:SetPos( half + 8, 0 )
	vmRight:SetSize( w - half - 8, h )
end

vmpnl.votemaps.OnRowSelected = function()
	vmpnl.add:SetDisabled( true )
	vmpnl.remove:SetDisabled( false )
	vmpnl.remainingmaps:ClearSelection()
end
vmpnl.remainingmaps.OnRowSelected = function()
	vmpnl.add:SetDisabled( false )
	vmpnl.remove:SetDisabled( true )
	vmpnl.votemaps:ClearSelection()
end
vmpnl.remove.DoClick = function()
	vmpnl.remove:SetDisabled( true )
	local temp = {}
	for _, v in ipairs( vmpnl.votemaps:GetSelected() ) do table.insert( temp, v:GetColumnText( 1 ) ) end
	net.Start( "XGUI.RemoveVotemaps" )
		net.WriteTable( temp )
	net.SendToServer()
end
vmpnl.add.DoClick = function()
	vmpnl.add:SetDisabled( true )
	local temp = {}
	for _, v in ipairs( vmpnl.remainingmaps:GetSelected() ) do table.insert( temp, v:GetColumnText( 1 ) ) end
	net.Start( "XGUI.AddVotemaps" )
		net.WriteTable( temp )
	net.SendToServer()
end
vmpnl.updateList = function()
	if #ulx.maps ~= 0 then
		vmpnl.votemaps:Clear()
		vmpnl.remainingmaps:Clear()
		vmpnl.add:SetDisabled( true )
		vmpnl.remove:SetDisabled( true )
		for _, v in ipairs( ulx.maps ) do
			if table.HasValue( ulx.votemaps, v ) then
				vmpnl.votemaps:AddLine( v )
			else
				vmpnl.remainingmaps:AddLine( v )
			end
		end
	end
end
vmpnl.updateList()
xgui.hookEvent( "votemaps", "process", vmpnl.updateList, "serverUpdateVotemapList" )
xgui.addSubModule( "ULX Player Votemap List", vmpnl, nil, "server" )

---------------------Player Votemap Settings---------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makecheckbox{ label = "Enable Player Votemaps", repconvar = "ulx_votemapEnabled", dockmargin = { 0, 0, 0, 8 } } )
plist:Add( xlib.makelabel{ label = "Time (min) before a user can vote for a map", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 300, repconvar = "ulx_votemapMintime" } )
plist:Add( xlib.makelabel{ label = "\nTime (min) until a user can change their vote", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 60, decimal = 1, repconvar = "ulx_votemapWaittime" } )
plist:Add( xlib.makelabel{ label = "\nRatio of votes needed to accept mapchange", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 1, decimal = 2, repconvar = "ulx_votemapSuccessratio" } )
plist:Add( xlib.makelabel{ label = "\nMinimum votes for a successful mapchange", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 10, repconvar = "ulx_votemapMinvotes" } )
plist:Add( xlib.makelabel{ label = "\nTime (sec) for an admin to veto a mapchange", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 300, repconvar = "ulx_votemapVetotime" } )
xgui.addSubModule( "ULX Player Votemap Settings", plist, nil, "server" )

-------------------------Reserved Slots--------------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makecombobox{ h = 26, dockmargin = { 0, 0, 0, 8 }, repconvar = "ulx_rslotsMode", isNumberConvar = true, choices = { "0 - Reserved slots disabled", "1 - Admins fill slots", "2 - Admins don't fill slots", "3 - Admins kick newest player" } } )
plist:Add( xlib.makeslider{ label = "Reserved Slots", min = 0, max = game.MaxPlayers(), repconvar = "ulx_rslots" } )
plist:Add( xlib.makecheckbox{ label = "Reserved Slots Visible", repconvar = "ulx_rslotsVisible", dockmargin = { 0, 8, 0, 8 } } )
plist:Add( xlib.makelabel{ wrap = true, font = "XGUI_Small", muted = true, label = "Reserved slots mode info:\n1 - Set a certain number of slots reserved for admins-- As admins join, they will fill up these slots.\n2 - Same as #1, but admins will not fill the slots-- they'll be freed when players leave.\n3 - Always keep 1 slot open for admins, and, if full, kick the user with the shortest connection time when an admin joins, thus keeping 1 slot open.\n\nReserved Slots Visible:\nWhen enabled, if there are no regular player slots available in your server, it will appear that the server is full. Admins can connect via console using 'connect <ip>'." } )
xgui.addSubModule( "ULX Reserved Slots", plist, nil, "server" )

------------------------Votekick/Voteban-------------------------
local plist = xlib.makelistlayout{ w = 275, h = 322, parent = xgui.null, enablescroll = true }
plist:Add( xlib.makelabel{ label = "Votekick Settings", font = "XGUI_BodyBold" } )
plist:Add( xlib.makelabel{ label = "Ratio of votes needed to accept votekick", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 1, decimal = 2, repconvar = "ulx_votekickSuccessratio" } )
plist:Add( xlib.makelabel{ label = "Minimum votes required for a successful votekick", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 10, repconvar = "ulx_votekickMinvotes" } )
plist:Add( xlib.makelabel{ label = "\nVoteban Settings", font = "XGUI_BodyBold" } )
plist:Add( xlib.makelabel{ label = "Ratio of votes needed to accept voteban", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 1, decimal = 2, repconvar = "ulx_votebanSuccessratio" } )
plist:Add( xlib.makelabel{ label = "Minimum votes required for a successful voteban", font = "XGUI_Small", muted = true } )
plist:Add( xlib.makeslider{ label = "<--->", min = 0, max = 10, repconvar = "ulx_votebanMinvotes" } )
xgui.addSubModule( "ULX Votekick/Voteban", plist, nil, "server" )
