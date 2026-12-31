--Groups/Players module V3 for ULX GUI -- Modern Responsive Layout
--Manages groups and players within groups, teams, and permissions/restrictions

xgui.prepareDataType( "groups" )
xgui.prepareDataType( "users" )
xgui.prepareDataType( "teams" )
xgui.prepareDataType( "accesses" )
xgui.prepareDataType( "playermodels" )
xgui.prepareDataType( "tempgroups" )

local groups = xlib.makepanel{ parent = xgui.null, transparent = true }
groups.xguiResponsive = true
groups.lastOpenGroup = nil

---------------------------------
-- Top Bar: Group Picker & View Switcher
---------------------------------
local topBar = xlib.makepanel{ dock = TOP, h = 46, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 10, 8, 10, 8 }, card = true, parent = groups }

xlib.makelabel{ dock = LEFT, dockmargin = { 0, 4, 8, 0 }, label = "Group:", font = "XGUI_BodyBold", parent = topBar }
groups.list = xlib.makecombobox{ dock = LEFT, w = 200, h = 28, parent = topBar }

local btnManageGroups = xlib.makebutton{ dock = RIGHT, w = 120, h = 28, dockmargin = { 6, 0, 0, 0 }, label = "Manage Groups", parent = topBar }
groups.teambutton = xlib.makebutton{ dock = RIGHT, w = 115, h = 28, dockmargin = { 6, 0, 0, 0 }, label = "Manage Teams", disabled = not ulx.uteamEnabled(), parent = topBar }
local btnTempGroups = xlib.makebutton{ dock = RIGHT, w = 115, h = 28, dockmargin = { 6, 0, 0, 0 }, label = "Temp Groups", parent = topBar }
groups.accessbutton = xlib.makebutton{ dock = RIGHT, w = 125, h = 28, dockmargin = { 6, 0, 0, 0 }, variant = "primary", label = "Users & Access", parent = topBar }

topBar.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local compact = w < 720
	groups.list:SetWide( compact and 125 or 190 )
	btnManageGroups:SetWide( compact and 92 or 120 )
	groups.teambutton:SetWide( compact and 88 or 115 )
	btnTempGroups:SetWide( compact and 86 or 115 )
	groups.accessbutton:SetWide( compact and 96 or 125 )
end

---------------------------------
-- Main View Host
---------------------------------
local viewHost = xlib.makepanel{ dock = FILL, transparent = true, parent = groups }
groups.clippanela = viewHost

local viewMain = xlib.makepanel{ dock = FILL, transparent = true, visible = false, parent = viewHost }
local viewGroups = xlib.makepanel{ dock = FILL, transparent = true, visible = false, parent = viewHost }
local viewTeams = xlib.makepanel{ dock = FILL, transparent = true, visible = false, parent = viewHost }
local viewTempGroups = xlib.makepanel{ dock = FILL, transparent = true, visible = false, parent = viewHost }

local emptyHint = xlib.makepanel{ dock = FILL, card = true, parent = viewHost }
xlib.makelabel{ dock = FILL, label = "Select a group above to manage its users and permissions, or use the buttons above to manage groups, teams, or temporary users.", font = "XGUI_Body", muted = true, align = 5, parent = emptyHint }

local currentMode = "none"
local function setViewMode( mode )
	currentMode = mode
	emptyHint:SetVisible( mode == "none" )
	viewMain:SetVisible( mode == "main" )
	viewGroups:SetVisible( mode == "groups" )
	viewTeams:SetVisible( mode == "teams" )
	viewTempGroups:SetVisible( mode == "tempgroups" )

	groups.accessbutton.variant = ( mode == "main" ) and "primary" or nil
	groups.teambutton.variant = ( mode == "teams" ) and "primary" or nil
	btnTempGroups.variant = ( mode == "tempgroups" ) and "primary" or nil
	btnManageGroups.variant = ( mode == "groups" ) and "primary" or nil

	if mode == "tempgroups" and groups.populateTempGroups then
		groups.populateTempGroups()
	end
end

btnManageGroups.DoClick = function()
	groups.lastOpenGroup = nil
	groups.list:SetText( "Manage Groups..." )
	setViewMode( "groups" )
end

groups.teambutton.DoClick = function()
	if currentMode == "teams" then
		if groups.lastOpenGroup then setViewMode( "main" ) else setViewMode( "none" ) end
	else
		setViewMode( "teams" )
	end
end

btnTempGroups.DoClick = function()
	if currentMode == "tempgroups" then
		if groups.lastOpenGroup then setViewMode( "main" ) else setViewMode( "none" ) end
	else
		setViewMode( "tempgroups" )
	end
end

groups.accessbutton.DoClick = function()
	if groups.lastOpenGroup then
		setViewMode( "main" )
	elseif xgui.data.groups and xgui.data.groups[1] then
		groups.list:ChooseOptionID( 1 )
	end
end

function groups.list:populate()
	local prev_sel = self:GetValue()
	if prev_sel == "" then prev_sel = "Select a group..." end
	self:Clear()
	for _, v in ipairs( xgui.data.groups ) do
		self:AddChoice( v )
	end
	self:AddChoice( "--*" )
	self:AddChoice( "Manage Groups..." )
	self:SetText( groups.lastOpenGroup or prev_sel )
	if groups.lastOpenGroup then
		if not ULib.ucl.groups[groups.lastOpenGroup] then
			groups.lastOpenGroup = nil
			self:SetText( "Select a group..." )
			setViewMode( "none" )
		end
	end
end

groups.list.OnSelect = function( self, index, value, data )
	if value ~= "Manage Groups..." then
		groups.lastOpenGroup = value
		groups.getGroupData( value )
		setViewMode( "main" )
	else
		groups.lastOpenGroup = nil
		setViewMode( "groups" )
	end
end

-----------------------------------
-- View 1: Users (Left) + Permissions (Center) + Restrictions (Right)
-----------------------------------
-- Left Card: Users & Team Assignment
groups.pnlG1 = xlib.makepanel{ dock = LEFT, w = 215, dockmargin = { 0, 0, 10, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = viewMain }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Users in Group", font = "XGUI_Header", parent = groups.pnlG1 }

local userFilter = ""
groups.userSearch = xlib.makesearchbox{
	dock = TOP,
	h = 28,
	dockmargin = { 0, 0, 0, 6 },
	placeholder = "Filter users...",
	parent = groups.pnlG1,
	onSearch = function( val )
		userFilter = string.lower( string.Trim( val or "" ) )
		groups.refreshPlayerList()
	end
}

local teamFooter = xlib.makepanel{ dock = BOTTOM, h = 56, dockmargin = { 0, 8, 0, 0 }, transparent = true, parent = groups.pnlG1 }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Assigned Team:", font = "XGUI_SmallBold", muted = true, parent = teamFooter }
groups.teams = xlib.makecombobox{ dock = TOP, h = 26, disabled = not ulx.uteamEnabled(), parent = teamFooter }
groups.teams.OnSelect = function( self, index, value, data )
	if value == "<None>" then value = "" end
	RunConsoleCommand( "xgui", "changeGroupTeam", groups.list:GetValue(), value )
end

local userBtns = xlib.makepanel{ dock = BOTTOM, h = 28, dockmargin = { 0, 6, 0, 0 }, transparent = true, parent = groups.pnlG1 }
groups.aplayer = xlib.makebutton{ dock = LEFT, w = 94, h = 28, variant = "primary", label = "Add...", parent = userBtns }
groups.cplayer = xlib.makebutton{ dock = RIGHT, w = 94, h = 28, label = "Change...", disabled = true, parent = userBtns }

groups.players = xlib.makelistview{ dock = FILL, rowheight = 24, headerheight = 24, parent = groups.pnlG1 }
groups.players:AddColumn( "Name" )
groups.players.OnRowSelected = function( self, LineID, Line )
	groups.cplayer:SetDisabled( false )
end
groups.players.OnRowRightClick = function( self, LineID, line )
	if not IsValid( line ) then return end
	local name = line:GetColumnText( 1 )
	local ID = line:GetColumnText( 2 )
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	local sub, subOpt = menu:AddSubMenu( "Move to Group" )
	subOpt:SetIcon( "icon16/group_go.png" )
	for _, v in pairs( xgui.data.groups ) do
		if v ~= "user" and v ~= groups.list:GetValue() then
			sub:AddOption( v, function() groups.changeUserGroup( ID, v ) end )
		end
	end
	menu:AddOption( "Remove User from Group", function()
		groups.changeUserGroup( ID, "user" )
	end ):SetIcon( "icon16/user_delete.png" )
	local tempEntry = xgui.data.tempgroups and xgui.data.tempgroups[ string.upper( ID or "" ) ]
	if tempEntry then
		menu:AddSpacer()
		menu:AddOption( "Edit Temp Group Duration...", function()
			groups.openTempGroupDialog( ID, tempEntry.temp_group, true )
		end ):SetIcon( "icon16/clock_edit.png" )
		menu:AddOption( "Make Group Permanent", function()
			RunConsoleCommand( "xgui", "tempgroup_makeperm", ID )
		end ):SetIcon( "icon16/accept.png" )
		menu:AddOption( "Revert Temp Group Now", function()
			RunConsoleCommand( "xgui", "tempgroup_revert", ID )
		end ):SetIcon( "icon16/arrow_undo.png" )
	end
	if xgui.addPlayerContextMenu then
		menu:AddSpacer()
		xgui.addPlayerContextMenu( menu, name, ID )
	end
	menu:Open()
end

groups.aplayer.DoClick = function()
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	for _, v in ipairs( player.GetAll() ) do
		if v:GetUserGroup() ~= groups.list:GetValue() then
			menu:AddOption( v:Nick() .. "  |  " .. v:GetUserGroup(), function() groups.changeUserGroup( v:SteamID(), groups.list:GetValue() ) end )
		end
	end
	menu:AddSpacer()
	for ID, v in pairs( xgui.data.users ) do
		if v.group ~= groups.list:GetValue() and not groups.isOnline( ID ) then
			menu:AddOption( ( v.name or ID ) .. "  |  " .. ( v.group or "<none?>" ), function() groups.changeUserGroup( ID, groups.list:GetValue() ) end )
		end
	end
	menu:AddSpacer()
	menu:AddOption( "Add by SteamID...", function() groups.addBySteamID( groups.list:GetValue() ) end )
	menu:AddOption( "Add Temporary User...", function() groups.openTempGroupDialog( nil, groups.list:GetValue(), false ) end ):SetIcon( "icon16/clock_add.png" )
	menu:Open()
end

groups.cplayer.DoClick = function()
	if groups.players:GetSelectedLine() then
		local ID = groups.players:GetSelected()[1]:GetColumnText( 2 )
		local menu = DermaMenu()
		menu:SetSkin( xgui.settings.skin )
		for _, v in pairs( xgui.data.groups ) do
			if v ~= "user" and v ~= groups.list:GetValue() then
				menu:AddOption( v, function() groups.changeUserGroup( ID, v ) end )
			end
		end
		menu:AddSpacer()
		menu:AddOption( "Remove User", function() groups.changeUserGroup( ID, "user" ) end )
		menu:Open()
	end
end

function groups.addBySteamID( group )
	local frame = xlib.makeframe{ label = "Add ID to group " .. group, w = 280, h = 92, skin = xgui.settings.skin }
	xlib.maketextbox{ x = 12, y = 44, w = 256, h = 28, parent = frame, selectall = true, placeholder = "STEAM_0:0:123456", text = "Enter STEAMID..." }.OnEnter = function( self )
		if ULib.isValidSteamID( self:GetValue() ) then
			RunConsoleCommand( "ulx", "adduserid", self:GetValue(), group )
			frame:Remove()
		else
			xlib.notice( "Invalid SteamID!", "XGUI Notice" )
		end
	end
end

function groups.changeUserGroup( ID, group )
	if ID == "NULL" then ID = "BOT" end
	if group == "user" then
		RunConsoleCommand( "ulx", "removeuserid", ID )
	else
		RunConsoleCommand( "ulx", "adduserid", ID, group )
	end
end

function groups.isOnline( steamID )
	for _, v in ipairs( player.GetAll() ) do
		if v:SteamID() == steamID then return true end
	end
	return false
end

-- Right Card: Argument Restrictions (pnlG5)
groups.pnlG5 = xlib.makepanel{ dock = RIGHT, w = 255, dockmargin = { 10, 0, 0, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = viewMain }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Argument Restrictions", font = "XGUI_Header", parent = groups.pnlG5 }
groups.rEmptyHint = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Click a command permission to edit argument restrictions.", font = "XGUI_Small", muted = true, wrap = true, parent = groups.pnlG5 }
groups.rArgList = xlib.makelistlayout{ dock = FILL, parent = groups.pnlG5 }

function groups.pnlG5:Open( cmd, accessStr )
	groups.rEmptyHint:SetText( "Restrictions for: " .. cmd )
	groups.rEmptyHint:SizeToContents()
	groups.populateRestrictionArgs( cmd, accessStr )
end
function groups.pnlG5:Close()
	groups.rArgList:Clear()
	groups.rEmptyHint:SetText( "Click a command permission to edit argument restrictions." )
	groups.rEmptyHint:SizeToContents()
end

-- Center Card: Permissions (pnlG4)
groups.pnlG4 = xlib.makepanel{ dock = FILL, dockpadding = { 10, 10, 10, 10 }, card = true, parent = viewMain }

viewMain.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.27 ), 150, 230 )
	local rw = math.Clamp( math.floor( w * 0.31 ), 175, 280 )
	if groups.pnlG1:GetWide() ~= lw then groups.pnlG1:SetWide( lw ) end
	if groups.pnlG5:GetWide() ~= rw then groups.pnlG5:SetWide( rw ) end
