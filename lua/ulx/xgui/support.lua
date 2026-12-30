--Support module for ULX GUI -- FAQ, Community Links, Diagnostics & Team Ulysses Credits
--Accessible to all players.

local support = xlib.makepanel{ parent = xgui.null, transparent = true }
support.xguiResponsive = true

---------------------------------
-- Links & Credits Configuration
---------------------------------
local SUPPORT_LINKS = {
	{
		label = "Support Discord",
		url = "https://discord.com/invite/gR4Uye6",
		icon = "icon16/comments.png",
		variant = "primary",
		tooltip = "Join the Team Ulysses Discord server for ULX/ULib support",
	},
	{
		label = "ULX Workshop",
		url = "https://steamcommunity.com/sharedfiles/filedetails/?id=557962280",
		icon = "icon16/plugin.png",
		tooltip = "Open the official ULX Steam Workshop page",
	},
	{
		label = "ULib Workshop",
		url = "https://steamcommunity.com/sharedfiles/filedetails/?id=557962238",
		icon = "icon16/bricks.png",
		tooltip = "Open the official ULib Steam Workshop page",
	},
	{
		label = "Forums",
		url = "https://forums.ulyssesmod.net",
		icon = "icon16/world.png",
		tooltip = "Visit the Ulysses community forums",
	},
	{
		label = "GitHub",
		url = "https://github.com/TeamUlysses/ulx",
		icon = "icon16/page_code.png",
		tooltip = "View ULX source code and issue tracker on GitHub",
	},
}

local DEVELOPER_CREDITS = {
	{
		name = "Brett \"Megiddo\" Smith",
		initials = "MS",
		role = "Team Ulysses Co-Founder & Lead Developer",
		url = "https://steamcommunity.com/id/megiddo",
	},
	{
		name = "JamminR",
		initials = "JR",
		role = "Team Ulysses Co-Founder & Developer",
		url = "https://steamcommunity.com/id/JamminR",
	},
	{
		name = "Stickly Man!",
		initials = "SM",
		role = "XGUI Creator & Developer",
		url = "https://steamcommunity.com/id/Stickly_Man",
	},
	{
		name = "MrPresident",
		initials = "MP",
		role = "ULX Developer",
		url = "https://steamcommunity.com/id/mrp33",
	},
}

local FAQ_ITEMS = {
	{
		q = "How do I make myself Superadmin for the first time?",
		a = "Open your dedicated server console (or your in-game console on a listen server) and run:\n\n  ulx adduser \"YourName\" superadmin\n\nYou must run this from the server console the first time—not from in-game chat. Once added, you can manage all other users and groups right inside the Groups tab.",
	},
	{
		q = "Why does XGUI say it failed to initialize or open in Offline Mode?",
		a = "This usually means either ULib/ULX is missing or out of date on the server, the server was only map-changed instead of fully restarted after installing, or another addon caused a Lua error during startup.\n\nEnsure both ULX and ULib are installed cleanly, do a full server restart, and try 'Refresh Server Data' under Settings > Client > XGUI Settings.",
	},
	{
		q = "How do I bind the ULX menu to a keyboard key?",
		a = "Open your Garry's Mod developer console (~) and run:\n\n  bind <key> \"ulx menu\"\n\nFor example: bind f6 \"ulx menu\". You can also open a specific tab directly (e.g. \"ulx menu bans\" or \"ulx menu groups\") or type !menu / !xgui in chat.",
	},
	{
		q = "Why can't an admin target another admin or superadmin?",
		a = "ULX uses per-group 'Can Target' rules for immunity. By default, lower groups cannot target higher groups (for example, !%superadmin blocks targeting superadmins, and !%admin blocks targeting admins and anyone inheriting from admin).\n\nSuperadmins can adjust this in Groups > Manage Groups by editing the 'Can Target' field.",
	},
	{
		q = "Where are ULX users, groups, bans, and configs saved?",
		a = "ULib manages users, groups, and bans—storing them in plain-text KeyValues files under garrysmod/data/ulib/ (users.txt, groups.txt, bans.txt) and/or Garry's Mod's SQLite database (sv.db) depending on your ULib version and configuration.\n\nULX configs, adverts, ban messages, and clientside XGUI preferences are stored under garrysmod/data/ulx/.\n\nAlways prefer editing via XGUI or ULX console commands while the server is running so changes are saved safely.",
	},
	{
		q = "I installed ULX/ULib from both Workshop and GitHub—why is it broken?",
		a = "Having both a Workshop collection entry and a manual folder in garrysmod/addons/ for ULX or ULib causes file load conflicts and broken XGUI menus.\n\nPick ONE installation method (either Workshop OR manual addons folder), remove the duplicate, and perform a full server restart.",
	},
	{
		q = "How do I customize XGUI's look, size, or theme?",
		a = "Go to Settings > Client > Appearance & Theme to switch between Dark, Midnight, Light, and Classic presets, pick a custom accent color, adjust window opacity, or select a dynamic window size.\n\nYou can also drag the bottom-right corner of XGUI to resize freely, then click 'Save Settings' in Client Settings.",
	},
	{
		q = "How do I get the fastest help in the Support Discord?",
		a = "Click 'Copy Debug Info' on the right and paste it into your Discord help post along with:\n1. What you were trying to do and what happened instead.\n2. Any red/blue Lua errors from your server or client console.\n3. If you are a Superadmin, run 'ulx debuginfo' to generate a detailed report in data/ulx/debuginfo.txt.",
	},
}

