--Sandbox settings module for ULX GUI -- Modern Responsive Layout
--Defines sbox cvar limits and sandbox specific settings for the sandbox gamemode.

xgui.prepareDataType( "sboxlimits" )
local sbox_settings = xlib.makepanel{ parent = xgui.null, transparent = true }
sbox_settings.xguiResponsive = true

---------------------------------
-- Left Card: Sandbox & Physgun Settings
---------------------------------
local leftCard = xlib.makepanel{ dock = LEFT, w = 235, dockmargin = { 0, 0, 12, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = sbox_settings }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Sandbox Options", font = "XGUI_Header", parent = leftCard }

local sidepanel = xlib.makescrollpanel{ dock = FILL, parent = leftCard }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Give weapons on spawn", convar = xlib.ifListenHost( "sbox_weapons" ), repconvar = xlib.ifNotListenHost( "rep_sbox_weapons" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 12 }, label = "Players have god mode", convar = xlib.ifListenHost( "sbox_godmode" ), repconvar = xlib.ifNotListenHost( "rep_sbox_godmode" ), parent = sidepanel }

xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Allow PvP", convar = xlib.ifListenHost( "sbox_playershurtplayers" ), repconvar = xlib.ifNotListenHost( "rep_sbox_playershurtplayers" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Allow noclip", convar = xlib.ifListenHost( "sbox_noclip" ), repconvar = xlib.ifNotListenHost( "rep_sbox_noclip" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Bone manip. NPCs", convar = xlib.ifListenHost( "sbox_bonemanip_npc" ), repconvar = xlib.ifNotListenHost( "rep_sbox_bonemanip_npc" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 4 }, label = "Bone manip. players", convar = xlib.ifListenHost( "sbox_bonemanip_player" ), repconvar = xlib.ifNotListenHost( "rep_sbox_bonemanip_player" ), parent = sidepanel }
xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 12 }, label = "Bone manip. everything", convar = xlib.ifListenHost( "sbox_bonemanip_misc" ), repconvar = xlib.ifNotListenHost( "rep_sbox_bonemanip_misc" ), parent = sidepanel }

xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 2, 0, 6 }, label = "Limited physgun", convar = xlib.ifListenHost( "physgun_limited" ), repconvar = xlib.ifNotListenHost( "rep_physgun_limited" ), parent = sidepanel }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Max beam range", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 195, min = 128, max = 8192, convar = xlib.ifListenHost( "physgun_maxrange" ), repconvar = xlib.ifNotListenHost( "rep_physgun_maxrange" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Teleport Distance", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 195, min = 0, max = 10000, convar = xlib.ifListenHost( "physgun_teleportDistance" ), repconvar = xlib.ifNotListenHost( "rep_physgun_teleportDistance" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Max Prop Speed", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 195, min = 0, max = 10000, convar = xlib.ifListenHost( "physgun_maxSpeed" ), repconvar = xlib.ifNotListenHost( "rep_physgun_maxSpeed" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Max Angular Speed", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 195, min = 0, max = 10000, convar = xlib.ifListenHost( "physgun_maxAngular" ), repconvar = xlib.ifNotListenHost( "rep_physgun_maxAngular" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Time To Arrive", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 195, min = 0, max = 2, decimal = 2, convar = xlib.ifListenHost( "physgun_timeToArrive" ), repconvar = xlib.ifNotListenHost( "rep_physgun_timeToArrive" ), parent = sidepanel, fixclip = true }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 6, 0, 2 }, label = "Time To Arrive (Ragdolls)", font = "XGUI_Small", muted = true, parent = sidepanel }
xlib.makeslider{ dock = TOP, dockmargin = { 0, 0, 6, 0 }, label = "<--->", w = 195, min = 0, max = 2, decimal = 2, convar = xlib.ifListenHost( "physgun_timeToArriveRagdoll" ), repconvar = xlib.ifNotListenHost( "rep_physgun_timeToArriveRagdoll" ), parent = sidepanel, fixclip = true }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 14, 0, 4 }, label = "Persistence file:", font = "XGUI_SmallBold", muted = true, parent = sidepanel }
xlib.maketextbox{ h = 26, dock = TOP, dockmargin = { 0, 0, 6, 8 }, placeholder = "e.g. default", convar = xlib.ifListenHost( "sbox_persist" ), repconvar = xlib.ifNotListenHost( "rep_sbox_persist" ), parent = sidepanel }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 8, 6, 4 }, wrap = true, font = "XGUI_Small", muted = true, label = "NOTE: Sandbox settings are provided for convenience and are not saved after the server restarts or crashes.", parent = sidepanel }