end

local userBtns = groups.aplayer:GetParent()
if IsValid( userBtns ) then
	userBtns.PerformLayout = function( self, w, h )
		if w <= 0 then return end
		local half = math.floor( ( w - 4 ) * 0.5 )
		groups.aplayer:SetWide( half )
		groups.cplayer:SetWide( w - half - 4 )
	end
end
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Permissions & Access", font = "XGUI_Header", parent = groups.pnlG4 }

local accessFilter = ""
groups.accessSearch = xlib.makesearchbox{
	dock = TOP,
	h = 28,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Filter permissions (Ctrl+F)...",
	parent = groups.pnlG4,
	onSearch = function( val )
		accessFilter = string.lower( string.Trim( val or "" ) )
		groups.updateAccessPanel()
	end
}
groups.xguiSearchBox = groups.accessSearch

groups.accesses = xlib.makelistlayout{ dock = FILL, padding = 2, spacing = 4, parent = groups.pnlG4 }

groups.access_cats = {}
groups.access_lines = {}
function groups.populateAccesses()
	local th = xgui.theme.get()
	if ULib.ucl.groups[groups.list:GetValue()] then
		local group = groups.list:GetValue()
		for access, line in pairs( groups.access_lines ) do
			if IsValid( line ) and IsValid( line.Columns[1] ) and IsValid( line.Columns[2] ) then
				local foundAccess, fromGroup, restrictionString = groups.groupHasAccess( group, access )
				if foundAccess then
					line.Columns[2]:SetDisabled( false )
				else
					foundAccess, fromGroup, restrictionString = groups.checkInheritedAccess( ULib.ucl.groups[group].inherit_from, access )
					line.Columns[2]:SetDisabled( foundAccess )
				end
				local isRestricted = foundAccess and ( restrictionString ~= "" and restrictionString ~= "*" )
				line.Columns[1]._xguiCustomColor = isRestricted
				line.Columns[1]:SetColor( isRestricted and th.accent or th.text )
				line.Columns[1]:SetAlpha( foundAccess and 255 or 130 )
				line.Columns[2]:SetValue( foundAccess )
				line:SetColumnText( 3, restrictionString )
				line:SetColumnText( 4, fromGroup )
				if groups.selcmd == line:GetColumnText( 1 ) then
					if ( groups.access_lines[groups.selcmd].Columns[2].disabled or fromGroup ) or line:GetColumnText( 3 ) ~= restrictionString then
						groups.populateRestrictionArgs( line:GetColumnText( 1 ), restrictionString )
					end
				end
			end
		end
	end
end

function groups.groupHasAccess( group, access )
	for k, v in pairs( ULib.ucl.groups[group].allow ) do
		if v == access then
			return true, group, ""
		elseif k == access then
			return true, group, v
		end
	end
	return false, ""
end

function groups.checkInheritedAccess( group, access )
	if ULib.ucl.groups[group] then
		local foundAccess, fromGroup, restrictionString = groups.groupHasAccess( group, access )
		if foundAccess then
			return foundAccess, group, restrictionString
		else
			return groups.checkInheritedAccess( ULib.ucl.groups[group].inherit_from, access )
		end
	else
		return false, "", ""
	end
end

---------------------------------------
-- View 2: Group Management (pnlG2)
---------------------------------------
local gmLeft = xlib.makepanel{ dock = LEFT, w = 240, dockmargin = { 0, 0, 12, 0 }, dockpadding = { 12, 12, 12, 12 }, card = true, parent = viewGroups }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "All Groups", font = "XGUI_Header", parent = gmLeft }

groups.gdelete = xlib.makebutton{ dock = BOTTOM, h = 30, dockmargin = { 0, 8, 0, 0 }, variant = "danger", label = "Delete Group", disabled = true, parent = gmLeft }
groups.glist = xlib.makelistview{ dock = FILL, headerheight = 0, rowheight = 26, parent = gmLeft }
groups.glist:AddColumn( "Groups" )

local gmRight = xlib.makepanel{ dock = FILL, dockpadding = { 16, 14, 16, 14 }, card = true, parent = viewGroups }
groups.pnlG2 = viewGroups
viewGroups.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.34 ), 155, 255 )
	if gmLeft:GetWide() ~= lw then gmLeft:SetWide( lw ) end
end
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 14 }, label = "Create or Edit Group", font = "XGUI_Header", parent = gmRight }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Group Name:", font = "XGUI_SmallBold", muted = true, parent = gmRight }
groups.gname = xlib.maketextbox{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 12 }, text = "new_group", selectall = true, parent = gmRight }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Inherits From:", font = "XGUI_SmallBold", muted = true, parent = gmRight }
groups.ginherit = xlib.makecombobox{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 12 }, text = "user", parent = gmRight }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Can Target:", font = "XGUI_SmallBold", muted = true, parent = gmRight }
groups.gcantarget = xlib.maketextbox{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 18 }, text = "", placeholder = "* (everyone) or !%superadmin", selectall = true, parent = gmRight }

local gmBtnRow = xlib.makepanel{ dock = TOP, h = 32, transparent = true, parent = gmRight }
groups.gupdate = xlib.makebutton{ dock = LEFT, w = 140, h = 32, dockmargin = { 0, 0, 8, 0 }, variant = "primary", disabled = true, label = "Update Group", parent = gmBtnRow }
groups.newgroup = xlib.makebutton{ dock = LEFT, w = 140, h = 32, label = "Create New...", parent = gmBtnRow }

groups.glist.populate = function( self )
	local previous_group = nil
	local prev_inherit = groups.ginherit:GetValue()
	if groups.glist:GetSelectedLine() then previous_group = groups.glist:GetSelected()[1]:GetColumnText( 1 ) end
	self:Clear()
	groups.ginherit:Clear()
	groups.ginherit:SetText( prev_inherit )
	for _, v in ipairs( xgui.data.groups ) do
		local l = self:AddLine( v )
		groups.ginherit:AddChoice( v )
		if v == previous_group then
			previous_group = true
			self:SelectItem( l )
		end
	end
	if previous_group and previous_group ~= true then
		groups.gname:SetText( "new_group" )
		groups.ginherit:SetText( "user" )
		groups.gcantarget:SetText( "" )
		groups.glist:ClearSelection()
		groups.gdelete:SetDisabled( true )
		groups.gupdate:SetDisabled( true )
		groups.newgroup:SetDisabled( false )
		groups.gname:SetDisabled( false )
		groups.ginherit:SetDisabled( false )
	end
