--xgui_helpers -- by Stickly Man! (Modernized Shell, Legacy Wrapper & Responsive ULib Controls)
--A set of generic functions to help with various XGUI-related things.

function xgui.load_helpers()
	--These handle keyboard focus for textboxes within XGUI.
	local function getKeyboardFocus( pnl )
		if IsValid( xgui.anchor ) and ( pnl:HasParent( xgui.anchor ) or ( IsValid( xgui.base ) and pnl:HasParent( xgui.base ) ) ) then
			xgui.anchor:SetKeyboardInputEnabled( true )
		end
		if pnl.selectAll then
			pnl:SelectAllText()
		end
	end
	hook.Add( "OnTextEntryGetFocus", "XGUI_GetKeyboardFocus", getKeyboardFocus )

	local function loseKeyboardFocus( pnl )
		if IsValid( xgui.anchor ) and ( pnl:HasParent( xgui.anchor ) or ( IsValid( xgui.base ) and pnl:HasParent( xgui.base ) ) ) then
			xgui.anchor:SetKeyboardInputEnabled( false )
		end
	end
	hook.Add( "OnTextEntryLoseFocus", "XGUI_LoseKeyboardFocus", loseKeyboardFocus )

	--------------------------------------------------
	-- Keyboard Ergonomics: ESC-to-close & Ctrl+F Search
	--------------------------------------------------
	function xgui.focusActiveSearch()
		if not IsValid( xgui.base ) then return end
		local tab = xgui.base:GetActiveTab()
		if not IsValid( tab ) then return end
		local pnl = tab._originalPanel or tab:GetPanel()
		if not IsValid( pnl ) then return end

		local searchBox = pnl.xguiSearchBox
		if not IsValid( searchBox ) and tab:GetValue() == "Settings" and IsValid( xgui.settings_tabs ) then
			local stab = xgui.settings_tabs:GetActiveTab()
			if IsValid( stab ) then
				local spnl = stab._originalPanel or stab:GetPanel()
				if IsValid( spnl ) then
					searchBox = spnl.xguiSearchBox
				end
			end
		end

		if IsValid( searchBox ) and IsValid( searchBox.TextEntry ) then
			xgui.anchor:SetKeyboardInputEnabled( true )
			searchBox.TextEntry:RequestFocus()
			searchBox.TextEntry:SelectAllText()
		end
	end

	hook.Add( "OnPauseMenuShow", "XGUI_EscapeToClose", function()
		if not IsValid( xgui.anchor ) or not xgui.anchor:IsVisible() then return end
		local focused = vgui.GetKeyboardFocus()
		if IsValid( focused ) and focused:HasParent( xgui.anchor ) then
			focused:KillFocus()
			xgui.anchor:SetKeyboardInputEnabled( false )
			return false
		end
		xgui.hide()
		return false
	end )

	local ctrlFDown = false
	hook.Add( "Think", "XGUI_Shortcuts", function()
		if not IsValid( xgui.anchor ) or not xgui.anchor:IsVisible() then
			ctrlFDown = false
			return
		end
		local holding = input.IsKeyDown( KEY_F ) and ( input.IsKeyDown( KEY_LCONTROL ) or input.IsKeyDown( KEY_RCONTROL ) )
		if holding and not ctrlFDown then
			ctrlFDown = true
			xgui.focusActiveSearch()
		elseif not holding then
			ctrlFDown = false
		end
	end )

	--------------------------------------------------
	-- Shared Player/Steam Context Menu Helper
	--------------------------------------------------
	function xgui.addPlayerContextMenu( menu, name, steamID, steamID64 )
		if not IsValid( menu ) then return end
		if name and name ~= "" then
			menu:AddOption( "Copy Name", function()
				SetClipboardText( tostring( name ) )
			end ):SetIcon( "icon16/page_copy.png" )
		end

		local hasValidSid = steamID and steamID ~= "" and steamID ~= "BOT" and steamID ~= "NULL"
		if hasValidSid then
			menu:AddOption( "Copy SteamID (" .. steamID .. ")", function()
				SetClipboardText( tostring( steamID ) )
			end ):SetIcon( "icon16/key.png" )

			local sid64 = steamID64
			if ( not sid64 or sid64 == "" or sid64 == "0" ) and util.SteamIDTo64 then
				sid64 = util.SteamIDTo64( steamID )
			end
			if sid64 and sid64 ~= "" and sid64 ~= "0" then
				menu:AddOption( "Copy SteamID64", function()
					SetClipboardText( tostring( sid64 ) )
				end ):SetIcon( "icon16/vcard.png" )
				menu:AddOption( "Open Steam Profile", function()
					gui.OpenURL( "https://steamcommunity.com/profiles/" .. tostring( sid64 ) )
				end ):SetIcon( "icon16/world_go.png" )
			end
		end
	end

	--------------------------------------------------
	-- Helper to wrap non-responsive legacy modules
	-- in a centered classic-sized container (584x368)
	--------------------------------------------------
	function xgui.wrapLegacyPanel( parent, panel, legacyW, legacyH )
		legacyW = legacyW or 584
		legacyH = legacyH or 368

		local wrapper = vgui.Create( "DScrollPanel", parent )
		wrapper:Dock( FILL )
		wrapper.isLegacyWrapper = true
		wrapper.wrappedPanel = panel
		xlib.styleScrollBar( wrapper:GetVBar() )

		local canvas = vgui.Create( "DPanel", wrapper )
		canvas:SetPaintBackground( false )
		canvas.Paint = function() end
		wrapper:AddItem( canvas )

		local frameCard = vgui.Create( "DPanel", canvas )
		frameCard:SetSize( legacyW + 16, legacyH + 40 )
		frameCard.Paint = function( self, w, h )
			local th = xgui.theme.get()
			xgui.theme.drawOutlinedRoundedBox( 8, 0, 0, w, h, th.card, th.borderSubtle )
			draw.SimpleText( "Compatibility View (Classic Layout)", "XGUI_Small", 12, 12, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			surface.SetDrawColor( th.borderSubtle )
			surface.DrawRect( 1, 24, w - 2, 1 )
		end

		local inner = vgui.Create( "DPanel", frameCard )
		inner:SetPos( 8, 30 )
		inner:SetSize( legacyW, legacyH )
		inner:SetPaintBackground( false )
		inner.Paint = function() end

		panel:SetParent( inner )
		panel:Dock( NODOCK )
		panel:SetPos( 0, 0 )
		panel:SetSize( legacyW, legacyH )
		panel:SetVisible( true )

		local oldPerform = wrapper.PerformLayout
		wrapper.PerformLayout = function( self, w, h )
			if oldPerform then oldPerform( self, w, h ) end
			local cw, ch = frameCard:GetSize()
			local availW = math.max( cw, w - ( self.VBar and self.VBar.Enabled and 10 or 0 ) )
			local availH = math.max( ch, h )
			canvas:SetSize( availW, availH )
			frameCard:SetPos( math.max( 0, math.floor( ( availW - cw ) * 0.5 ) ), math.max( 0, math.floor( ( availH - ch ) * 0.5 ) ) )
		end

		return wrapper
	end

	---------------------------------
	--Code for creating the XGUI base
	---------------------------------
	function xgui.makeXGUIbase()
		local winW, winH = xgui.theme.getWindowSize()
		local sidebarW = winW < 840 and 150 or 190
		local headerH = 48

		xgui.anchor = xlib.makeXpanel{ w = winW, h = winH, x = ScrW() / 2 - winW / 2, y = ScrH() / 2 - winH / 2 }
		xgui.anchor:SetVisible( false )
		xgui.anchor:SetKeyboardInputEnabled( false )
		xgui.anchor:SetAlpha( 0 )
		xgui.anchor.Paint = function( self, w, h )
			hook.Call( "XLIBDoAnimation" )
			local th = xgui.theme.get()
			-- Outer border + main window background
			draw.RoundedBox( 12, 0, 0, w, h, th.border )
			draw.RoundedBox( 11, 1, 1, w - 2, h - 2, th.bgWindow )
		end

		-- Bottom Status / Version Infobar (full-width across bottom, matching classic ULX layout)
		xgui.infobar = vgui.Create( "DPanel", xgui.anchor )
		xgui.infobar:Dock( BOTTOM )
		xgui.infobar:SetTall( 28 )
		local infoFullText = string.format( "ULX Admin Mod :: XGUI - Team Ulysses  |  ULX %s  |  ULib %s", ULib.pluginVersionStr( "ULX" ), ULib.pluginVersionStr( "ULib" ) )
		local infoShortText = string.format( "ULX %s  |  ULib %s", ULib.pluginVersionStr( "ULX" ), ULib.pluginVersionStr( "ULib" ) )
		xgui.infobar.Paint = function( self, w, h )
			local th = xgui.theme.get()
			draw.RoundedBoxEx( 11, 1, 0, w - 2, h - 1, th.headerWindow, false, false, true, true )
			surface.SetDrawColor( th.borderSubtle )
			surface.DrawRect( 1, 0, w - 2, 1 )
			local txt = w < 720 and infoShortText or infoFullText
			draw.SimpleText( txt, "XGUI_Small", 14, h * 0.5, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end

		-- Bottom-Right Corner Drag-Resize Handle
		local resizeGrip = vgui.Create( "DPanel", xgui.infobar )
		resizeGrip:Dock( RIGHT )
		resizeGrip:SetWide( 22 )
		resizeGrip:SetCursor( "sizenwse" )
		resizeGrip:SetTooltip( "Drag to resize window" )
		resizeGrip.Paint = function( self, w, h )
			local th = xgui.theme.get()
			local col = ( self.Hovered or self._resizing ) and th.accent or th.textDisabled
			surface.SetDrawColor( col )
			surface.DrawLine( w - 12, h - 5, w - 5, h - 12 )
			surface.DrawLine( w - 8, h - 5, w - 5, h - 8 )
			surface.DrawLine( w - 16, h - 5, w - 5, h - 16 )
		end
		resizeGrip.OnMousePressed = function( self, code )
			if code ~= MOUSE_LEFT then return end
			local mx, my = gui.MousePos()
			local aw, ah = xgui.anchor:GetSize()
			self._resizing = true
			self._startMX = mx
			self._startMY = my
			self._startW = aw
			self._startH = ah
			self:MouseCapture( true )
		end
		resizeGrip.OnMouseReleased = function( self, code )
			if not self._resizing then return end
			self._resizing = false
			self:MouseCapture( false )
			local aw, ah = xgui.anchor:GetSize()
			xgui.settings.windowSize = "custom"
			xgui.settings.customSize = { w = aw, h = ah }
			hook.Run( "XGUIWindowResized", aw, ah )
		end
		resizeGrip.OnCursorMoved = function( self )
			if not self._resizing then return end
			local mx, my = gui.MousePos()
			local ax, ay = xgui.anchor:GetPos()
			local minW = math.min( xgui.theme.MIN_WIN_W, ScrW() - 24 )
			local minH = math.min( xgui.theme.MIN_WIN_H, ScrH() - 24 )
			local maxW = math.max( minW, ScrW() - ax - 4 )
			local maxH = math.max( minH, ScrH() - ay - 4 )
			local nw = math.Clamp( self._startW + ( mx - self._startMX ), minW, maxW )
			local nh = math.Clamp( self._startH + ( my - self._startMY ), minH, maxH )
			xgui.anchor:SetSize( nw, nh )
			xgui.anchor:InvalidateLayout( true )
		end

		xgui.thetime = xlib.makelabel{ dock = RIGHT, dockmargin = { 0, 0, 6, 0 }, label = "", font = "XGUI_SmallBold", muted = true, align = 6, parent = xgui.infobar }
		xgui.thetime.check = function()
			if not IsValid( xgui.thetime ) then return end
			xgui.thetime:SetText( os.date( "%I:%M:%S %p" ) )
			xgui.thetime:SizeToContents()
			timer.Simple( 1, xgui.thetime.check )
		end
		xgui.thetime.check()

		-- Left Sidebar
		local sidebar = vgui.Create( "DPanel", xgui.anchor )
		sidebar:Dock( LEFT )
		sidebar:SetWide( sidebarW )
		sidebar.Paint = function( self, w, h )
			local th = xgui.theme.get()
			draw.RoundedBoxEx( 11, 1, 1, w - 1, h - 1, th.sidebarWindow, true, false, false, false )
			surface.SetDrawColor( th.borderSubtle )
			surface.DrawRect( w - 1, 1, 1, h - 1 )
		end
		xgui.sidebar = sidebar

		-- Adapt sidebar width on compact / small displays
		local oldAnchorLayout = xgui.anchor.PerformLayout
		xgui.anchor.PerformLayout = function( self, w, h )
			if oldAnchorLayout then oldAnchorLayout( self, w, h ) end
			if IsValid( xgui.sidebar ) then
				local targetSW = w < 820 and 148 or 190
				if xgui.sidebar:GetWide() ~= targetSW then
					xgui.sidebar:SetWide( targetSW )
				end
			end
		end

		-- Brand header inside sidebar
		local brand = vgui.Create( "DPanel", sidebar )
		brand:Dock( TOP )
		brand:SetTall( 64 )
		brand.Paint = function( self, w, h )
			local th = xgui.theme.get()
			-- Accent emblem
			draw.RoundedBox( 8, 14, 14, 34, 34, th.accent )
			draw.SimpleText( "U", "XGUI_Brand", 31, 31, th.textOnAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			draw.SimpleText( "ULX", "XGUI_Brand", 58, 22, th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( "Admin Panel", "XGUI_Small", 58, 41, th.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

			surface.SetDrawColor( th.borderSubtle )
			surface.DrawRect( 12, h - 1, w - 24, 1 )
		end

		-- Dragging support on brand + top header
		local function enableWindowDrag( pnl )
			pnl.OnMousePressed = function( self, code )
				if code ~= MOUSE_LEFT then return end
				local mx, my = gui.MousePos()
				local ax, ay = xgui.anchor:GetPos()
				self._dragOffX = mx - ax
				self._dragOffY = my - ay
				self._dragging = true
				self:MouseCapture( true )
			end
			pnl.OnMouseReleased = function( self, code )
				if not self._dragging then return end
				self._dragging = false
				self:MouseCapture( false )
			end
			pnl.OnCursorMoved = function( self )
				if not self._dragging then return end
				local mx, my = gui.MousePos()
				local aw, ah = xgui.anchor:GetSize()
				local nx = math.Clamp( mx - self._dragOffX, 0, ScrW() - aw )
				local ny = math.Clamp( my - self._dragOffY, 0, ScrH() - ah )
				xgui.x, xgui.y = nx, ny
				xgui.anchor:SetPos( nx, ny )
			end
		end
		enableWindowDrag( brand )

		-- Sidebar Navigation Scroller
		local navScroll = vgui.Create( "DScrollPanel", sidebar )
		navScroll:Dock( FILL )
		navScroll:DockMargin( 8, 10, 8, 8 )
		xlib.styleScrollBar( navScroll:GetVBar() )

		-- Sidebar Footer (User group badge)
		local groupFooter = vgui.Create( "DPanel", sidebar )
		groupFooter:Dock( BOTTOM )
		groupFooter:SetTall( 42 )
		groupFooter.Paint = function( self, w, h )
			local th = xgui.theme.get()
			surface.SetDrawColor( th.borderSubtle )
			surface.DrawRect( 12, 0, w - 24, 1 )

			local groupName = IsValid( LocalPlayer() ) and LocalPlayer():GetUserGroup() or "user"
			draw.RoundedBox( 5, 12, 10, w - 24, 22, th.accentSoft )
			draw.SimpleText( "Group: " .. groupName, "XGUI_SmallBold", 20, 21, th.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end

		-- Right Main Container
		local rightContainer = vgui.Create( "DPanel", xgui.anchor )
		rightContainer:Dock( FILL )
		rightContainer:SetPaintBackground( false )
		rightContainer.Paint = function() end

		-- Top Header Bar
		local header = vgui.Create( "DPanel", rightContainer )
		header:Dock( TOP )
		header:SetTall( headerH )
		header.Paint = function( self, w, h )
			local th = xgui.theme.get()
			draw.RoundedBoxEx( 11, 0, 1, w - 1, h - 1, th.headerWindow, false, true, false, false )
			surface.SetDrawColor( th.borderSubtle )
			surface.DrawRect( 0, h - 1, w - 1, 1 )

			local title = "ULX Menu"
			if xgui.base and xgui.base:GetActiveTab() then
				title = xgui.base:GetActiveTab():GetValue() or title
			end
			draw.SimpleText( title, "XGUI_Title", 18, h * 0.5, th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		enableWindowDrag( header )
		xgui.header = header

		-- Header Close Button
		local closeBtn = vgui.Create( "DButton", header )
		closeBtn:Dock( RIGHT )
		closeBtn:SetWide( 34 )
		closeBtn:DockMargin( 4, 8, 10, 8 )
		closeBtn:SetText( "" )
		closeBtn:SetTooltip( "Close XGUI" )
		closeBtn.Paint = function( self, w, h )
			local th = xgui.theme.get()
			if self.Hovered then
				draw.RoundedBox( 6, 0, 0, w, h, self.Depressed and th.dangerHover or th.danger )
			end
			local col = self.Hovered and Color( 255, 255, 255 ) or th.textMuted
			surface.SetDrawColor( col )
			local cx, cy = math.floor( w * 0.5 ), math.floor( h * 0.5 )
			local s = 5
			surface.DrawLine( cx - s, cy - s, cx + s, cy + s )
			surface.DrawLine( cx - s + 1, cy - s, cx + s + 1, cy + s )
			surface.DrawLine( cx + s, cy - s, cx - s, cy + s )
			surface.DrawLine( cx + s - 1, cy - s, cx - s - 1, cy + s )
		end
		closeBtn.DoClick = function()
			xgui.hide()
		end

		-- Quick Theme Mode Toggle Button (Dark <-> Light)
		local themeBtn = vgui.Create( "DButton", header )
		themeBtn:Dock( RIGHT )
		themeBtn:SetWide( 82 )
		themeBtn:DockMargin( 4, 10, 4, 10 )
		themeBtn:SetText( "" )
		themeBtn:SetTooltip( "Quick toggle Dark / Light theme" )
		themeBtn.Paint = function( self, w, h )
			local th = xgui.theme.get()
			local bg = self.Hovered and th.buttonHover or th.button
			xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, th.borderSubtle )
			local lbl = th.isLight and "Dark Mode" or "Light Mode"
			draw.SimpleText( lbl, "XGUI_SmallBold", w * 0.5, h * 0.5, th.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		themeBtn.DoClick = function()
			local th = xgui.theme.get()
			local nextPreset = th.isLight and "dark" or "light"
			xgui.theme.setPreset( nextPreset, false )
		end

		-- Inline Data Sync Progress Bar
		xgui.chunkbox = xlib.makeprogressbar{ w = 220, h = 24, visible = false, skin = xgui.settings.skin, parent = header }
		xgui.chunkbox:Dock( RIGHT )
		xgui.chunkbox:DockMargin( 0, 12, 10, 12 )
		function xgui.chunkbox:Progress( datatype )
			self.value = self.value + 1
			self:SetFraction( self.value / self.max )
			self.Label:SetText( "Syncing " .. datatype .. " (" .. string.format( "%.0f", ( self.value / self.max ) * 100 ) .. "%)" )
			if self.value == self.max then
				xgui.dataInitialized = true
				xgui.expectingdata = nil
				self.Label:SetText( "Finalizing..." )
				xgui.queueFunctionCall( xgui.chunkbox.SetVisible, "chunkbox", xgui.chunkbox, false )
				RunConsoleCommand( "_xgui", "dataComplete" )
			end
		end

		-- Modern Sidebar-backed xgui.base (100% DPropertySheet API compatible)
		local contentHost = vgui.Create( "DPanel", rightContainer )
		contentHost:Dock( FILL )
		contentHost:DockPadding( 12, 12, 12, 12 )
		contentHost:SetPaintBackground( false )
		contentHost.Paint = function() end

		xgui.base = contentHost
		xgui.base.Items = {}
		xgui.base.m_pActiveTab = nil

		function xgui.base:GetActiveTab()
			return self.m_pActiveTab
		end

		function xgui.base:Clear()
			for _, sheet in ipairs( self.Items ) do
				if IsValid( sheet.OriginalPanel ) then
					sheet.OriginalPanel:SetParent( xgui.null )
					sheet.OriginalPanel:SetVisible( false )
				end
				if IsValid( sheet.Wrapper ) then
					sheet.Wrapper:Remove()
				end
				if IsValid( sheet.Tab ) then
					sheet.Tab:Remove()
				end
			end
			self.Items = {}
			self.m_pActiveTab = nil
		end

		function xgui.base:AddSheet( label, panel, material, noStretchX, noStretchY, tooltip )
			local displayPanel = panel
			local wrapper = nil

			if panel.xguiResponsive then
				panel:SetParent( self )
				panel:Dock( FILL )
				panel:SetVisible( false )
			else
				wrapper = xgui.wrapLegacyPanel( self, panel, 584, 368 )
				wrapper:SetVisible( false )
				displayPanel = wrapper
			end

			local navBtn = vgui.Create( "DButton", navScroll )
			navBtn:Dock( TOP )
			navBtn:SetTall( 38 )
			navBtn:DockMargin( 0, 0, 0, 4 )
			navBtn:SetText( "" )
			navBtn._hoverFrac = 0
			navBtn._label = label
			navBtn._panel = displayPanel
			navBtn._originalPanel = panel
			if tooltip and tooltip ~= "" then
				navBtn:SetTooltip( tooltip )
			end

			local iconMat = material and Material( material ) or nil

			function navBtn:GetValue()
				return self._label
			end
			function navBtn:GetPanel()
				return self._panel
			end
			function navBtn:IsActive()
				return xgui.base:GetActiveTab() == self
			end

			navBtn.Paint = function( self, w, h )
				local th = xgui.theme.get()
				local active = self:IsActive()
				local target = ( self.Hovered or active ) and 1 or 0
				self._hoverFrac = Lerp( math.min( 1, FrameTime() * 14 ), self._hoverFrac or 0, target )

				if active then
					draw.RoundedBox( 7, 0, 0, w, h, th.accentSoft )
					draw.RoundedBox( 2, 0, 7, 3, h - 14, th.accent )
				elseif self._hoverFrac > 0.02 then
					draw.RoundedBox( 7, 0, 0, w, h, xgui.theme.alpha( th.cardHover, math.floor( self._hoverFrac * 180 ) ) )
				end

				local textX = 14
				if iconMat and not iconMat:IsError() then
					surface.SetDrawColor( 255, 255, 255, active and 255 or 210 )
					surface.SetMaterial( iconMat )
					surface.DrawTexturedRect( 12, math.floor( ( h - 16 ) * 0.5 ), 16, 16 )
					textX = 36
				end

				local txtCol = active and th.accent or ( self.Hovered and th.text or th.textMuted )
				draw.SimpleText( self._label, active and "XGUI_BodyBold" or "XGUI_Body", textX, h * 0.5, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			end

			navBtn.DoClick = function( self )
				xgui.base:SetActiveTab( self )
			end

			local sheet = {
				Name = label,
				Tab = navBtn,
				Panel = displayPanel,
				OriginalPanel = panel,
				Wrapper = wrapper,
			}
			table.insert( self.Items, sheet )

			if not self.m_pActiveTab then
				self:SetActiveTab( navBtn, true )
			end

			return sheet
		end

		function xgui.base:SetActiveTab( active, ignoreAnim )
			if not IsValid( active ) then return end
			if self.m_pActiveTab == active then
				local pnl = active:GetPanel()
				if IsValid( pnl ) then
					pnl:SetVisible( true )
					pnl:SetAlpha( 255 )
				end
				return
			end

			local oldTab = self.m_pActiveTab
			local oldPnl = IsValid( oldTab ) and oldTab:GetPanel() or nil
			local newPnl = active:GetPanel()

			for _, sheet in ipairs( self.Items ) do
				if sheet.Panel ~= oldPnl and sheet.Panel ~= newPnl and IsValid( sheet.Panel ) then
					sheet.Panel:SetVisible( false )
				end
			end

			self.m_pActiveTab = active

			if IsValid( oldPnl ) and not ignoreAnim and ( xgui.settings.animTime or 0 ) > 0 then
				xlib.addToAnimQueue( "pnlFade", { panelOut = oldPnl, panelIn = newPnl } )
				xlib.animQueue_start()
			else
				if IsValid( oldPnl ) then oldPnl:SetVisible( false ) end
				if IsValid( newPnl ) then
					newPnl:SetVisible( true )
					newPnl:SetAlpha( 255 )
				end
			end

			self:InvalidateLayout()
		end

		-- Open / Close Animations (adapted to dynamic window size)
		xgui.base.animOpen = function()
			local aw, ah = xgui.anchor:GetSize()
			xgui.settings.animIntype = tonumber( xgui.settings.animIntype )
			if xgui.settings.animIntype == 2 then
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 255 ) end )
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = xgui.x, starty = -ah - 20, endx = xgui.x, endy = xgui.y, setvisible = true } )
			elseif xgui.settings.animIntype == 3 then
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 255 ) end )
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = -aw - 20, starty = xgui.y, endx = xgui.x, endy = xgui.y, setvisible = true } )
			elseif xgui.settings.animIntype == 4 then
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 255 ) end )
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = xgui.x, starty = ScrH() + 20, endx = xgui.x, endy = xgui.y, setvisible = true } )
			elseif xgui.settings.animIntype == 5 then
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 255 ) end )
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = ScrW() + 20, starty = xgui.y, endx = xgui.x, endy = xgui.y, setvisible = true } )
			else
				xlib.addToAnimQueue( function() xgui.anchor:SetPos( xgui.x, xgui.y ) end )
				xlib.addToAnimQueue( "pnlFade", { panelIn = xgui.anchor } )
			end
			xlib.animQueue_start()
		end

		xgui.base.animClose = function()
			local aw, ah = xgui.anchor:GetSize()
			xgui.settings.animOuttype = tonumber( xgui.settings.animOuttype )
			if xgui.settings.animOuttype == 2 then
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = xgui.x, starty = xgui.y, endx = xgui.x, endy = -ah - 20, setvisible = false } )
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 0 ) end )
			elseif xgui.settings.animOuttype == 3 then
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = xgui.x, starty = xgui.y, endx = -aw - 20, endy = xgui.y, setvisible = false } )
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 0 ) end )
			elseif xgui.settings.animOuttype == 4 then
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = xgui.x, starty = xgui.y, endx = xgui.x, endy = ScrH() + 20, setvisible = false } )
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 0 ) end )
			elseif xgui.settings.animOuttype == 5 then
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = xgui.x, starty = xgui.y, endx = ScrW() + 20, endy = xgui.y, setvisible = false } )
				xlib.addToAnimQueue( function() xgui.anchor:SetAlpha( 0 ) end )
			else
				xlib.addToAnimQueue( function() xgui.anchor:SetPos( xgui.x, xgui.y ) end )
				xlib.addToAnimQueue( "pnlFade", { panelOut = xgui.anchor } )
			end
			xlib.animQueue_start()
		end

		function xgui.SetPos( pos, xoff, yoff, ignoreanim )
			local aw, ah = xgui.anchor:GetSize()
			pos = tonumber( pos ) or 5
			xoff = tonumber( xoff ) or 0
			yoff = tonumber( yoff ) or 0

			if pos == 1 or pos == 4 or pos == 7 then
				xgui.x = math.Clamp( 10 + xoff, 0, math.max( 0, ScrW() - aw ) )
			elseif pos == 3 or pos == 6 or pos == 9 then
				xgui.x = math.Clamp( ScrW() - aw - 10 + xoff, 0, math.max( 0, ScrW() - aw ) )
			else
				xgui.x = math.Clamp( math.floor( ( ScrW() - aw ) * 0.5 ) + xoff, 0, math.max( 0, ScrW() - aw ) )
			end

			if pos == 1 or pos == 2 or pos == 3 then
				xgui.y = math.Clamp( ScrH() - ah - 10 + yoff, 0, math.max( 0, ScrH() - ah ) )
			elseif pos == 7 or pos == 8 or pos == 9 then
				xgui.y = math.Clamp( 10 + yoff, 0, math.max( 0, ScrH() - ah ) )
			else
				xgui.y = math.Clamp( math.floor( ( ScrH() - ah ) * 0.5 ) + yoff, 0, math.max( 0, ScrH() - ah ) )
			end

			if ignoreanim then
				xgui.anchor:SetPos( xgui.x, xgui.y )
			else
				local curx, cury = xgui.anchor:GetPos()
				xlib.addToAnimQueue( "pnlSlide", { panel = xgui.anchor, startx = curx, starty = cury, endx = xgui.x, endy = xgui.y } )
				xlib.animQueue_start()
			end
		end

		function xgui.UpdateWindowSize( ignoreanim )
			if not IsValid( xgui.anchor ) then return end
			local w, h = xgui.theme.getWindowSize()
			xgui.anchor:SetSize( w, h )
			xgui.anchor:InvalidateLayout( true )
			xgui.SetPos( xgui.settings.xguipos.pos, xgui.settings.xguipos.xoff, xgui.settings.xguipos.yoff, ignoreanim ~= false )
			hook.Run( "XGUIWindowResized", w, h )
		end

		hook.Add( "OnScreenSizeChanged", "XGUI_DynamicScreenResize", function()
			timer.Simple( 0, function()
				if IsValid( xgui.anchor ) and xgui.UpdateWindowSize then
					xgui.UpdateWindowSize( true )
				end
			end )
		end )

		xgui.SetPos( xgui.settings.xguipos.pos, xgui.settings.xguipos.xoff, xgui.settings.xguipos.yoff, true )
		xgui.anchor:SetSkin( xgui.settings.skin )
	end

	------------------------
	--XGUI QueueFunctionCall
	------------------------
	local stack = {}
	local function onThink()
		local num = #stack
		if num > 0 then
			for i = 1, 3 do
				if stack[1] ~= nil then
					local b, e = pcall( stack[1].fn, unpack( stack[1], 1, stack[1].n ) )
					if not b then
						ErrorNoHalt( "XGUI queue error: " .. tostring( e ) .. "\n" )
					end
				end
				table.remove( stack, 1 )
			end
		else
			hook.Remove( "Think", "XGUIQueueThink" )
		end
	end

	function xgui.queueFunctionCall( fn, tag, ... )
		if type( fn ) ~= "function" then
			error( "queueFunctionCall received a bad function", 2 )
			return
		end

		table.insert( stack, { fn = fn, tag = tag, n = select( "#", ... ), ... } )
		hook.Add( "Think", "XGUIQueueThink", onThink, HOOK_MONITOR_HIGH )
	end

	function xgui.flushQueue( tag )
		local removeIndecies = {}
		for i, fncall in ipairs( stack ) do
			if fncall.tag == tag then
				table.insert( removeIndecies, i )
			end
		end
		for i = #removeIndecies, 1, -1 do
			table.remove( stack, removeIndecies[i] )
		end
	end

	-------------------
	--ULIB XGUI helpers
	-------------------
	function ulx.getTagArgNum( tag, argnum )
		return tag and ULib.splitArgs( tag, "<", ">" )[argnum]
	end

	function ULib.cmds.BaseArg.x_getcontrol( arg, argnum, parent )
		return xlib.makelabel{ label = "Not Supported", parent = parent }
	end

	function ULib.cmds.NumArg.x_getcontrol( arg, argnum, parent )
		local access, tag = LocalPlayer():query( arg.cmd )
		local restrictions = {}
		ULib.cmds.NumArg.processRestrictions( restrictions, arg, ulx.getTagArgNum( tag, argnum ) )

		if table.HasValue( arg, ULib.cmds.allowTimeString ) then
			local min = restrictions.min or 0
			local max = restrictions.max or 10 * 60 * 24 * 365

			local outPanel = xlib.makepanel{ h = 54, transparent = true, parent = parent }
			local isBanCmd = arg.cmd == "ulx ban" or arg.cmd == "ulx banid"
			local lbl = xlib.makelabel{ x = 0, y = 4, label = isBanCmd and "Ban Length:" or "Duration:", muted = true, font = "XGUI_Small", parent = outPanel }
			outPanel.interval = xlib.makecombobox{ x = 85, y = 0, w = 110, h = 24, parent = outPanel }
			outPanel.val = xlib.makeslider{ x = 0, y = 28, w = 195, h = 24, label = "<--->", min = min, max = max, value = min, decimal = 0, parent = outPanel }

			outPanel.PerformLayout = function( self, w, h )
				if IsValid( self.interval ) and self.interval:GetParent() == self then
					local lw = math.min( 90, lbl:GetWide() + 8 )
					self.interval:SetPos( lw, 0 )
					self.interval:SetWide( math.max( 75, w - lw ) )
				end
				if IsValid( self.val ) and self.val:GetParent() == self then
					self.val:SetWide( w )
				end
			end

			local divisor = {}
			local sensiblemax = {}
			if min == 0 then outPanel.interval:AddChoice( "Permanent" ) table.insert( divisor, 1 ) table.insert( sensiblemax, 0 ) end
			if max >= 1 and min <= 60 * 24 then outPanel.interval:AddChoice( "Minutes" ) table.insert( divisor, 1 ) table.insert( sensiblemax, 60 * 24 ) end
			if max >= 60 and min <= 60 * 24 * 7 then outPanel.interval:AddChoice( "Hours" ) table.insert( divisor, 60 ) table.insert( sensiblemax, 24 * 7 ) end
			if max >= ( 60 * 24 ) and min <= 60 * 24 * 120 then outPanel.interval:AddChoice( "Days" ) table.insert( divisor, 60 * 24 ) table.insert( sensiblemax, 120 ) end
			if max >= ( 60 * 24 * 7 ) and min <= 60 * 24 * 7 * 52 then outPanel.interval:AddChoice( "Weeks" ) table.insert( divisor, 60 * 24 * 7 ) table.insert( sensiblemax, 52 ) end
			if max >= ( 60 * 24 * 365 ) then outPanel.interval:AddChoice( "Years" ) table.insert( divisor, 60 * 24 * 365 ) table.insert( sensiblemax, 10 ) end

			outPanel.interval.OnSelect = function( self, index, value, data )
				outPanel.val:SetDisabled( value == "Permanent" )
				outPanel.val.maxvalue = math.min( max / divisor[index], sensiblemax[index] )
				outPanel.val.minvalue = math.max( min / divisor[index], 0 )
				outPanel.val:SetMax( outPanel.val.maxvalue )
				outPanel.val:SetMin( outPanel.val.minvalue )
				outPanel.val:SetValue( math.Clamp( tonumber( outPanel.val:GetValue() ), outPanel.val.minvalue, outPanel.val.maxvalue ) )
			end

			function outPanel.val:ValueChanged( val )
				val = math.Clamp( tonumber( val ) or 0, self.minvalue or 0, self.maxvalue or 0 )
				self.Slider:SetSlideX( self.Scratch:GetFraction( val ) )
				if ( self.TextArea ~= vgui.GetKeyboardFocus() ) then
					self.TextArea:SetValue( self.Scratch:GetTextValue() )
				end
				self:OnValueChanged( val )
			end

			if #outPanel.interval.Choices ~= 0 then
				outPanel.interval:ChooseOptionID( 1 )
			end

			outPanel.GetValue = function( self )
				local val, char = self:GetRawValue()
				return val .. char
			end
			outPanel.GetRawValue = function( self )
				local char = string.lower( self.interval:GetValue():sub( 1, 1 ) )
				if char == "m" or char == "p" or tonumber( self.val:GetValue() ) == 0 then char = "" end
				return self.val:GetValue(), char
			end
			outPanel.GetMinutes = function( self )
				local btime, char = self:GetRawValue()
				if char == "h" then btime = btime * 60
				elseif char == "d" then btime = btime * 1440
				elseif char == "w" then btime = btime * 10080
				elseif char == "y" then btime = btime * 525600 end
				return btime
			end
			outPanel.TextArea = outPanel.val.TextArea
			return outPanel
		else
			local defvalue = arg.min
			if table.HasValue( arg, ULib.cmds.optional ) then defvalue = arg.default end
			if not defvalue then defvalue = 0 end

			local maxvalue = restrictions.max
			local minvalue = restrictions.min or 0
			if maxvalue == nil then
				if defvalue > 100 then
					maxvalue = defvalue
				else
					maxvalue = 100
				end
			end

			local decimal = 0
			if not table.HasValue( arg, ULib.cmds.round ) then
				local minMaxDelta = maxvalue - minvalue
				if minMaxDelta < 5 then
					decimal = 2
				elseif minMaxDelta <= 10 then
					decimal = 1
				end
			end

			local outPanel = xlib.makepanel{ h = 44, transparent = true, parent = parent }
			xlib.makelabel{ x = 0, y = 0, label = arg.hint or "NumArg", muted = true, font = "XGUI_Small", parent = outPanel }
			outPanel.val = xlib.makeslider{ x = 0, y = 18, w = 195, h = 24, min = minvalue, max = maxvalue, value = defvalue, decimal = decimal, label = "<--->", parent = outPanel }
			outPanel.PerformLayout = function( self, w, h )
				if IsValid( self.val ) then self.val:SetWide( w ) end
			end
			outPanel.GetValue = function( self ) return outPanel.val.GetValue( outPanel.val ) end
			outPanel.TextArea = outPanel.val.TextArea
			return outPanel
		end
	end

	function ULib.cmds.NumArg.getTime( arg )
		if arg == nil or arg == "" then return nil, nil end

		if arg == 0 or tonumber( arg ) == 0 then
			return "Permanent", 0
		end

		local charPriority = { "y", "w", "d", "h" }
		local charMap = { "Years", "Weeks", "Days", "Hours" }
		local divisor = { 60 * 24 * 365, 60 * 24 * 7, 60 * 24, 60 }
		for i, v in ipairs( charPriority ) do
			if arg:find( v, 1, true ) then
				if not charMap[i] or not divisor[i] or not ULib.stringTimeToMinutes( arg ) then return nil, nil end
				local val = ULib.stringTimeToMinutes( arg ) / divisor[i]
				if val == 0 then return "Permanent", 0 end
				return charMap[i], val
			end
		end

		return "Minutes", ULib.stringTimeToMinutes( arg )
	end

	function ULib.cmds.StringArg.x_getcontrol( arg, argnum, parent )
		local access, tag = LocalPlayer():query( arg.cmd )
		local restrictions = {}
		ULib.cmds.StringArg.processRestrictions( restrictions, arg, ulx.getTagArgNum( tag, argnum ) )

		local is_restricted_to_completes = table.HasValue( arg, ULib.cmds.restrictToCompletes )
			or restrictions.playerLevelRestriction

		if is_restricted_to_completes then
			return xlib.makecombobox{ h = 26, text = arg.hint or "StringArg", choices = restrictions.restrictedCompletes, parent = parent }
		elseif restrictions.restrictedCompletes and table.Count( restrictions.restrictedCompletes ) > 0 then
			local outPanel = xlib.makecombobox{ h = 26, text = arg.hint, choices = restrictions.restrictedCompletes, enableinput = true, selectall = true, parent = parent }
			outPanel.OnEnter = function( self )
				if self:GetParent().OnEnter then self:GetParent():OnEnter() end
			end
			return outPanel
		else
			return xlib.maketextbox{ h = 26, text = arg.hint or "StringArg", placeholder = arg.hint or "Enter text...", selectall = true, parent = parent }
		end
	end

	function ULib.cmds.PlayerArg.x_getcontrol( arg, argnum, parent )
		local access, tag = LocalPlayer():query( arg.cmd )
		local restrictions = {}
		ULib.cmds.PlayerArg.processRestrictions( restrictions, LocalPlayer(), arg, ulx.getTagArgNum( tag, argnum ) )

		local outPanel = xlib.makecombobox{ h = 26, text = arg.hint, parent = parent }
		local targets = restrictions.restrictedTargets
		if targets == false then
			targets = {}
		elseif targets == nil then
			targets = player.GetAll()
		end

		for _, ply in ipairs( targets ) do
			outPanel:AddChoice( ply:Nick() )
		end
		return outPanel
	end

	function ULib.cmds.CallingPlayerArg.x_getcontrol( arg, argnum, parent )
		return xlib.makelabel{ label = arg.hint or "CallingPlayer", parent = parent }
	end

	function ULib.cmds.BoolArg.x_getcontrol( arg, argnum, parent )
		local access, tag = LocalPlayer():query( arg.cmd )
		local restrictions = {}
		ULib.cmds.BoolArg.processRestrictions( restrictions, arg, ulx.getTagArgNum( tag, argnum ) )

		local outPanel = xlib.makecheckbox{ label = arg.hint or "BoolArg", value = restrictions.restrictedTo, parent = parent }
		if restrictions.restrictedTo ~= nil then outPanel:SetDisabled( true ) end
		outPanel.GetValue = function( self )
			return self:GetChecked() and 1 or 0
		end
		return outPanel
	end
end