---------------------------------
-- Right Card: Searchable Sandbox Limits
---------------------------------
local rightCard = xlib.makepanel{ dock = FILL, dockpadding = { 12, 10, 12, 10 }, card = true, parent = sbox_settings }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Entity & Tool Limits", font = "XGUI_Header", parent = rightCard }

local limitFilter = ""
sbox_settings.searchbox = xlib.makesearchbox{
	dock = TOP,
	h = 28,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Filter sandbox limits (Ctrl+F)...",
	parent = rightCard,
	onSearch = function( val )
		limitFilter = string.lower( string.Trim( val or "" ) )
		sbox_settings.processLimits()
	end
}
sbox_settings.xguiSearchBox = sbox_settings.searchbox

sbox_settings.plist = xlib.makelistlayout{ dock = FILL, spacing = 4, padding = 2, parent = rightCard }

sbox_settings.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.30 ), 165, 245 )
	if leftCard:GetWide() ~= lw then leftCard:SetWide( lw ) end
end

function sbox_settings.processLimits()
	xgui.flushQueue( "sboxlimits" )
	sbox_settings.plist:Clear()
	for g, limits in ipairs( xgui.data.sboxlimits ) do
		local matching = {}
		for _, cvar in ipairs( limits ) do
			local cvardata = string.Explode( " ", cvar )
			local displayName = "Max " .. ( cvardata[1]:sub( 9 ) or cvardata[1] )
			if limitFilter == "" or string.find( string.lower( displayName ), limitFilter, 1, true ) or string.find( string.lower( limits.title or "" ), limitFilter, 1, true ) then
				table.insert( matching, cvardata )
			end
		end

		if #matching > 0 then
			local rows = math.ceil( #matching / 2 )
			local panel = xlib.makepanel{ h = rows * 48 + 10, dockpadding = { 8, 6, 8, 6 } }
			local items = {}

			local function layoutGrid( self, w )
				if not w or w <= 0 then return end
				local cols = w < 380 and 1 or 2
				local colW = cols == 1 and math.max( 140, w - 20 ) or math.max( 160, math.floor( ( w - 28 ) * 0.5 ) )
				for _, cell in ipairs( items ) do
					local col = cell.idx % cols
					local row = math.floor( cell.idx / cols )
					local xPos = 8 + col * ( colW + 12 )
					if IsValid( cell.lbl ) then
						cell.lbl:SetPos( xPos, 6 + row * 48 )
						cell.lbl:SetWide( colW )
					end
					if IsValid( cell.sld ) then
						cell.sld:SetPos( xPos, 22 + row * 48 )
						cell.sld:SetWide( colW )
					end
				end
				local targetH = math.ceil( #matching / cols ) * 48 + 10
				if self:GetTall() ~= targetH then self:SetTall( targetH ) end
			end

			for idx, cvardata in ipairs( matching ) do
				local cell = { idx = idx - 1 }
				xgui.queueFunctionCall( function()
					if not IsValid( panel ) then return end
					cell.lbl = xlib.makelabel{ x = 8, y = 6, w = 160, label = "Max " .. cvardata[1]:sub( 9 ), font = "XGUI_SmallBold", muted = true, parent = panel }
					cell.sld = xlib.makeslider{ x = 8, y = 22, w = 160, label = "<--->", min = 0, max = tonumber( cvardata[2] ) or 100, convar = xlib.ifListenHost( cvardata[1] ), repconvar = xlib.ifNotListenHost( "rep_" .. cvardata[1] ), parent = panel, fixclip = true }
					table.insert( items, cell )
					layoutGrid( panel, panel:GetWide() )
				end, "sboxlimits" )
			end

			panel.PerformLayout = function( self, w, h )
				layoutGrid( self, w )
			end

			local cat = xlib.makecat{ label = limits.title .. " (" .. #matching .. " limit" .. ( ( #matching > 1 ) and "s" or "" ) .. ")", contents = panel, expanded = ( g == 1 or limitFilter ~= "" ), headerheight = 26 }
			cat:DockMargin( 0, 0, 0, 4 )
			sbox_settings.plist:Add( cat )
		end
	end
end
sbox_settings.processLimits()

xgui.hookEvent( "sboxlimits", "process", sbox_settings.processLimits, "sandboxProcessLimits" )
xgui.addSettingModule( "Sandbox", sbox_settings, "icon16/box.png", "xgui_gmsettings" )