end

groups.glist.OnRowSelected = function( self, LineID, Line )
	local group = Line:GetColumnText( 1 )
	groups.gname:SetText( group )
	groups.ginherit:SetText( ULib.ucl.groups[group].inherit_from or "user" )
	groups.gcantarget:SetText( ULib.ucl.groups[group].can_target or "*" )
	groups.gupdate:SetDisabled( false )

	local isGroupUser = ( group == "user" )
	groups.gdelete:SetDisabled( isGroupUser )
	groups.ginherit:SetDisabled( isGroupUser )
	groups.newgroup:SetDisabled( isGroupUser )
	groups.gname:SetDisabled( isGroupUser )
end

groups.newgroup.DoClick = function()
	if not ULib.ucl.groups[groups.gname:GetValue()] then
		RunConsoleCommand( "ulx", "addgroup", groups.gname:GetValue(), groups.ginherit:GetValue() )
		if groups.gcantarget:GetValue() ~= "" and groups.gcantarget:GetValue() ~= "*" then
			ULib.queueFunctionCall( RunConsoleCommand, "ulx", "setgroupcantarget", groups.gname:GetValue(), groups.gcantarget:GetValue() )
		end
	else
		xlib.notice( "A group with that name already exists!", "XGUI Notice" )
	end
end

groups.gupdate.DoClick = function( self )
	local groupname = groups.glist:GetSelected()[1]:GetColumnText( 1 )
	local oldinheritance = ULib.ucl.groups[groupname].inherit_from
	local newinheritance = groups.ginherit:GetValue()
	local cantarget = ULib.ucl.groups[groupname].can_target

	if newinheritance == "user" then newinheritance = nil end
	if not cantarget then cantarget = "*" end

	if groups.gname:GetValue() ~= groupname then
		if groupname == "superadmin" or groupname == "admin" then
			xlib.confirm(
				"Renaming the " .. groupname .. " group is generally a bad idea, and it could break some plugins. Are you sure?",
				"Rename Group Warning",
				"Rename to " .. groups.gname:GetValue(),
				function()
					RunConsoleCommand( "ulx", "renamegroup", groupname, groups.gname:GetValue() )
					groupname = groups.gname:GetValue()
				end,
				"Cancel",
				nil,
				{ danger = true }
			)
		else
			if not ULib.ucl.groups[groups.gname:GetValue()] then
				RunConsoleCommand( "ulx", "renamegroup", groupname, groups.gname:GetValue() )
				groupname = groups.gname:GetValue()
			else
				xlib.notice( "A group with that name already exists!", "XGUI Notice" )
			end
		end
	end

	if newinheritance ~= oldinheritance then
		ULib.queueFunctionCall( RunConsoleCommand, "xgui", "setinheritance", groupname, newinheritance or ULib.ACCESS_ALL )
	end

	if cantarget ~= groups.gcantarget:GetValue() then
		ULib.queueFunctionCall( RunConsoleCommand, "ulx", "setgroupcantarget", groupname, groups.gcantarget:GetValue() )
	end
end

groups.gdelete.DoClick = function()
	local group = groups.gname:GetValue()
	if group == "superadmin" or group == "admin" then
		xlib.confirm(
			"Removing the " .. group .. " group is generally a bad idea, and it could break some plugins. Are you sure?",
			"Delete Group Warning",
			"Remove Group",
			function() RunConsoleCommand( "ulx", "removegroup", group ) end,
			"Cancel",
			nil,
			{ danger = true }
		)
	else
		xlib.confirm(
			"Are you sure you would like to remove the \"" .. group .. "\" group?",
			"Confirm Group Removal",
			"Remove Group",
			function() RunConsoleCommand( "ulx", "removegroup", group ) end,
			"Cancel",
			nil,
			{ danger = true }
		)
	end
end

---------------------------------------
-- View 3: Teams Management (pnlG3)
---------------------------------------
groups.pnlG3 = viewTeams
local tmLeft = xlib.makepanel{ dock = LEFT, w = 210, dockmargin = { 0, 0, 10, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = viewTeams }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Teams", font = "XGUI_Header", parent = tmLeft }

local tmBtnBar = xlib.makepanel{ dock = BOTTOM, h = 58, dockmargin = { 0, 6, 0, 0 }, transparent = true, parent = tmLeft }
local tmRow1 = xlib.makepanel{ dock = TOP, h = 26, dockmargin = { 0, 0, 0, 4 }, transparent = true, parent = tmBtnBar }
local tmRow2 = xlib.makepanel{ dock = TOP, h = 26, transparent = true, parent = tmBtnBar }

local function checkNewTeamExists( name, number )
	for _, v in ipairs( xgui.data.teams ) do
		if v.name == name .. number then
			name, number = checkNewTeamExists( name, number == "" and 1 or number + 1 )
			break
		end
	end
	return name, number
end

xlib.makebutton{ dock = FILL, dockmargin = { 0, 0, 4, 0 }, variant = "primary", label = "Create New", parent = tmRow1 }.DoClick = function()
	local teamname, number = checkNewTeamExists( "New_Team", "" )
	RunConsoleCommand( "xgui", "createTeam", teamname .. number, 255, 255, 255 )
end
groups.upbtn = xlib.makebutton{ dock = RIGHT, w = 28, icon = "icon16/bullet_arrow_up.png", centericon = true, disabled = true, parent = tmRow1 }
groups.upbtn.DoClick = function( self )
	self:SetDisabled( true )
	local lineID = groups.teamlist:GetSelectedLine()
	RunConsoleCommand( "xgui", "updateTeamValue", groups.teamlist.Lines[lineID]:GetColumnText( 1 ), "order", lineID - 1 )
	RunConsoleCommand( "xgui", "updateTeamValue", groups.teamlist.Lines[lineID - 1]:GetColumnText( 1 ), "order", lineID, "true" )
end

groups.teamdelete = xlib.makebutton{ dock = FILL, dockmargin = { 0, 0, 4, 0 }, variant = "danger", label = "Delete", disabled = true, parent = tmRow2 }
groups.teamdelete.DoClick = function()
	local team = groups.teamlist:GetSelected()[1]:GetColumnText( 1 )
	xlib.confirm(
		"Are you sure you would like to remove the \"" .. team .. "\" team?",
		"Confirm Team Removal",
		"Remove Team",
		function() RunConsoleCommand( "xgui", "removeTeam", team ) end,
		"Cancel",
		nil,
		{ danger = true }
	)
end
groups.downbtn = xlib.makebutton{ dock = RIGHT, w = 28, icon = "icon16/bullet_arrow_down.png", centericon = true, disabled = true, parent = tmRow2 }
groups.downbtn.DoClick = function( self )
	self:SetDisabled( true )
	local lineID = groups.teamlist:GetSelectedLine()
	RunConsoleCommand( "xgui", "updateTeamValue", groups.teamlist.Lines[lineID]:GetColumnText( 1 ), "order", lineID + 1 )
	RunConsoleCommand( "xgui", "updateTeamValue", groups.teamlist.Lines[lineID + 1]:GetColumnText( 1 ), "order", lineID, "true" )
end

groups.teamlist = xlib.makelistview{ dock = FILL, headerheight = 0, rowheight = 24, parent = tmLeft }
groups.teamlist:AddColumn( "Teams" )

local tmMid = xlib.makepanel{ dock = LEFT, w = 250, dockmargin = { 0, 0, 10, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = viewTeams }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Modifiers", font = "XGUI_Header", parent = tmMid }

local tmModBtns = xlib.makepanel{ dock = BOTTOM, h = 28, dockmargin = { 0, 6, 0, 0 }, transparent = true, parent = tmMid }
groups.teammodadd = xlib.makebutton{ dock = LEFT, w = 110, h = 28, label = "Add...", disabled = true, parent = tmModBtns }
groups.teammodremove = xlib.makebutton{ dock = RIGHT, w = 110, h = 28, label = "Remove", disabled = true, parent = tmModBtns }

groups.teammodifiers = xlib.makelistview{ dock = FILL, rowheight = 24, headerheight = 24, parent = tmMid }
groups.teammodifiers:AddColumn( "Modifier" ).DoClick = function() end
groups.teammodifiers:AddColumn( "Value" ).DoClick = function() end

local tmRight = xlib.makepanel{ dock = FILL, dockpadding = { 12, 10, 12, 10 }, card = true, parent = viewTeams }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Edit Modifier", font = "XGUI_Header", parent = tmRight }
groups.teammodspace = xlib.makelistlayout{ dock = FILL, padding = 2, parent = tmRight, enablescroll = true }

viewTeams.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.27 ), 140, 220 )
	local mw = math.Clamp( math.floor( w * 0.33 ), 165, 260 )
	if tmLeft:GetWide() ~= lw then tmLeft:SetWide( lw ) end
	if tmMid:GetWide() ~= mw then tmMid:SetWide( mw ) end
end