---------------------------------
-- Helper: Open URL or Right-Click Copy
---------------------------------
local function openOrCopyURL( url, btn )
	gui.OpenURL( url )
end

local function attachCopyMenu( pnl, url )
	pnl.OnMouseReleased = function( self, code )
		if code == MOUSE_RIGHT then
			local menu = DermaMenu()
			menu:SetSkin( xgui.settings.skin )
			menu:AddOption( "Open Link in Browser", function() gui.OpenURL( url ) end )
			menu:AddOption( "Copy URL to Clipboard", function() SetClipboardText( url ) end )
			menu:Open()
			return
		end
		if DButton.OnMouseReleased then
			DButton.OnMouseReleased( self, code )
		end
	end
end

---------------------------------
-- Right Column: Diagnostics & Credits
---------------------------------
local rightCol = xlib.makepanel{ dock = RIGHT, w = 275, dockmargin = { 10, 0, 0, 0 }, transparent = true, parent = support }

-- Diagnostics Card
local diagCard = xlib.makepanel{ dock = TOP, h = 212, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 12, 10, 12, 10 }, card = true, parent = rightCol }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "System Diagnostics", font = "XGUI_Header", parent = diagCard }

local diagList = xlib.makepanel{ dock = FILL, transparent = true, parent = diagCard }
local diagRows = {}

local function addDiagRow( key )
	local row = xlib.makepanel{ dock = TOP, h = 19, transparent = true, parent = diagList }
	xlib.makelabel{ dock = LEFT, w = 84, label = key .. ":", font = "XGUI_SmallBold", muted = true, parent = row }
	local valLbl = xlib.makelabel{ dock = FILL, label = "...", font = "XGUI_Small", parent = row }
	diagRows[key] = valLbl
end

addDiagRow( "ULX" )
addDiagRow( "ULib" )
addDiagRow( "Gamemode" )
addDiagRow( "Map" )
addDiagRow( "Your Group" )
addDiagRow( "XGUI Sync" )

