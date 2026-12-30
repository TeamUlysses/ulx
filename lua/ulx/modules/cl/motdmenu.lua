ulx.motdmenu_exists = true

local mode
local url

local activeMotdWindow

hook.Add( "OnPauseMenuShow", "ULX_MOTD_EscapeToClose", function()
	if IsValid( activeMotdWindow ) and activeMotdWindow:IsVisible() then
		activeMotdWindow:Remove()
		activeMotdWindow = nil
		return false
	end
end )

function ulx.showMotdMenu( steamid )
	if mode == nil then
		return -- No data provided
	end

	if IsValid( activeMotdWindow ) then
		activeMotdWindow:Remove()
	end

	local function getMotdTheme()
		if xgui and xgui.theme and xgui.theme.get then
			return xgui.theme.get()
		end
		return {
			bgWindow = Color( 19, 23, 32, 248 ),
			headerWindow = Color( 22, 27, 38, 250 ),
			surface = Color( 26, 32, 44 ),
			button = Color( 40, 49, 66 ),
			buttonHover = Color( 52, 63, 84 ),
			border = Color( 49, 60, 82 ),
			borderSubtle = Color( 36, 44, 60 ),
			text = Color( 241, 245, 249 ),
			textMuted = Color( 148, 163, 184 ),
			accent = Color( 56, 189, 248 ),
			accentHover = Color( 74, 207, 255 ),
			textOnAccent = Color( 15, 23, 42 ),
			danger = Color( 239, 68, 68 ),
		}
	end

	local winW = ScrW() > 680 and math.floor( ScrW() * 0.86 ) or math.min( 640, ScrW() - 20 )
	local winH = ScrH() > 520 and math.floor( ScrH() * 0.86 ) or math.min( 480, ScrH() - 20 )

	local window = vgui.Create( "EditablePanel" )
	activeMotdWindow = window
	window:SetSize( winW, winH )
	window:Center()
	window:SetVisible( true )
	window:MakePopup()
	window:SetAlpha( 0 )
	window:AlphaTo( 255, 0.16, 0 )

	local titleFont = ( xgui and xgui.theme ) and "XGUI_Title" or "DermaLarge"
	local smallFont = ( xgui and xgui.theme ) and "XGUI_Small" or "DermaDefault"
	local btnFont = ( xgui and xgui.theme ) and "XGUI_BodyBold" or "DermaDefaultBold"

	window.Paint = function( self, w, h )
		local th = getMotdTheme()
		draw.RoundedBox( 12, 0, 0, w, h, th.border )
		draw.RoundedBox( 11, 1, 1, w - 2, h - 2, th.bgWindow )
	end

	window.OnKeyCodePressed = function( self, code )
		if code == KEY_ESCAPE then
			gui.HideGameUI()
			self:Remove()
		end
	end

	-- Top Header Bar
	local header = vgui.Create( "DPanel", window )
	header:Dock( TOP )
	header:SetTall( 46 )
	local hostTitle = GetHostName()
	header.Paint = function( self, w, h )
		local th = getMotdTheme()
		draw.RoundedBoxEx( 11, 1, 1, w - 2, h - 1, th.headerWindow, true, true, false, false )
		surface.SetDrawColor( th.borderSubtle )
		surface.DrawRect( 1, h - 1, w - 2, 1 )

		draw.RoundedBox( 6, 14, 11, 24, 24, th.accent )
		draw.SimpleText( "U", btnFont, 26, 23, th.textOnAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( "Message of the Day", titleFont, 48, 17, th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( hostTitle, smallFont, 48, 34, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	local closeX = vgui.Create( "DButton", header )
	closeX:Dock( RIGHT )
	closeX:SetWide( 34 )
	closeX:DockMargin( 4, 8, 10, 8 )
	closeX:SetText( "" )
	closeX:SetTooltip( "Close MOTD (ESC)" )
	closeX.Paint = function( self, w, h )
		local th = getMotdTheme()
		if self.Hovered then draw.RoundedBox( 6, 0, 0, w, h, th.danger ) end
		local col = self.Hovered and Color( 255, 255, 255 ) or th.textMuted
		surface.SetDrawColor( col )
		local cx, cy = math.floor( w * 0.5 ), math.floor( h * 0.5 )
		surface.DrawLine( cx - 5, cy - 5, cx + 5, cy + 5 )
		surface.DrawLine( cx - 4, cy - 5, cx + 6, cy + 5 )
		surface.DrawLine( cx + 5, cy - 5, cx - 5, cy + 5 )
		surface.DrawLine( cx + 4, cy - 5, cx - 6, cy + 5 )
	end
	closeX.DoClick = function() window:Remove() end

	local targetUrl
	if mode ~= "1" and mode ~= "2" and url then
		targetUrl = string.gsub( url, "%%curmap%%", game.GetMap() )
		targetUrl = string.gsub( targetUrl, "%%steamid%%", steamid or "" )

		local openBrowserBtn = vgui.Create( "DButton", header )
		openBrowserBtn:Dock( RIGHT )
		openBrowserBtn:SetWide( 126 )
		openBrowserBtn:DockMargin( 4, 10, 6, 10 )
		openBrowserBtn:SetText( "" )
		openBrowserBtn:SetTooltip( targetUrl )
		openBrowserBtn.Paint = function( self, w, h )
			local th = getMotdTheme()
			local bg = self.Hovered and th.buttonHover or th.button
			draw.RoundedBox( 6, 0, 0, w, h, bg )
			draw.SimpleText( "Open in Browser", smallFont, w * 0.5, h * 0.5, th.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		openBrowserBtn.DoClick = function()
			gui.OpenURL( targetUrl )
		end
	end

	-- Bottom Footer Bar
	local footer = vgui.Create( "DPanel", window )
	footer:Dock( BOTTOM )
	footer:SetTall( 52 )
	footer.Paint = function( self, w, h )
		local th = getMotdTheme()
		draw.RoundedBoxEx( 11, 1, 0, w - 2, h - 1, th.headerWindow, false, false, true, true )
		surface.SetDrawColor( th.borderSubtle )
		surface.DrawRect( 1, 0, w - 2, 1 )
		draw.SimpleText( "Press ESC or click Close to dismiss", smallFont, 16, h * 0.5, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	local closeBtn = vgui.Create( "DButton", footer )
	closeBtn:Dock( RIGHT )
	closeBtn:SetWide( 118 )
	closeBtn:DockMargin( 0, 10, 14, 10 )
	closeBtn:SetText( "" )
	closeBtn.Paint = function( self, w, h )
		local th = getMotdTheme()
		local bg = self.Hovered and th.accentHover or th.accent
		draw.RoundedBox( 6, 0, 0, w, h, bg )
		draw.SimpleText( "Close", btnFont, w * 0.5, h * 0.5, th.textOnAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	closeBtn.DoClick = function() window:Remove() end

	-- HTML Container
	local htmlWrap = vgui.Create( "DPanel", window )
	htmlWrap:Dock( FILL )
	htmlWrap:DockMargin( 10, 10, 10, 10 )
	htmlWrap:DockPadding( 1, 1, 1, 1 )
	htmlWrap.Paint = function( self, w, h )
		local th = getMotdTheme()
		draw.RoundedBox( 6, 0, 0, w, h, th.borderSubtle )
	end

	local html = vgui.Create( "DHTML", htmlWrap )
	--html:SetAllowLua( true ) -- Too much of a security risk for us to enable. Feel free to uncomment if you know what you're doing.
	html:Dock( FILL )

	if mode == "1" then -- file
		html:SetHTML( ULib.fileRead( "data/ulx_motd.txt" ) or "" )
	elseif mode == "2" then -- generator
		html:SetHTML( ulx.generateMotdHTML() or "" )
	elseif targetUrl then -- URL
		html:OpenURL( targetUrl )
	end
end

function ulx.rcvMotd( mode_, data )
	mode = mode_
	if mode == "1" then -- file
		ULib.fileWrite( "data/ulx_motd.txt", data )
	elseif mode == "2" then -- generator
		ulx.motdSettings = data
	else -- URL
		if data:find( "://", 1, true ) then
			url = data
		else
			url = "http://" .. data
		end
	end
end

local template_header = [[
<html>
	<head>
		<style>
			body {
				padding: 0;
				margin: 0;
				height: 100%;
				font-family: {{style.fonts.regular.family}};
				font-size: {{style.fonts.regular.size}};
				font-weight: {{style.fonts.regular.weight}};
				color: {{style.colors.text_color}};
				background-color: {{style.colors.background_color}};
			}
			h1 {
				font-family: {{style.fonts.server_name.family}};
				font-size: {{style.fonts.server_name.size}};
				font-weight: {{style.fonts.server_name.weight}};
			}
			h2 {
				font-family: {{style.fonts.section_title.family}};
				font-size: {{style.fonts.section_title.size}};
				font-weight: {{style.fonts.section_title.weight}};
				color: {{style.colors.section_text_color}};
			}
			h3 {
				font-family: {{style.fonts.subtitle.family}};
				font-size: {{style.fonts.subtitle.size}};
				font-weight: {{style.fonts.subtitle.weight}};
			}
			p {
				padding-left: 20px;
			}
			ul, ol {
				padding-left: 40px;
			}
			.container {
				min-height: 100%;
				position: relative;
			}
			.header, .footer {
				width: 100%;
				text-align: center;
				background-color: {{style.colors.header_color}};
				color: {{style.colors.header_text_color}};
			}
			.header {
				padding: 20px 0;
				border-bottom: {{style.borders.border_thickness}} solid {{style.borders.border_color}};
			}
			.footer {
				position:absolute;
				bottom:0;
				border-top: {{style.borders.border_thickness}} solid {{style.borders.border_color}};
				height: 68px;
			}
			.page {
				width: 90%;
				margin: 0px auto;
				padding: 10px;
				text-align: left;
				padding-bottom: 68px;
			}
			.section {
				margin-bottom: 32px;
			}
		</style>
	</head>
	<body>
		<div class="container">
			<div class="header">
				<h1>%hostname%</h1>
				<h3>{{info.description}}</h3>
			</div>
			<div class="page">
]]

local template_section = [[
				<div class="section">
					<h2>%title%</h2>
					%content%
				</div>
]]

local template_section_p = [[
					<p>
						%items%
					</p>
]]

local template_section_ol = [[
					<ol>
						%items%
					</ol>
]]

local template_section_ul = [[
					<ul>
						%items%
					</ul>
]]

local template_item_li = [[
						<li>%content%</li>
]]

local template_item_br = [[
						%content%</br>
]]

local template_item_addon = [[
						<li><b>%title%</b> by %author%</li>
]]

local template_item_workshop = [[
						<li><b>%title%</b> - <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=%workshop_id%">View on Workshop</a></li>
]]

local template_footer = [[
			</div>
			<div class="footer">
				<h3>Powered by ULX</h3>
			</div>
		</div>
	</body>
</html>
]]

local template_error = [[
<html>
	<head>
	</head>
	<body style="background-color: white">
		<div class="footer">
			<h3>ULX: MOTD Generator error. Could not parse settings file.</h3>
		</div>
	</body>
</html>
]]

local function escape(str)
	return (str:gsub("<", "&lt;"):gsub(">", "&gt;")) -- Wrapped in parenthesis so we ignore other return vals
end

local function renderItemTemplate(items, template)
	local output = ""
	for i=1, #items do
		output = output .. string.gsub( template, "%%content%%", escape(items[i] or ""))
	end
	return output
end

local function renderMods()
	local output = ""
	for a=1, #ulx.motdSettings.addons do
		local addon = ulx.motdSettings.addons[a]
		if addon.workshop_id then
			local item = string.gsub( template_item_workshop, "%%title%%", escape(addon.title) )
			output = output .. string.gsub( item, "%%workshop_id%%", escape(addon.workshop_id or "") )
		else
			local item = string.gsub( template_item_addon, "%%title%%", escape(addon.title or "") )
			output = output .. string.gsub( item, "%%author%%", escape(addon.author or "") )
		end
	end

	return output
end

function ulx.generateMotdHTML()
	if ulx.motdSettings == nil or ulx.motdSettings.info == nil then return template_error end

	local header = string.gsub( template_header, "%%hostname%%", escape(GetHostName() or "") )
	header = string.gsub( header, "{{(.-)}}", function(a)
		local success, value = ULib.findVar(a, ulx.motdSettings)
		return escape( value or "")
	end )

	local body = ""

	for i=1, #ulx.motdSettings.info do
		local data = ulx.motdSettings.info[i]
		local content = ""

		if data.type == "text" then
			content = string.gsub( template_section_p, "%%items%%", renderItemTemplate(data.contents, template_item_br) )

		elseif data.type == "ordered_list" then
			content = string.gsub( template_section_ol, "%%items%%", renderItemTemplate(data.contents, template_item_li) )

		elseif data.type == "list" then
			content = string.gsub( template_section_ul, "%%items%%", renderItemTemplate(data.contents, template_item_li) )

		elseif data.type == "mods" then
			content = string.gsub( template_section_ul, "%%items%%", renderMods() )

		elseif data.type == "admins" then
			local users = {}
			for g=1, #data.contents do
				local group = data.contents[g]
				if ulx.motdSettings.admins[group] then
					for u=1, #ulx.motdSettings.admins[group] do
						table.insert( users, ulx.motdSettings.admins[group][u] )
					end
				end
			end
			table.sort( users )
			content = string.gsub( template_section_ul, "%%items%%", renderItemTemplate(users, template_item_li) )
		end

		local section = string.gsub( template_section, "%%title%%", escape(data.title or "") )
		body = body .. string.gsub( section, "%%content%%", content )
	end

	return string.format( "%s%s%s", header, body, template_footer )
end