groups.teamlist.OnRowSelected = function( self, LineID, Line )
	local team = Line:GetColumnText( 1 )
	groups.teamdelete:SetDisabled( false )
	groups.upbtn:SetDisabled( LineID == 1 )
	groups.downbtn:SetDisabled( LineID == #self.Lines )
	groups.teammodadd:SetDisabled( false )

	local lastmod = groups.teammodifiers:GetSelectedLine() and groups.teammodifiers:GetSelected()[1]:GetColumnText( 1 )
	groups.teammodifiers:Clear()
	for _, chteam in pairs( xgui.data.teams ) do
		if chteam.name == team then
			for k, v in pairs( chteam ) do
				if k ~= "index" and k ~= "order" and k ~= "groups" then
					local value = v
					if k == "color" then
						value = v.r .. " " .. v.g .. " " .. v.b
					end
					local l = groups.teammodifiers:AddLine( k, value, type( value ) )
					if k == lastmod then
						groups.teammodifiers:SelectItem( l )
						lastmod = true
					end
				end
			end
			break
		end
	end
	groups.teammodifiers:SortByColumn( 1, false )
	if not groups.teammodifiers:GetSelectedLine() then
		groups.teammodspace:Clear()
	end
end

groups.teammodifiers.OnRowSelected = function( self, LineID, Line )
	groups.teammodremove:SetDisabled( Line:GetColumnText( 1 ) == "name" or Line:GetColumnText( 1 ) == "color" )
	groups.teammodspace:Clear()
	local applybtn = xlib.makebutton{ h = 30, variant = "primary", label = "Apply", parent = groups.teammodspace }
	applybtn:DockMargin( 0, 8, 0, 0 )
	if Line:GetColumnText( 3 ) ~= "number" then
		if Line:GetColumnText( 1 ) == "name" then
			groups.teamctrl = xlib.maketextbox{ h = 28, selectall = true, text = Line:GetColumnText( 2 ), parent = groups.teammodspace }
			groups.teamctrl.OnEnter = function() applybtn.DoClick() end
			groups.teammodspace:Add( groups.teamctrl )
		elseif Line:GetColumnText( 1 ) == "color" then
			groups.teamctrl = xlib.makecolorpicker{ parent = groups.teammodspace }
			local tempcolor = string.Explode( " ", Line:GetColumnText( 2 ) )
			groups.teamctrl:SetColor( Color( tempcolor[1], tempcolor[2], tempcolor[3] ) )
			groups.teammodspace:Add( groups.teamctrl )
		elseif Line:GetColumnText( 1 ) == "model" then
			groups.teamctrl = xlib.maketextbox{ h = 28, selectall = true, text = Line:GetColumnText( 2 ), parent = groups.teammodspace }
			groups.teamctrl.OnEnter = function( self )
				applybtn.DoClick()
				for _, item in ipairs( groups.modelList.Items ) do
					if item.ConVars == self:GetValue() or item.Model == self:GetValue() then
						groups.modelList:SelectPanel( item )
						break
					end
				end
			end
			groups.teammodspace:Add( groups.teamctrl )
			groups.modelList = vgui.Create( "DModelSelect" )
			groups.updateModelPanel()
			for _, item in ipairs( groups.modelList.Items ) do
				if item.ConVars == Line:GetColumnText( 2 ) or item.Model == Line:GetColumnText( 2 ) then
					groups.modelList:SelectPanel( item )
					break
				end
			end
			function groups.modelList:OnActivePanelChanged( pnlOld, pnlNew )
				groups.teamctrl:SetText( pnlNew.ConVars or pnlNew.Model )
				applybtn.DoClick()
			end
			groups.teammodspace:Add( groups.modelList )
		end
	else
		local defvalues = xgui.allowedTeamModifiers[Line:GetColumnText( 1 )]
		if type( defvalues ) ~= "table" then defvalues = { defvalues } end
		groups.teamctrl = xlib.makeslider{ min = defvalues[2] or 0, max = defvalues[3] or 2000, decimal = defvalues[4], value = tonumber( Line:GetColumnText( 2 ) ), label = Line:GetColumnText( 1 ), parent = groups.teammodspace }
		groups.teamctrl.OnEnter = function() applybtn.DoClick() end
		groups.teammodspace:Add( groups.teamctrl )
	end
	applybtn.DoClick = function()
		if Line:GetColumnText( 1 ) == "color" then
			local col = groups.teamctrl:GetColor()
			RunConsoleCommand( "xgui", "updateTeamValue", groups.teamlist:GetSelected()[1]:GetColumnText( 1 ), Line:GetColumnText( 1 ), col.r, col.g, col.b )
		else
			if Line:GetColumnText( 1 ) == "name" then
				for _, v in ipairs( xgui.data.teams ) do
					if v.name == groups.teamctrl:GetValue() then return end
				end
			end
			RunConsoleCommand( "xgui", "updateTeamValue", groups.teamlist:GetSelected()[1]:GetColumnText( 1 ), Line:GetColumnText( 1 ), groups.teamctrl:GetValue() )
		end
	end
	if Line:GetColumnText( 1 ) ~= "model" then
		groups.teammodspace:Add( applybtn )
	else
		applybtn:SetSize( 0, 0 )
		groups.teammodspace:Add( applybtn )
	end
end

xgui.allowedTeamModifiers = {
	armor = { 0, 0, 255 },
	deaths = { 0, -2048, 2047 },
	duckSpeed = { 0.3, 0, 10, 2 },
	frags = { 0, -2048, 2047 },
	gravity = { 1, -10, 10, 2 },
	health = { 100, 1, 2000 },
	jumpPower = 200,
	maxHealth = 100,
	model = "scientist",
	runSpeed = { 500, 1, nil },
	stepSize = { 18, 0, 512, 2 },
	unDuckSpeed = { 0.2, 0, 10, 2 },
	walkSpeed = { 250, 1, nil }
}

groups.teammodadd.DoClick = function()
	local selectedItem = groups.teamlist:GetSelected()[1]
	if selectedItem == nil then return end
	local team = selectedItem:GetColumnText( 1 )
	local teamdata
	for _, v in pairs( xgui.data.teams ) do
		if v.name == team then teamdata = v end
	end

	local allowedSorted = {}
	for k, _ in pairs( xgui.allowedTeamModifiers ) do table.insert( allowedSorted, k ) end
	table.sort( allowedSorted, function( a, b ) return string.lower( a ) < string.lower( b ) end )

	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	for _, allowedname in pairs( allowedSorted ) do
		local add = true
		for name, _ in pairs( teamdata ) do
			if name == allowedname then add = false break end
		end
		if add then
			local def = xgui.allowedTeamModifiers[allowedname]
			if type( def ) == "table" then def = def[1] end
			menu:AddOption( allowedname, function() RunConsoleCommand( "xgui", "updateTeamValue", team, allowedname, def ) end )
		end
	end
	menu:Open()
end

groups.teammodremove.DoClick = function()
	local selectedItem = groups.teamlist:GetSelected()[1]
	if selectedItem == nil then return end
	local team = selectedItem:GetColumnText( 1 )
	local modifier = groups.teammodifiers:GetSelected()[1]:GetColumnText( 1 )
	RunConsoleCommand( "xgui", "updateTeamValue", team, modifier, "" )
end

---------------------------------------------
-- Argument Restriction Builder
---------------------------------------------
function groups.populateRestrictionArgs( cmd, accessStr )
	if not groups.access_lines[cmd] then return end
	if not accessStr then accessStr = groups.access_lines[cmd]:GetColumnText( 3 ) end

	groups.rArgList:Clear()

	local restrictions = ULib.splitArgs( accessStr, "<", ">" )
	if restrictions[1] == "" then restrictions[1] = nil end

	local argnum = 0
	for _, arg in ipairs( ULib.cmds.translatedCmds[cmd].args ) do
		if not arg.type.invisible then
			argnum = argnum + 1
			if not arg.invisible then
				local hasrestriction = ( restrictions[argnum] ~= nil and restrictions[argnum] ~= "*" )
				local outCat
				if arg.type == ULib.cmds.PlayerArg or arg.type == ULib.cmds.PlayersArg then
					local ignoreCanTarget = ( restrictions[argnum] and string.sub( restrictions[argnum], 1, 1 ) == "$" )
					local outPanel = xlib.makepanel{ h = 58 }
					outPanel.type = "ply"
					outPanel.cantarget = xlib.makecheckbox{ x = 6, y = 6, label = "Ignore can_target", value = ignoreCanTarget or 0, parent = outPanel }
					outPanel.txtfield = xlib.maketextbox{ x = 6, y = 28, w = 200, h = 24, text = ignoreCanTarget and string.sub( restrictions[argnum], 2 ) or restrictions[argnum] or "*", parent = outPanel }
					local tempfunc = outPanel.PerformLayout
					outPanel.PerformLayout = function( self )
						if tempfunc then tempfunc( self ) end
						outPanel.txtfield:SetWide( self:GetWide() - 12 )
					end
					outCat = xlib.makecat{ label = "Restrict " .. ( arg.hint or "player(s)" ), w = 210, checkbox = true, expanded = hasrestriction, contents = outPanel, parent = xgui.null }
				elseif arg.type == ULib.cmds.NumArg then
					local outPanel = xlib.makepanel{ h = 98 }
					local rmin, rmax
					if hasrestriction and hasrestriction ~= "*" then
						local temp = restrictions[argnum] and string.Split( restrictions[argnum], ":" ) or ""
						rmin = string.sub( temp[1], 1, 1 ) ~= ":" and temp[1]
						rmax = temp[2]
						if rmax == nil then rmax = rmin end
					end
					outPanel.hasmin = xlib.makecheckbox{ x = 6, y = 8, value = ( rmin ~= nil ), parent = outPanel }
					outPanel.hasmax = xlib.makecheckbox{ x = 6, y = 54, value = ( rmax ~= nil ), parent = outPanel }
					if table.HasValue( arg, ULib.cmds.allowTimeString ) then
						outPanel.type = "time"
						local irmin, vrmin = ULib.cmds.NumArg.getTime( rmin )
						local iargmin, vargmin = ULib.cmds.NumArg.getTime( arg.min )
						local irmax, vrmax = ULib.cmds.NumArg.getTime( rmax )
						local iargmax, vargmax = ULib.cmds.NumArg.getTime( arg.max )

						local curinterval = ( irmin or iargmin or "Permanent" )
						local curval = vrmin or vargmin or 0
						outPanel.min = xlib.makeslider{ x = 26, y = 28, w = 180, label = "<--->", min = ( vargmin or 0 ), max = ( vargmax or 100 ), value = curval, decimal = 0, disabled = ( curinterval == "Permanent" ), parent = outPanel }
						outPanel.min:SetValue( curval )
						outPanel.minterval = xlib.makecombobox{ x = 110, y = 4, w = 95, h = 22, text = curinterval, choices = { "Permanent", "Minutes", "Hours", "Days", "Weeks", "Years" }, disabled = ( rmin == nil ), parent = outPanel }
						outPanel.minterval.OnSelect = function( self, index, value ) outPanel.min:SetDisabled( value == "Permanent" ) end
						outPanel.hasmin.OnChange = function( self, bVal )
							outPanel.min:SetDisabled( not bVal or outPanel.minterval:GetValue() == "Permanent" )
							outPanel.minterval:SetDisabled( not bVal )
						end

						local curinterval2 = ( irmax or iargmax or "Permanent" )
						local curval2 = vrmax or vargmax or 0
						outPanel.max = xlib.makeslider{ x = 26, y = 74, w = 180, label = "<--->", min = ( vargmin or 0 ), max = ( vargmax or 100 ), value = curval2, decimal = 0, disabled = ( curinterval2 == "Permanent" ), parent = outPanel }
						outPanel.max:SetValue( curval2 )
						outPanel.maxterval = xlib.makecombobox{ x = 110, y = 50, w = 95, h = 22, text = curinterval2, choices = { "Permanent", "Minutes", "Hours", "Days", "Weeks", "Years" }, disabled = ( rmax == nil ), parent = outPanel }
						outPanel.maxterval.OnSelect = function( self, index, value ) outPanel.max:SetDisabled( value == "Permanent" ) end
						outPanel.hasmax.OnChange = function( self, bVal )
							outPanel.max:SetDisabled( not bVal or outPanel.maxterval:GetValue() == "Permanent" )
							outPanel.maxterval:SetDisabled( not bVal )
						end

						xlib.makelabel{ x = 26, y = 8, label = "Min Limit", font = "XGUI_Small", parent = outPanel }
						xlib.makelabel{ x = 26, y = 54, label = "Max Limit", font = "XGUI_Small", parent = outPanel }

						local tempfunc = outPanel.PerformLayout
						outPanel.PerformLayout = function( self )
							if tempfunc then tempfunc( self ) end
							local w = self:GetWide() - 12
							outPanel.min:SetWide( w - 20 )
							outPanel.max:SetWide( w - 20 )
							outPanel.minterval:SetWide( math.max( 60, w - 104 ) )
							outPanel.maxterval:SetWide( math.max( 60, w - 104 ) )
						end
					else
						outPanel.type = "num"
						outPanel.min = xlib.makeslider{ x = 26, y = 6, w = 180, value = ( rmin or arg.min or 0 ), min = ( arg.min or 0 ), max = ( arg.max or 100 ), label = "Min", disabled = ( rmin == nil ), parent = outPanel }
						outPanel.max = xlib.makeslider{ x = 26, y = 34, w = 180, value = ( rmax or arg.max or 100 ), min = ( arg.min or 0 ), max = ( arg.max or 100 ), label = "Max", disabled = ( rmax == nil ), parent = outPanel }
						outPanel.hasmax:SetPos( 6, 36 )
						outPanel:SetHeight( 64 )
						outPanel.hasmin.OnChange = function( self, bVal ) outPanel.min:SetDisabled( not bVal ) end
						outPanel.hasmax.OnChange = function( self, bVal ) outPanel.max:SetDisabled( not bVal ) end

						local tempfunc = outPanel.PerformLayout
						outPanel.PerformLayout = function( self )
							if tempfunc then tempfunc( self ) end
							local w = self:GetWide() - 12
							outPanel.min:SetWide( w - 20 )
							outPanel.max:SetWide( w - 20 )
						end
					end

					outCat = xlib.makecat{ label = "Restrict " .. ( arg.hint or "number value" ), w = 210, checkbox = true, expanded = hasrestriction, contents = outPanel, parent = xgui.null }
				elseif arg.type == ULib.cmds.BoolArg then
					local outPanel = xlib.makepanel{ h = 30 }
					outPanel.type = "bool"
					outPanel.checkbox = xlib.makecheckbox{ x = 6, y = 6, value = restrictions[argnum] or false, label = "Must be: True (1) / False (0)", parent = outPanel }
					outCat = xlib.makecat{ label = "Restrict " .. ( arg.hint or "bool value" ), w = 210, checkbox = true, expanded = hasrestriction, contents = outPanel, parent = xgui.null }
				elseif arg.type == ULib.cmds.StringArg then
					local outPanel = xlib.makepanel{ h = 212 }
					outPanel.type = "str"
					outPanel.list = xlib.makelistview{ x = 6, y = 6, w = 198, h = 148, multiselect = false, parent = outPanel }
					outPanel.list:AddColumn( "Whitelist Values" )
					outPanel.textbox = xlib.maketextbox{ x = 6, y = 158, w = 198, h = 24, parent = outPanel, selectall = true }

					local strings = {}
					if restrictions[argnum] then strings = string.Split( restrictions[argnum], "," ) end
					for _, v in ipairs( strings ) do
						outPanel.list:AddLine( v )
					end

					outPanel.textbox.OnEnter = function( self )
						if self:GetValue() ~= "" then
							if not ( string.find( self:GetValue(), "<" ) or string.find( self:GetValue(), ">" ) or string.find( self:GetValue(), "," ) ) then
								local found = false
								for _, l in ipairs( outPanel.list.Lines ) do
									if l:GetColumnText( 1 ) == self:GetValue() then found = true end
								end
								if not found then
									outPanel.list:AddLine( self:GetValue() )
									self:SetText( "" )
								else
									xlib.notice( "This item already exists in the list!", "XGUI Notice" )
								end
							else
								xlib.notice( "You cannot use a string that contains the following characters: < > ,", "XGUI Notice" )
							end
						end
					end
					outPanel.addButton = xlib.makebutton{ x = 6, y = 184, w = 96, h = 24, label = "Add", parent = outPanel }
					outPanel.addButton.DoClick = function() outPanel.textbox:OnEnter() end
					outPanel.removeButton = xlib.makebutton{ x = 108, y = 184, w = 96, h = 24, label = "Remove", disabled = true, parent = outPanel }
					outPanel.removeButton.DoClick = function( self )
						outPanel.list:RemoveLine( outPanel.list:GetSelectedLine() )
						self:SetDisabled( true )
					end
					outPanel.list.OnRowSelected = function() outPanel.removeButton:SetDisabled( false ) end

					local tempfunc = outPanel.PerformLayout
					outPanel.PerformLayout = function( self )
						if tempfunc then tempfunc( self ) end
						local w = self:GetWide() - 12
						local half = math.floor( ( w - 4 ) * 0.5 )
						outPanel.addButton:SetWide( half )
						outPanel.removeButton:SetWide( half )
						outPanel.list:SetWide( w )
						outPanel.textbox:SetWide( w )
						outPanel.removeButton:SetPos( 6 + half + 4, 184 )
					end
					outCat = xlib.makecat{ label = "Restrict " .. ( arg.hint or "string value" ), w = 210, padding = 0, checkbox = true, expanded = hasrestriction, contents = outPanel, parent = xgui.null }
				end
				if outCat then
					outCat:DockMargin( 0, 0, 0, 6 )
					groups.rArgList:Add( outCat )
				end
			end
		end
	end

	groups.applyButton = xlib.makebutton{ h = 30, variant = "primary", label = "Apply Restrictions", parent = groups.rArgList }
	groups.applyButton:DockMargin( 0, 6, 0, 4 )
	groups.applyButton.DoClick = function()
		RunConsoleCommand( "ulx", "groupallow", groups.list:GetValue(), cmd, groups.generateAccessString() )
	end
	groups.rArgList:Add( groups.applyButton )

	if not groups.access_lines[cmd].Columns[2]:GetChecked() then
		groups.applyButton:SetText( "Apply Access + Restrictions" )
	elseif groups.access_lines[cmd].Columns[2].disabled then
		groups.applyInheritedButton = xlib.makebutton{ h = 28, parent = groups.rArgList }
		groups.applyInheritedButton.DoClick = function()
			RunConsoleCommand( "ulx", "groupallow", groups.access_lines[cmd]:GetColumnText( 4 ), cmd, groups.generateAccessString() )
		end
		groups.applyButton:SetText( "Apply Access + Restrictions" )
		groups.applyInheritedButton:SetText( "Apply at \"" .. groups.access_lines[cmd]:GetColumnText( 4 ) .. "\" level" )
		groups.rArgList:Add( groups.applyInheritedButton )
	end
end

function groups.generateAccessString()
	local outstr = ""
	local outtmp = ""
	for _, panel in ipairs( groups.rArgList:GetChildren() ) do
		local pnl = panel.Contents
		if panel.GetExpanded then
			if panel:GetExpanded() then
				if pnl.type == "ply" then
					outstr = outstr .. outtmp .. " " .. ( pnl.cantarget:GetChecked() and "$" or "" ) .. ( pnl.txtfield:GetValue() ~= "" and pnl.txtfield:GetValue() or "*" )
					outtmp = ""
				elseif pnl.type == "num" then
					if pnl.hasmin:GetChecked() or pnl.hasmax:GetChecked() then
						outstr = outstr .. outtmp .. " " .. ( pnl.hasmin:GetChecked() and pnl.min:GetValue() or "" ) .. ( pnl.hasmax:GetChecked() and ":" .. pnl.max:GetValue() or "" )
						outtmp = ""
					else
						outtmp = outtmp .. " *"
					end
				elseif pnl.type == "time" then
					if pnl.hasmin:GetChecked() or pnl.hasmax:GetChecked() then
						if pnl.min:GetValue() == 0 then pnl.minterval:ChooseOptionID( 1 ) end
						if pnl.max:GetValue() == 0 then pnl.maxterval:ChooseOptionID( 1 ) end

						local minchr = string.lower( pnl.minterval:GetValue():sub( 1, 1 ) )
						if minchr == "m" or minchr == "p" then minchr = "" end

						local maxchr = string.lower( pnl.maxterval:GetValue():sub( 1, 1 ) )
						if maxchr == "m" or maxchr == "p" then maxchr = "" end

						outstr = outstr .. outtmp .. " "
						if pnl.hasmin:GetChecked() then
							outstr = outstr .. pnl.min:GetValue() .. minchr
						end
						if pnl.hasmax:GetChecked() and not ( maxchr == minchr and pnl.max:GetValue() == pnl.min:GetValue() ) then
							outstr = outstr .. ":" .. pnl.max:GetValue() .. maxchr
						end
						outtmp = ""
					else
						outtmp = outtmp .. " *"
					end
				elseif pnl.type == "bool" then
					outstr = outstr .. outtmp .. " " .. ( pnl.checkbox:GetChecked() and "1" or "0" )
					outtmp = ""
				elseif pnl.type == "str" then
					if #pnl.list.Lines > 0 then
						local strings = {}
						for _, v in pairs( pnl.list.Lines ) do
							table.insert( strings, v:GetColumnText( 1 ) )
						end
						outstr = outstr .. outtmp .. " <" .. table.concat( strings, "," ) .. ">"
					else
						outtmp = outtmp .. " *"
					end
				end
			else
				outtmp = outtmp .. " *"
			end
		end
	end
	outstr = string.sub( outstr, 2 )
	if outstr == "*" then outstr = "" end
	return outstr
end

--------------------------------
-- Data Refresh / GUI Functions
--------------------------------
function groups.getGroupData( group )
	groups.refreshPlayerList()
	groups.populateAccesses()
	groups.aplayer:SetDisabled( group == "user" )
	groups.teams:SetText( groups.getGroupsTeam( groups.list:GetValue() ) )
end

function groups.clearPlayerList()
	groups.players:Clear()
	xgui.flushQueue( "group_userlist" )
end

function groups.sortPlayerList()
	groups.players:SortByColumn( 1, false )
end

function groups.playerRemoved( IDs )
	for _, ID in ipairs( IDs ) do
		groups.removePlayerLine( ID )
	end
end

function groups.removePlayerLine( ID )
	for lID, line in ipairs( groups.players.Lines ) do
		if line:GetColumnText( 2 ) == ID then
			groups.players:RemoveLine( lID )
			break
		end
	end
end

function groups.playerUpdate( data )
	for ID, _ in pairs( data ) do
		groups.removePlayerLine( ID )
	end
	groups.playerListAddChunk( data )
	xgui.queueFunctionCall( groups.sortPlayerList, "group_userlist" )
end

function groups.playerListAddChunk( chunk )
	local group = groups.lastOpenGroup
	if not group then return end

	local lastsel
	if groups.players:GetSelectedLine() then lastsel = groups.players:GetSelected()[1]:GetColumnText( 1 ) end

	local function processline( name, ID, lastsel )
		if userFilter ~= "" and not string.find( string.lower( name or "" ), userFilter, 1, true ) and not string.find( string.lower( ID or "" ), userFilter, 1, true ) then
			return
		end
		local l = groups.players:AddLine( name, ID )
		if lastsel and name == lastsel then groups.players:SelectItem( l ) end
	end

	if group ~= "user" then
		for ID, user in pairs( chunk ) do
			if user.group == group then
				if user.name == nil or user.name == "" then user.name = ID end
				xgui.queueFunctionCall( processline, "group_userlist", user.name, ID, lastsel )
			end
		end
	else
		for _, v in ipairs( player.GetAll() ) do
			if v:GetUserGroup() == "user" then
				xgui.queueFunctionCall( processline, "group_userlist", v:Nick(), v:SteamID(), lastsel )
			end
		end
	end
end

function groups.refreshPlayerList()
	groups.cplayer:SetDisabled( true )
	groups.clearPlayerList()
	groups.playerListAddChunk( xgui.data.users )
	xgui.queueFunctionCall( groups.sortPlayerList, "group_userlist" )
end

function groups.playerNameChanged( ply, old, new )
	if groups.lastOpenGroup then
		for _, line in ipairs( groups.players.Lines ) do
			if line:GetColumnText( 1 ) == old then
				line:SetColumnText( 1, new )
			end
		end
	end
end

function groups.updateGroups()
	xgui.data.groups = {}
	groups.SortGroups( ULib.ucl.getInheritanceTree() )
	groups.list:populate()
	groups.glist:populate()
end

function groups.SortGroups( t )
	for k, v in pairs( t ) do
		groups.SortGroups( v )
		table.insert( xgui.data.groups, k )
	end
end
groups.updateGroups()

function groups.updateTeams()
	local last_selected = groups.teamlist:GetSelectedLine() and groups.teamlist:GetSelected()[1]:GetColumnText( 1 )
	groups.teams:Clear()
	groups.teams:AddChoice( "<None>" )
	groups.teams:AddChoice( "--*" )
	groups.teamlist:Clear()
	local updateLine = nil
	for _, v in pairs( xgui.data.teams ) do
		groups.teams:AddChoice( v.name )
		local l = groups.teamlist:AddLine( v.name )
		if v.name == last_selected then updateLine = l end
	end
	if updateLine then
		groups.teamlist:SelectItem( updateLine )
	else
		groups.teammodifiers:Clear()
		groups.teammodspace:Clear()
		groups.upbtn:SetDisabled( true )
		groups.downbtn:SetDisabled( true )
		groups.teamdelete:SetDisabled( true )
		groups.teammodadd:SetDisabled( true )
		groups.teammodremove:SetDisabled( true )
	end
	groups.teams:SetText( groups.getGroupsTeam( groups.list:GetValue() ) )
end

function groups.getGroupsTeam( check_group )
	for _, team in ipairs( xgui.data.teams ) do
		for _, group in ipairs( team.groups ) do
			if group == check_group then return team.name end
		end
	end
	return "<None>"
end
groups.updateTeams()

function groups.updateAccessPanel()
	xgui.flushQueue( "accesses" )
	groups.accesses:Clear()
	groups.access_cats = {}
	groups.access_lines = {}
	groups.access_expandedcat = nil

	local newcategories = {}
	local sortcategories = {}
	local rowH = 22

	local function processAccess( access, data )
		local catname = data.cat or "_Uncategorized"
		if catname == "Command" then
			if ULib.cmds.translatedCmds[access] and ULib.cmds.translatedCmds[access].category then
				catname = "Cmds - " .. ULib.cmds.translatedCmds[access].category
			else
				catname = "_Uncategorized Cmds"
			end
		end

		if accessFilter ~= "" then
			local match = string.find( string.lower( access ), accessFilter, 1, true )
				or string.find( string.lower( catname ), accessFilter, 1, true )
				or ( data.hStr and string.find( string.lower( data.hStr ), accessFilter, 1, true ) )
			if not match then return end
		end

		if not groups.access_cats[catname] then
			local list = xlib.makelistview{ headerheight = 0, multiselect = false, rowheight = rowH, h = 136 }
			list:AddColumn( "Tag" )
			local col = list:AddColumn( "Checkbox" )
			col:SetMaxWidth( 22 )
			col:SetMinWidth( 22 )
			list.OnRowRightClick = function( self, LineID, line )
				groups.showAccessOptions( line )
			end
			list.OnRowSelected = function( self, LineID, Line )
				groups.accessSelected( self, LineID )
				local cmd = Line:GetColumnText( 1 )
				if ULib.cmds.translatedCmds[cmd] and #ULib.cmds.translatedCmds[cmd].args > 1 then
					if groups.selcmd == cmd then
						self:ClearSelection()
						groups.selcmd = nil
						groups.pnlG5:Close()
						return
					end
					groups.selcmd = cmd
					groups.pnlG5:Open( cmd, Line:GetColumnText( 3 ) )
				else
					groups.selcmd = nil
					groups.pnlG5:Close()
				end
			end
			local tempfunc = list.DataLayout
			list.DataLayout = function( list )
				local rety = tempfunc( list )
				for _, Line in ipairs( list.Lines ) do
					local x, y = Line:GetColumnText( 2 ):GetPos()
					Line.Columns[2]:SetPos( x, y + math.floor( ( rowH - 15 ) * 0.5 ) )
				end
				return rety
			end
			groups.access_cats[catname] = list
			local cat = xlib.makecat{ label = catname, contents = list, expanded = ( accessFilter ~= "" ), headerheight = 24, parent = xgui.null }
			cat:DockMargin( 0, 0, 0, 4 )
			newcategories[catname] = cat
			table.insert( sortcategories, catname )
			function cat.Header:OnMousePressed( mcode )
				if mcode == MOUSE_LEFT then
					self:GetParent():Toggle()
					if accessFilter == "" then
						if groups.access_expandedcat then
							if groups.access_expandedcat ~= self:GetParent() then
								groups.access_expandedcat:Toggle()
							else
								groups.access_expandedcat = nil
								return
							end
						end
						groups.access_expandedcat = self:GetParent()
					end
					return
				end
				return self:GetParent():OnMousePressed( mcode )
			end
		end
		local checkbox = xlib.makecheckbox{}
		checkbox.Button.DoClick = function( self )
			groups.accessChanged( access, not self:GetChecked() )
		end
		local line = groups.access_cats[catname]:AddLine( access, checkbox, "", "" )
		line:SetTooltip( data.hStr )
		groups.access_lines[access] = line
	end

	for access, data in pairs( xgui.data.accesses ) do
		xgui.queueFunctionCall( processAccess, "accesses", access, data )
	end

	local function finalSort()
		table.sort( sortcategories )
		for _, catname in ipairs( sortcategories ) do
			local cat = newcategories[catname]
			groups.accesses:Add( cat )
			cat.Contents:SortByColumn( 1 )
			cat.Contents:SetHeight( rowH * #cat.Contents:GetLines() + 2 )
		end
		groups.accesses:InvalidateLayout()
		groups.populateAccesses()
	end
	xgui.queueFunctionCall( finalSort, "accesses" )
end
groups.updateAccessPanel()

function groups.accessChanged( access, newVal, group )
	if not group then group = groups.list:GetValue() end
	if newVal == true then
		RunConsoleCommand( "ulx", "groupallow", group, access )
	else
		if access == "ulx groupallow" or access == "ulx groupdeny" or access == "ulx userallow" or access == "ulx userdeny" or access == "xgui_managegroups" then
			local foundAccess, fromGroup = groups.checkInheritedAccess( LocalPlayer():GetUserGroup(), access )
			if foundAccess and fromGroup == group then
				if ULib.ucl.groups[group].inherit_from then
					local foundLower = groups.checkInheritedAccess( ULib.ucl.groups[group].inherit_from, access )
					if foundLower then
						RunConsoleCommand( "ulx", "groupdeny", group, access )
						return
					end
				end

				xlib.confirm(
					"WARNING! Removing access to " .. access .. " will revoke YOUR access to features you're currently using.\nYou will most likely not be able to regain access without console intervention.\nAre you sure you wish to proceed?",
					"Self-Revoke Access Warning",
					"Revoke Access",
					function() RunConsoleCommand( "ulx", "groupdeny", group, access ) end,
					"Cancel",
					nil,
					{ danger = true }
				)
				return
			end
		end
		RunConsoleCommand( "ulx", "groupdeny", group, access )
	end
end

function groups.accessSelected( catlist, LineID )
	for _, cat in pairs( groups.access_cats ) do
		if cat ~= catlist then cat:ClearSelection() end
	end
end

function groups.showAccessOptions( line )
	local access = line:GetColumnText( 1 )
	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	if line.Columns[2]:GetChecked() then
		if line.Columns[2].disabled then
			menu:AddOption( "Grant access at \"" .. groups.list:GetValue() .. "\" level", function() groups.accessChanged( access, true ) end )
			menu:AddOption( "Revoke access from \"" .. line:GetColumnText( 4 ) .. "\"", function() groups.accessChanged( access, false, line:GetColumnText( 4 ) ) end )
		else
			menu:AddOption( "Revoke access", function() groups.accessChanged( access, false ) end )
		end
	else
		menu:AddOption( "Grant access", function() groups.accessChanged( access, true ) end )
	end
	menu:Open()
end

function groups.updateModelPanel()
	if groups.modelList and groups.modelList:IsValid() then
		groups.modelList:Clear()
		local models = {}
		for k, v in pairs( xgui.data.playermodels ) do models[v] = k end
		groups.modelList:SetModelList( models, nil, false, true )
		groups.modelList:SetHeight( 2.63 )
	end
end

-----------------------------------
-- View 4: Temporary Usergroups Management
-----------------------------------
local tempCard = xlib.makepanel{ dock = FILL, dockpadding = { 10, 10, 10, 10 }, card = true, parent = viewTempGroups }

local tempHeader = xlib.makepanel{ dock = TOP, h = 32, dockmargin = { 0, 0, 0, 8 }, transparent = true, parent = tempCard }
local tempTitle = xlib.makelabel{ dock = LEFT, dockmargin = { 0, 6, 12, 0 }, label = "Temporary Usergroups (0)", font = "XGUI_Header", parent = tempHeader }
local btnAddTemp = xlib.makebutton{ dock = RIGHT, w = 148, h = 28, variant = "primary", label = "+ Add Temp User...", parent = tempHeader }

local tempFilter = ""
local tempSearch = xlib.makesearchbox{
	dock = TOP,
	h = 28,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Filter by player name, SteamID, group, or admin...",
	parent = tempCard,
	onSearch = function( val )
		tempFilter = string.lower( string.Trim( val or "" ) )
		groups.populateTempGroups()
	end
}

local tempActionBar = xlib.makepanel{ dock = BOTTOM, h = 32, dockmargin = { 0, 8, 0, 0 }, transparent = true, parent = tempCard }
local btnEditTemp = xlib.makebutton{ dock = LEFT, w = 145, h = 28, dockmargin = { 0, 0, 6, 0 }, label = "Edit Duration / Group", disabled = true, parent = tempActionBar }
local btnPermTemp = xlib.makebutton{ dock = LEFT, w = 125, h = 28, dockmargin = { 0, 0, 6, 0 }, label = "Make Permanent", disabled = true, parent = tempActionBar }
local btnRevertTemp = xlib.makebutton{ dock = LEFT, w = 115, h = 28, variant = "danger", label = "Revert Now", disabled = true, parent = tempActionBar }
xlib.makelabel{ dock = RIGHT, dockmargin = { 8, 7, 0, 0 }, label = "Manual group changes automatically clear temp expiry.", font = "XGUI_Small", muted = true, parent = tempActionBar }

groups.tempList = xlib.makelistview{ dock = FILL, multiselect = false, rowheight = 24, headerheight = 26, parent = tempCard }
groups.tempList:AddColumn( "Player" )
groups.tempList:AddColumn( "SteamID" )
groups.tempList:AddColumn( "Temp Group" ):SetFixedWidth( 110 )
groups.tempList:AddColumn( "Returns To" ):SetFixedWidth( 100 )
groups.tempList:AddColumn( "Time Remaining" ):SetFixedWidth( 130 )
groups.tempList:AddColumn( "Set By" ):SetFixedWidth( 115 )

local function formatTempRemaining( expires )
	local rem = math.max( 0, math.floor( ( tonumber( expires ) or 0 ) - os.time() ) )
	if rem <= 0 then return "Expiring..." end
	local d = math.floor( rem / 86400 )
	local h = math.floor( ( rem % 86400 ) / 3600 )
	local m = math.floor( ( rem % 3600 ) / 60 )
	local s = rem % 60
	if d > 0 then
		return string.format( "%dd %dh %dm", d, h, m )
	elseif h > 0 then
		return string.format( "%dh %dm %ds", h, m, s )
	else
		return string.format( "%dm %ds", m, s )
	end
end

local function parseDurationToMinutes( str )
	str = string.Trim( tostring( str or "" ) )
	if str == "" then return nil end
	local num = tonumber( str )
	if num then return math.floor( num ) end
	if ULib and ULib.stringTimeToMinutes then
		local mins = ULib.stringTimeToMinutes( str )
		if mins and mins >= 1 then return math.floor( mins ) end
	end
	local val, unit = str:match( "^(%d+%.?%d*)%s*([a-zA-Z]+)$" )
	val = tonumber( val )
	if not val or val <= 0 then return nil end
	unit = string.lower( unit )
	if unit == "m" or unit == "min" or unit == "mins" or unit == "minute" or unit == "minutes" then return math.floor( val )
	elseif unit == "h" or unit == "hr" or unit == "hrs" or unit == "hour" or unit == "hours" then return math.floor( val * 60 )
	elseif unit == "d" or unit == "day" or unit == "days" then return math.floor( val * 1440 )
	elseif unit == "w" or unit == "wk" or unit == "wks" or unit == "week" or unit == "weeks" then return math.floor( val * 10080 )
	elseif unit == "y" or unit == "yr" or unit == "yrs" or unit == "year" or unit == "years" then return math.floor( val * 525600 )
	end
	return nil
end

local function getSelectedTempEntry()
	local line = groups.tempList:GetSelected()[1]
	if not IsValid( line ) then return nil end
	return line._tempID, line._tempEntry
end

local function updateTempButtons()
	local id = getSelectedTempEntry()
	local disabled = ( id == nil )
	btnEditTemp:SetDisabled( disabled )
	btnPermTemp:SetDisabled( disabled )
	btnRevertTemp:SetDisabled( disabled )
end

groups.tempList.OnRowSelected = function()
	updateTempButtons()
end

groups.tempList.OnRowRightClick = function( self, lineID, line )
	if not IsValid( line ) or not line._tempID then return end
	local id = line._tempID
	local entry = line._tempEntry
	local name = ( entry and entry.name ~= "" ) and entry.name or id

	local menu = DermaMenu()
	menu:SetSkin( xgui.settings.skin )
	menu:AddOption( "Edit Duration / Group...", function()
		groups.openTempGroupDialog( id, entry and entry.temp_group, true )
	end ):SetIcon( "icon16/clock_edit.png" )
	menu:AddOption( "Make Permanent", function()
		xlib.confirm(
			string.format( "Remove temporary expiry for %s so they remain in \"%s\" permanently?", name, entry and entry.temp_group or "" ),
			"Make Group Permanent",
			"Make Permanent",
			function() RunConsoleCommand( "xgui", "tempgroup_makeperm", id ) end,
			"Cancel"
		)
	end ):SetIcon( "icon16/accept.png" )
	menu:AddOption( "Revert Now", function()
		xlib.confirm(
			string.format( "Immediately revert %s from \"%s\" back to \"%s\"?", name, entry and entry.temp_group or "", entry and entry.return_group or "user" ),
			"Revert Temporary Group",
			"Revert Now",
			function() RunConsoleCommand( "xgui", "tempgroup_revert", id ) end,
			"Cancel",
			nil,
			{ danger = true }
		)
	end ):SetIcon( "icon16/arrow_undo.png" )
	if xgui.addPlayerContextMenu then
		menu:AddSpacer()
		xgui.addPlayerContextMenu( menu, name, id )
	end
	menu:Open()
end

function groups.openTempGroupDialog( prefillID, prefillGroup, isEdit )
	local frame = xlib.makeframe{
		label = isEdit and "Edit Temporary Usergroup" or "Add Temporary Usergroup",
		w = 370,
		h = isEdit and 245 or 300,
		skin = xgui.settings.skin,
	}

	local y = 40
	local idBox

	if isEdit then
		local entry = xgui.data.tempgroups and xgui.data.tempgroups[ string.upper( prefillID or "" ) ]
		local display = ( entry and entry.name ~= "" ) and ( entry.name .. " (" .. prefillID .. ")" ) or tostring( prefillID )
		xlib.makelabel{ x = 14, y = y, label = "User: " .. display, font = "XGUI_BodyBold", parent = frame }
		y = y + 22
		if entry then
			xlib.makelabel{ x = 14, y = y, label = "Returns to: " .. ( entry.return_group or "user" ), font = "XGUI_Small", muted = true, parent = frame }
			y = y + 20
		end
	else
		xlib.makelabel{ x = 14, y = y, label = "Select Online Player (or type SteamID below):", font = "XGUI_SmallBold", muted = true, parent = frame }
		y = y + 18
		local plyPicker = xlib.makecombobox{ x = 14, y = y, w = 342, h = 26, text = "Pick an online player...", parent = frame }
		for _, ply in ipairs( player.GetAll() ) do
			plyPicker:AddChoice( ply:Nick() .. "  (" .. ply:GetUserGroup() .. ")", ply:SteamID() )
		end
		y = y + 34

		xlib.makelabel{ x = 14, y = y, label = "SteamID:", font = "XGUI_SmallBold", muted = true, parent = frame }
		y = y + 18
		idBox = xlib.maketextbox{ x = 14, y = y, w = 342, h = 26, placeholder = "STEAM_0:0:123456", text = prefillID or "", parent = frame }
		plyPicker.OnSelect = function( self, idx, val, data )
			if data then idBox:SetText( data ) end
		end
		y = y + 34
	end

	xlib.makelabel{ x = 14, y = y, label = "Temporary Group:", font = "XGUI_SmallBold", muted = true, parent = frame }
	y = y + 18
	local grpCombo = xlib.makecombobox{ x = 14, y = y, w = 342, h = 26, parent = frame }
	local defaultChoice = nil
	for _, g in ipairs( xgui.data.groups or {} ) do
		if g ~= "user" then
			grpCombo:AddChoice( g )
			if g == prefillGroup then defaultChoice = g end
		end
	end
	if defaultChoice then
		grpCombo:SetText( defaultChoice )
	elseif grpCombo.Choices and grpCombo.Choices[1] then
		grpCombo:ChooseOptionID( 1 )
	end
	y = y + 34

	xlib.makelabel{ x = 14, y = y, label = "Duration (resets timer, e.g. 30d, 1w, 12h, 60m):", font = "XGUI_SmallBold", muted = true, parent = frame }
	y = y + 18
	local durBox = xlib.maketextbox{ x = 14, y = y, w = 150, h = 26, text = "30d", selectall = true, parent = frame }

	local presets = { { "1h", "1h" }, { "1d", "1d" }, { "7d", "7d" }, { "30d", "30d" } }
	local px = 172
	for _, p in ipairs( presets ) do
		local b = xlib.makebutton{ x = px, y = y, w = 43, h = 26, label = p[1], parent = frame }
		b.DoClick = function() durBox:SetText( p[2] ) end
		px = px + 47
	end
	y = y + 36

	local submitBtn = xlib.makebutton{ x = 14, y = y, w = 166, h = 28, variant = "primary", label = isEdit and "Save Changes" or "Apply Temp Group", parent = frame }
	local cancelBtn = xlib.makebutton{ x = 190, y = y, w = 166, h = 28, label = "Cancel", parent = frame }
	cancelBtn.DoClick = function() frame:Remove() end

	submitBtn.DoClick = function()
		local targetID = isEdit and prefillID or string.Trim( idBox:GetValue() or "" )
		targetID = string.upper( targetID )
		if targetID == "" or ( not ULib.isValidSteamID( targetID ) and not ULib.isValidIP( targetID ) and not tonumber( targetID ) ) then
			xlib.notice( "Please select a player or enter a valid SteamID.", "Invalid ID" )
			return
		end
		local grp = grpCombo:GetValue()
		if not grp or grp == "" or grp == "user" then
			xlib.notice( "Please select a valid temporary group.", "Invalid Group" )
			return
		end
		local mins = parseDurationToMinutes( durBox:GetValue() )
		if not mins or mins < 1 then
			xlib.notice( "Please enter a valid duration (at least 1 minute, e.g. 30d, 1w, 12h).", "Invalid Duration" )
			return
		end
		if isEdit then
			RunConsoleCommand( "xgui", "tempgroup_edit", targetID, grp, tostring( mins ) )
		else
			RunConsoleCommand( "ulx", "tempadduserid", targetID, grp, tostring( mins ) )
		end
		frame:Remove()
	end
end

btnAddTemp.DoClick = function()
	groups.openTempGroupDialog( nil, groups.lastOpenGroup, false )
end

btnEditTemp.DoClick = function()
	local id, entry = getSelectedTempEntry()
	if id then groups.openTempGroupDialog( id, entry and entry.temp_group, true ) end
end

btnPermTemp.DoClick = function()
	local id, entry = getSelectedTempEntry()
	if not id then return end
	local name = ( entry and entry.name ~= "" ) and entry.name or id
	xlib.confirm(
		string.format( "Remove temporary expiry for %s so they remain in \"%s\" permanently?", name, entry and entry.temp_group or "" ),
		"Make Group Permanent",
		"Make Permanent",
		function() RunConsoleCommand( "xgui", "tempgroup_makeperm", id ) end,
		"Cancel"
	)
end

btnRevertTemp.DoClick = function()
	local id, entry = getSelectedTempEntry()
	if not id then return end
	local name = ( entry and entry.name ~= "" ) and entry.name or id
	xlib.confirm(
		string.format( "Immediately revert %s from \"%s\" back to \"%s\"?", name, entry and entry.temp_group or "", entry and entry.return_group or "user" ),
		"Revert Temporary Group",
		"Revert Now",
		function() RunConsoleCommand( "xgui", "tempgroup_revert", id ) end,
		"Cancel",
		nil,
		{ danger = true }
	)
end

function groups.populateTempGroups()
	if not IsValid( groups.tempList ) then return end
	local selID = getSelectedTempEntry()
	groups.tempList:Clear()

	local list = {}
	for id, entry in pairs( xgui.data.tempgroups or {} ) do
		table.insert( list, { id = id, entry = entry } )
	end
	table.sort( list, function( a, b )
		return ( tonumber( a.entry.expires ) or 0 ) < ( tonumber( b.entry.expires ) or 0 )
	end )

	local shown = 0
	for _, item in ipairs( list ) do
		local id = item.id
		local e = item.entry
		local name = ( e.name and e.name ~= "" ) and e.name or id
		local hay = string.lower( name .. " " .. id .. " " .. ( e.temp_group or "" ) .. " " .. ( e.return_group or "" ) .. " " .. ( e.admin or "" ) )
		if tempFilter == "" or string.find( hay, tempFilter, 1, true ) then
			local line = groups.tempList:AddLine(
				name,
				id,
				e.temp_group or "",
				e.return_group or "user",
				formatTempRemaining( e.expires ),
				e.admin or ""
			)
			line._tempID = id
			line._tempEntry = e
			local expDate = os.date( "%Y-%m-%d %I:%M %p", tonumber( e.expires ) or 0 )
			line:SetTooltip( string.format( "%s (%s)\nTemp Group: %s -> Returns to: %s\nExpires: %s", name, id, e.temp_group or "", e.return_group or "user", expDate ) )
			if selID and selID == id then
				groups.tempList:SelectItem( line )
			end
			shown = shown + 1
		end
	end

	tempTitle:SetText( string.format( "Temporary Usergroups (%d)", shown ) )
	tempTitle:SizeToContents()
	updateTempButtons()
end

timer.Create( "XGUI_TempGroupsCountdown", 1, 0, function()
	if not IsValid( viewTempGroups ) or not viewTempGroups:IsVisible() then return end
	if not IsValid( groups.tempList ) then return end
	for _, line in ipairs( groups.tempList:GetLines() ) do
		if IsValid( line ) and line._tempEntry then
			line:SetColumnText( 5, formatTempRemaining( line._tempEntry.expires ) )
		end
	end
end )

function groups.UCLChanged()
	groups.populateAccesses()
	groups.updateGroups()
end

hook.Add( "XGUIThemeChanged", "xgui_GroupsThemeRefresh", function()
	if IsValid( groups ) and groups.lastOpenGroup then
		groups.populateAccesses()
	end
end )

hook.Add( "UCLChanged", "xgui_RefreshGroups", groups.UCLChanged )
hook.Add( "ULibPlayerNameChanged", "xgui_plyUpdateGroups", groups.playerNameChanged )
xgui.hookEvent( "users", "clear", groups.clearPlayerList, "groupsPlayerClear" )
xgui.hookEvent( "users", "process", groups.playerListAddChunk, "groupsPlayerChunk" )
xgui.hookEvent( "users", "done", groups.sortPlayerList, "groupsPlayerSort" )
xgui.hookEvent( "users", "update", groups.playerUpdate, "groupsPlayerUpdate" )
xgui.hookEvent( "users", "remove", groups.playerRemoved, "groupsPlayerRemoved" )
xgui.hookEvent( "teams", "process", groups.updateTeams, "groupsUpdateTeams" )
xgui.hookEvent( "accesses", "process", groups.updateAccessPanel, "groupsUpdateAccesses" )
xgui.hookEvent( "playermodels", "process", groups.updateModelPanel, "groupsUpdateModels" )
xgui.hookEvent( "tempgroups", "process", groups.populateTempGroups, "groupsTempProcess" )
xgui.hookEvent( "tempgroups", "update", groups.populateTempGroups, "groupsTempUpdate" )
xgui.hookEvent( "tempgroups", "remove", groups.populateTempGroups, "groupsTempRemove" )
xgui.hookEvent( "tempgroups", "clear", groups.populateTempGroups, "groupsTempClear" )
xgui.addModule( "Groups", groups, "icon16/group_gear.png", "xgui_managegroups" )