local function getDiagnosticsTable()
	local ply = LocalPlayer()
	return {
		ulx = ULib and ULib.pluginVersionStr and ULib.pluginVersionStr( "ULX" ) or "Unknown",
		ulib = ULib and ULib.pluginVersionStr and ULib.pluginVersionStr( "ULib" ) or "Unknown",
		gamemode = ( GAMEMODE and GAMEMODE.Name or engine.ActiveGamemode() or "Unknown" ) .. " (" .. ( GAMEMODE and GAMEMODE.FolderName or "unknown" ) .. ")",
		map = game.GetMap() or "Unknown",
		players = tostring( #player.GetAll() ) .. " / " .. tostring( game.MaxPlayers() ),
		group = IsValid( ply ) and ply:GetUserGroup() or "user",
		sync = xgui.offlineMode and "Offline Mode" or ( xgui.isInstalled and "Connected" or "Not Initialized" ),
		resolution = tostring( ScrW() ) .. "x" .. tostring( ScrH() ),
	}
end

local diagBtns = xlib.makepanel{ dock = BOTTOM, h = 28, dockmargin = { 0, 6, 0, 0 }, transparent = true, parent = diagCard }

local btnCopyDiag = xlib.makebutton{ dock = LEFT, w = 122, h = 28, variant = "primary", font = "XGUI_SmallBold", label = "Copy Debug Info", tooltip = "Copies formatted system & ULX info for Discord support tickets", parent = diagBtns }
btnCopyDiag.DoClick = function( self )
	local d = getDiagnosticsTable()
	local summary = table.concat( {
		"```",
		"ULX Version: " .. d.ulx,
		"ULib Version: " .. d.ulib,
		"Gamemode: " .. d.gamemode,
		"Map: " .. d.map,
		"Players: " .. d.players,
		"Client Group: " .. d.group,
		"XGUI Status: " .. d.sync,
		"Resolution: " .. d.resolution,
		"```",
	}, "\n" )
	SetClipboardText( summary )
	self:SetText( "Copied!" )
	timer.Simple( 1.4, function()
		if IsValid( self ) then self:SetText( "Copy Debug Info" ) end
	end )
end

local btnDebugCmd = xlib.makebutton{ dock = RIGHT, w = 116, h = 28, font = "XGUI_SmallBold", label = "ulx debuginfo", tooltip = "Runs 'ulx debuginfo' on the server (Superadmin)", parent = diagBtns }
btnDebugCmd.DoClick = function()
	RunConsoleCommand( "ulx", "debuginfo" )
end

diagBtns.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	if btnDebugCmd:IsVisible() then
		local half = math.floor( ( w - 6 ) * 0.5 )
		btnCopyDiag:SetWide( half )
		btnDebugCmd:SetWide( w - half - 6 )
	else
		btnCopyDiag:SetWide( w )
	end
end

function support.refreshDiagnostics()
	local d = getDiagnosticsTable()
	if IsValid( diagRows["ULX"] ) then diagRows["ULX"]:SetText( d.ulx ) end
	if IsValid( diagRows["ULib"] ) then diagRows["ULib"]:SetText( d.ulib ) end
	if IsValid( diagRows["Gamemode"] ) then diagRows["Gamemode"]:SetText( d.gamemode ) end
	if IsValid( diagRows["Map"] ) then diagRows["Map"]:SetText( d.map .. " (" .. d.players .. ")" ) end
	if IsValid( diagRows["Your Group"] ) then diagRows["Your Group"]:SetText( d.group ) end
	if IsValid( diagRows["XGUI Sync"] ) then diagRows["XGUI Sync"]:SetText( d.sync ) end

	local canDebug = IsValid( LocalPlayer() ) and LocalPlayer():query( "ulx debuginfo" )
	btnDebugCmd:SetVisible( canDebug )
	diagBtns:InvalidateLayout( true )
end

-- Credits Card
local creditsCard = xlib.makepanel{ dock = FILL, dockpadding = { 12, 10, 12, 10 }, card = true, parent = rightCol }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Credits — Team Ulysses", font = "XGUI_Header", parent = creditsCard }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Click a developer to open their Steam profile (right-click to copy).", font = "XGUI_Small", muted = true, wrap = true, parent = creditsCard }

local creditsFooter = xlib.makelabel{ dock = BOTTOM, dockmargin = { 0, 6, 0, 0 }, label = "ulyssesmod.net  |  CC BY-NC-SA 3.0", font = "XGUI_Small", muted = true, align = 5, parent = creditsCard }
creditsFooter:SetMouseInputEnabled( true )
creditsFooter:SetCursor( "hand" )
creditsFooter.DoClick = function() gui.OpenURL( "https://ulyssesmod.net" ) end

local creditsScroll = xlib.makescrollpanel{ dock = FILL, parent = creditsCard }

for _, dev in ipairs( DEVELOPER_CREDITS ) do
	local devBtn = vgui.Create( "DButton", creditsScroll )
	devBtn:Dock( TOP )
	devBtn:SetTall( 46 )
	devBtn:DockMargin( 0, 0, 4, 6 )
	devBtn:SetText( "" )
	devBtn:SetTooltip( "Open " .. dev.name .. "'s Steam Profile\n" .. dev.url )
	devBtn._hoverFrac = 0

	devBtn.Paint = function( self, w, h )
		local th = xgui.theme.get()
		local target = self.Hovered and 1 or 0
		self._hoverFrac = Lerp( math.min( 1, FrameTime() * 14 ), self._hoverFrac or 0, target )

		local bg = xgui.theme.lerpColor( self._hoverFrac, th.surface, th.cardHover )
		local border = self.Hovered and th.accent or th.borderSubtle
		xgui.theme.drawOutlinedRoundedBox( 7, 0, 0, w, h, bg, border )

		-- Monogram badge
		draw.RoundedBox( 6, 8, 8, 30, 30, self.Hovered and th.accent or th.accentSoft )
		draw.SimpleText( dev.initials, "XGUI_SmallBold", 23, 23, self.Hovered and th.textOnAccent or th.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		-- Name & Role
		draw.SimpleText( dev.name, "XGUI_BodyBold", 46, 15, th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( dev.role, "XGUI_Small", 46, 32, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		-- Right chevron
		draw.SimpleText( ">", "XGUI_BodyBold", w - 12, h * 0.5, self.Hovered and th.accent or th.textDisabled, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
	end

	devBtn.DoClick = function()
		openOrCopyURL( dev.url, devBtn )
	end
	attachCopyMenu( devBtn, dev.url )
end

---------------------------------
-- Left / Main Column: Quick Links + Searchable FAQ
---------------------------------
local mainCol = xlib.makepanel{ dock = FILL, transparent = true, parent = support }

-- Quick Links Card
local linksCard = xlib.makepanel{ dock = TOP, h = 96, dockmargin = { 0, 0, 0, 10 }, dockpadding = { 12, 10, 12, 10 }, card = true, parent = mainCol }
local linksTitle = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Community & Official Resources", font = "XGUI_Header", parent = linksCard }
local linksSub = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Get live help on Discord, subscribe on Steam Workshop, or browse docs (right-click any button to copy URL).", font = "XGUI_Small", muted = true, wrap = true, parent = linksCard }

local linksWrap = xlib.makepanel{ dock = TOP, h = 30, transparent = true, parent = linksCard }
local linkButtons = {}

for _, link in ipairs( SUPPORT_LINKS ) do
	local btn = xlib.makebutton{
		w = 110,
		h = 28,
		label = link.label,
		icon = link.icon,
		variant = link.variant,
		font = link.variant == "primary" and "XGUI_SmallBold" or "XGUI_Small",
		tooltip = link.tooltip .. "\n" .. link.url,
		parent = linksWrap,
	}
	btn.DoClick = function()
		openOrCopyURL( link.url, btn )
	end
	attachCopyMenu( btn, link.url )
	table.insert( linkButtons, btn )
end

linksWrap.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local x, y = 0, 0
	local gap = 6
	local btnH = 28
	for _, btn in ipairs( linkButtons ) do
		surface.SetFont( btn:GetFont() )
		local tw = surface.GetTextSize( btn:GetText() )
		local bw = math.min( w, math.max( 96, tw + 44 ) )
		if x > 0 and x + bw > w then
			x = 0
			y = y + btnH + gap
		end
		btn:SetPos( x, y )
		btn:SetSize( bw, btnH )
		x = x + bw + gap
	end
	local neededH = y + btnH
	if self:GetTall() ~= neededH then
		self:SetTall( neededH )
	end
	local headerH = ( IsValid( linksTitle ) and linksTitle:GetTall() or 18 ) + ( IsValid( linksSub ) and linksSub:GetTall() or 16 ) + 32
	local cardH = neededH + headerH
	if linksCard:GetTall() ~= cardH then
		linksCard:SetTall( cardH )
	end
end

-- Searchable FAQ Card
local faqCard = xlib.makepanel{ dock = FILL, dockpadding = { 12, 10, 12, 10 }, card = true, parent = mainCol }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Frequently Asked Questions", font = "XGUI_Header", parent = faqCard }

local faqFilter = ""
support.faqSearch = xlib.makesearchbox{
	dock = TOP,
	h = 30,
	dockmargin = { 0, 0, 0, 8 },
	placeholder = "Search FAQ (Ctrl+F — e.g. superadmin, bind, immunity, workshop)...",
	parent = faqCard,
	onSearch = function( val )
		faqFilter = string.lower( string.Trim( val or "" ) )
		support.populateFAQ()
	end,
}
support.xguiSearchBox = support.faqSearch

support.faqList = xlib.makelistlayout{ dock = FILL, spacing = 6, parent = faqCard }

function support.populateFAQ()
	support.faqList:Clear()
	local matches = 0

	for idx, item in ipairs( FAQ_ITEMS ) do
		local show = ( faqFilter == "" )
			or string.find( string.lower( item.q ), faqFilter, 1, true )
			or string.find( string.lower( item.a ), faqFilter, 1, true )

		if show then
			matches = matches + 1
			local body = xlib.makepanel{ dockpadding = { 10, 8, 10, 10 } }
			local ansLbl = xlib.makelabel{ dock = TOP, label = item.a, font = "XGUI_Body", wrap = true, parent = body }
			body.PerformLayout = function( self, w, h )
				if IsValid( ansLbl ) then
					local targetH = math.max( 30, ansLbl:GetTall() + 18 )
					if self:GetTall() ~= targetH then
						self:SetTall( targetH )
						if IsValid( self:GetParent() ) then
							self:GetParent():InvalidateLayout()
						end
					end
				end
			end
			body:SetTall( 60 )

			local cat = xlib.makecat{
				label = item.q,
				contents = body,
				expanded = ( faqFilter ~= "" or idx == 1 ),
				headerheight = 28,
				parent = xgui.null,
			}
			cat:DockMargin( 0, 0, 0, 6 )
			support.faqList:Add( cat )
		end
	end

	if matches == 0 then
		support.faqList:Add( xlib.makelabel{
			dockmargin = { 6, 14, 6, 6 },
			label = "No FAQ topics matched \"" .. faqFilter .. "\". Try asking in our Support Discord above!",
			font = "XGUI_Body",
			muted = true,
			wrap = true,
		} )
	end

	support.faqList:InvalidateLayout( true )
end

-- Responsive column scaling on small displays
support.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local rw = math.Clamp( math.floor( w * 0.34 ), 205, 290 )
	if rightCol:GetWide() ~= rw then rightCol:SetWide( rw ) end
end

support.populateFAQ()
support.refreshDiagnostics()

xgui.hookEvent( "onOpen", nil, support.refreshDiagnostics, "supportRefreshDiagnostics" )
xgui.hookEvent( "onProcessModules", nil, support.refreshDiagnostics, "supportRefreshPermissions" )
hook.Add( "UCLChanged", "xgui_SupportRefreshDiag", support.refreshDiagnostics )

xgui.addModule( "Support", support, "icon16/help.png", nil, "FAQ, Discord support, Workshop links, diagnostics, and credits" )
