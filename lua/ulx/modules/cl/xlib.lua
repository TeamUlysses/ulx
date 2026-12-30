--XLIB -- by Stickly Man! (Modernized UI Controls & Theme Integration)
--A library of helper functions used by XGUI for creating derma controls with a single line of code.

xlib = xlib or {}

-----------------------------------------
-- Theme Registry & Styling Utilities
-----------------------------------------
xlib._themedPanels = xlib._themedPanels or setmetatable( {}, { __mode = "k" } )

local function getTheme()
	if xgui and xgui.theme and xgui.theme.get then
		return xgui.theme.get()
	end
	return {
		bg = Color( 19, 23, 32 ),
		surface = Color( 26, 32, 44 ),
		card = Color( 31, 39, 54 ),
		cardHover = Color( 39, 49, 68 ),
		input = Color( 18, 22, 31 ),
		inputFocus = Color( 22, 28, 40 ),
		button = Color( 40, 49, 66 ),
		buttonHover = Color( 52, 63, 84 ),
		buttonDown = Color( 32, 40, 54 ),
		border = Color( 49, 60, 82 ),
		borderSubtle = Color( 36, 44, 60 ),
		text = Color( 241, 245, 249 ),
		textMuted = Color( 148, 163, 184 ),
		textDisabled = Color( 100, 116, 139 ),
		textOnAccent = Color( 15, 23, 42 ),
		accent = Color( 56, 189, 248 ),
		accentHover = Color( 74, 207, 255 ),
		accentDown = Color( 34, 167, 226 ),
		accentSoft = Color( 56, 189, 248, 36 ),
		accentMuted = Color( 56, 189, 248, 72 ),
		danger = Color( 239, 68, 68 ),
		dangerHover = Color( 220, 38, 38 ),
		rowAlt = Color( 29, 36, 49 ),
		rowHover = Color( 42, 52, 71 ),
		scrollTrack = Color( 20, 25, 35 ),
		scrollThumb = Color( 66, 79, 105 ),
	}
end

local function isModernSkin()
	return not xgui or not xgui.settings or not xgui.settings.skin or xgui.settings.skin == "XGUI_Modern"
end

function xlib.registerThemed( pnl, fn )
	xlib._themedPanels[pnl] = fn
	if IsValid( pnl ) then
		fn( pnl, getTheme() )
	end
end

hook.Add( "XGUIThemeChanged", "xlib_RefreshThemedControls", function( theme )
	for pnl, fn in pairs( xlib._themedPanels ) do
		if IsValid( pnl ) then
			fn( pnl, theme )
		else
			xlib._themedPanels[pnl] = nil
		end
	end
end )

function xlib.styleScrollBar( vbar )
	if not IsValid( vbar ) then return end
	vbar:SetHideButtons( true )
	vbar:SetWide( 8 )
	vbar.Paint = function( self, w, h )
		if not isModernSkin() then return derma.SkinHook( "Paint", "VScrollBar", self, w, h ) end
		local th = getTheme()
		draw.RoundedBox( 4, 2, 2, w - 4, h - 4, th.scrollTrack )
	end
	if IsValid( vbar.btnGrip ) then
		vbar.btnGrip.Paint = function( self, w, h )
			if not isModernSkin() then return derma.SkinHook( "Paint", "ScrollBarGrip", self, w, h ) end
			local th = getTheme()
			local col = ( self.Hovered or self.Depressed ) and th.accent or th.scrollThumb
			draw.RoundedBox( 4, 2, 1, w - 4, h - 2, col )
		end
	end
end

local function applyTooltip( pnl, t )
	if not t.tooltipwidth then t.tooltipwidth = 250 end
	if t.tooltip then
		local tip = t.tooltip
		if t.tooltipwidth ~= 0 then
			tip = xlib.wordWrap( tip, t.tooltipwidth, "Default" )
		end
		pnl:SetTooltip( tip )
	end
end

-----------------------------------------
-- Controls
-----------------------------------------
function xlib.makecheckbox( t )
	local pnl = vgui.Create( "DCheckBoxLabel", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	pnl:SetText( t.label or "" )
	if IsValid( pnl.Label ) then
		pnl.Label:SetFont( t.font or "XGUI_Body" )
	end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SizeToContents()
	pnl:SetValue( t.value or 0 )
	if t.zpos ~= nil then pnl:SetZPos( t.zpos ) end
	if t.convar then pnl:SetConVar( t.convar ) end

	if IsValid( pnl.Button ) then
		pnl.Button.Paint = function( self, w, h )
			if not isModernSkin() then return derma.SkinHook( "Paint", "CheckBox", self, w, h ) end
			local th = getTheme()
			local checked = self:GetChecked()
			local bg = checked and th.accent or th.input
			local border = checked and th.accent or ( self.Hovered and th.accent or th.border )
			xgui.theme.drawOutlinedRoundedBox( 4, 0, 0, w, h, bg, border )
			if checked then
				surface.SetDrawColor( th.textOnAccent )
				surface.DrawLine( 3, math.floor( h * 0.5 ), math.floor( w * 0.42 ), h - 4 )
				surface.DrawLine( 3, math.floor( h * 0.5 ) + 1, math.floor( w * 0.42 ), h - 3 )
				surface.DrawLine( math.floor( w * 0.42 ), h - 4, w - 3, 3 )
				surface.DrawLine( math.floor( w * 0.42 ), h - 3, w - 3, 4 )
			end
		end
	end

	if t.textcolor then
		pnl:SetTextColor( t.textcolor )
	else
		xlib.registerThemed( pnl, function( p, th )
			p:SetTextColor( isModernSkin() and th.text or ( SKIN and SKIN.text_dark or th.text ) )
		end )
	end

	applyTooltip( pnl, t )

	function pnl:SetDisabled( val )
		pnl.disabled = val
		pnl:SetMouseInputEnabled( not val )
		pnl:SetAlpha( val and 128 or 255 )
	end
	if t.disabled then pnl:SetDisabled( t.disabled ) end

	--Work around for bug where changing the parent of a disabled textbox reenables mouse input.
	local tempfunc = pnl.SetParent
	pnl.SetParent = function( self, parent )
		local ret = tempfunc( self, parent )
		self:SetDisabled( self.disabled )
		return ret
	end

	--Replicated Convar Updating
	if t.repconvar then
		xlib.checkRepCvarCreated( t.repconvar )
		pnl:SetValue( GetConVar( t.repconvar ):GetBool() )
		function pnl.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
			if cl_cvar == t.repconvar:lower() then
				if IsValid( pnl ) then pnl:SetValue( new_val ) end
			end
		end
		hook.Add( "ULibReplicatedCvarChanged", "XLIB_" .. t.repconvar, pnl.ConVarUpdated )
		function pnl:OnChange( bVal )
			RunConsoleCommand( t.repconvar, tostring( bVal and 1 or 0 ) )
		end
		pnl.Think = function() end
		pnl.ConVarNumberThink = function() end
		pnl.ConVarStringThink = function() end
		pnl.ConVarChanged = function() end
	end
	return pnl
end

function xlib.makelabel( t )
	local pnl = vgui.Create( "DLabel", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetText( t.label or "" )
	if t.zpos ~= nil then pnl:SetZPos( t.zpos ) end
	if t.tooltip then
		applyTooltip( pnl, t )
		pnl:SetMouseInputEnabled( true )
	end

	local useFont = t.font or "XGUI_Body"
	pnl:SetFont( useFont )
	if t.wrap then
		pnl:SetWrap( true )
		pnl:SetAutoStretchVertical( true )
	elseif t.w and t.wordwrap then
		pnl:SetText( xlib.wordWrap( t.label or "", t.w, useFont ) )
	end
	if not t.wrap then pnl:SizeToContents() end
	if t.w then pnl:SetWidth( t.w ) end
	if t.h then pnl:SetHeight( t.h ) end
	if t.align then pnl:SetContentAlignment( t.align ) end

	if t.textcolor then
		pnl:SetTextColor( t.textcolor )
	else
		xlib.registerThemed( pnl, function( p, th )
			if isModernSkin() then
				p:SetTextColor( t.muted and th.textMuted or ( t.accent and th.accent or th.text ) )
			else
				p:SetTextColor( SKIN and SKIN.text_dark or th.text )
			end
		end )
	end

	return pnl
end

function xlib.makelistlayout( t )
	if t.enablescroll == nil then
		t.enablescroll = true
	end

	local pnl = vgui.Create( "DListLayout" )

	if t.enablescroll then
		pnl.scroll = vgui.Create( "DScrollPanel", t.parent )
		if t.dock then pnl.scroll:Dock( t.dock ) end
		if t.dockmargin then pnl.scroll:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
		if t.dockpadding then pnl.scroll:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
		if t.x or t.y then pnl.scroll:SetPos( t.x or 0, t.y or 0 ) end
		if t.w or t.h then pnl.scroll:SetSize( t.w or 100, t.h or 100 ) end
		pnl:Dock( TOP )
		pnl.scroll:AddItem( pnl )
		if t.zpos ~= nil then pnl:SetZPos( t.zpos ) end
		xlib.styleScrollBar( pnl.scroll:GetVBar() )

		local oldScrollLayout = pnl.scroll.PerformLayout
		pnl.scroll.PerformLayout = function( s, w, h )
			if oldScrollLayout then oldScrollLayout( s, w, h ) end
			if IsValid( pnl ) then
				local canvas = s:GetCanvas()
				local targetW = IsValid( canvas ) and canvas:GetWide() or w
				if targetW > 0 and pnl:GetWide() ~= targetW then
					pnl:SetWide( targetW )
				end
				pnl:InvalidateLayout( false )
			end
		end

		function pnl:PerformLayout( w, h )
			local canvas = IsValid( self.scroll ) and self.scroll:GetCanvas()
			if IsValid( canvas ) then
				local cw = canvas:GetWide()
				if cw > 0 and self:GetWide() ~= cw then
					self:SetWide( cw )
				end
			end
			self:SizeToChildren( false, true )
		end
	else
		pnl:SetParent( t.parent )
		if t.dock then pnl:Dock( t.dock ) end
		if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
		if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
		if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
		if t.w or t.h then pnl:SetSize( t.w or 100, t.h or 100 ) end
		if t.zpos ~= nil then pnl:SetZPos( t.zpos ) end

		function pnl:PerformLayout()
			self:SizeToChildren( false, true )
		end
	end

	return pnl
end

function xlib.makebutton( t )
	local pnl = vgui.Create( "DButton", t.parent )
	pnl:SetSize( t.w or 20, t.h or 24 )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetText( t.label or "" )
	pnl:SetDisabled( t.disabled )
	pnl:SetZPos( t.zpos or 0 )
	if t.icon then pnl:SetIcon( t.icon ) end
	pnl:SetFont( t.font or "XGUI_Body" )
	pnl.variant = t.variant
	pnl._hoverFrac = 0

	if t.btype and t.btype == "close" then
		pnl.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "WindowCloseButton", panel, w, h ) end
	else
		xlib.registerThemed( pnl, function( p, th )
			if not isModernSkin() then
				p:SetTextColor( SKIN and SKIN.Colours.Button.Normal or th.text )
				return
			end
			if p.variant == "primary" then
				p:SetTextColor( th.textOnAccent )
			elseif p.variant == "danger" then
				p:SetTextColor( Color( 255, 255, 255 ) )
			elseif p.variant == "ghost" then
				p:SetTextColor( th.textMuted )
			else
				p:SetTextColor( th.text )
			end
		end )

		pnl.Paint = function( self, w, h )
			if not isModernSkin() then
				return derma.SkinHook( "Paint", "Button", self, w, h )
			end
			local th = getTheme()
			local target = ( self.Hovered and not self:GetDisabled() ) and 1 or 0
			self._hoverFrac = Lerp( math.min( 1, FrameTime() * 14 ), self._hoverFrac or 0, target )

			local bg, border
			if self.variant == "primary" then
				if self:GetDisabled() then
					bg = xgui.theme.alpha( th.accent, 90 )
				elseif self.Depressed then
					bg = th.accentDown
				else
					bg = xgui.theme.lerpColor( self._hoverFrac, th.accent, th.accentHover )
				end
				border = nil
				self:SetTextColor( self:GetDisabled() and xgui.theme.alpha( th.textOnAccent, 160 ) or th.textOnAccent )
			elseif self.variant == "danger" then
				if self:GetDisabled() then
					bg = xgui.theme.alpha( th.danger, 90 )
				elseif self.Depressed then
					bg = th.dangerHover
				else
					bg = xgui.theme.lerpColor( self._hoverFrac, th.danger, th.dangerHover )
				end
				border = nil
				self:SetTextColor( self:GetDisabled() and Color( 255, 255, 255, 140 ) or Color( 255, 255, 255 ) )
			elseif self.variant == "ghost" then
				bg = xgui.theme.alpha( th.cardHover, math.floor( self._hoverFrac * 220 ) )
				border = self._hoverFrac > 0.05 and xgui.theme.alpha( th.border, math.floor( self._hoverFrac * 255 ) ) or nil
				self:SetTextColor( self:GetDisabled() and th.textDisabled or ( self.Hovered and th.text or th.textMuted ) )
			else
				if self:GetDisabled() then
					bg = xgui.theme.alpha( th.button, 110 )
				elseif self.Depressed then
					bg = th.buttonDown
				else
					bg = xgui.theme.lerpColor( self._hoverFrac, th.button, th.buttonHover )
				end
				border = ( self.Hovered and not self:GetDisabled() ) and th.border or th.borderSubtle
				self:SetTextColor( self:GetDisabled() and th.textDisabled or th.text )
			end

			xgui.theme.drawOutlinedRoundedBox( t.radius or 6, 0, 0, w, h, bg, border )
		end
	end

	if t.centericon then
		function pnl:PerformLayout()
			if ( IsValid( self.m_Image ) ) then
				self.m_Image:SetPos( ( self:GetWide() - self.m_Image:GetWide() ) * 0.5, ( self:GetTall() - self.m_Image:GetTall() ) * 0.5 )
				self:SetTextInset( self.m_Image:GetWide() + 16, 0 )
			end
			DLabel.PerformLayout( self )
		end
	end

	if t.tooltip then
		applyTooltip( pnl, t )
		pnl:SetMouseInputEnabled( true )
	end

	return pnl
end

function xlib.makeframe( t )
	local pnl = vgui.Create( "DFrame", t.parent )
	pnl:SetSize( t.w, t.h )
	if t.nopopup ~= true then pnl:MakePopup() end
	pnl:SetPos( t.x or ScrW() / 2 - t.w / 2, t.y or ScrH() / 2 - t.h / 2 )
	pnl:SetTitle( t.label or "" )
	if t.draggable ~= nil then pnl:SetDraggable( t.draggable ) end
	if t.showclose ~= nil then pnl:ShowCloseButton( t.showclose ) end
	if t.skin then pnl:SetSkin( t.skin ) end
	if t.visible ~= nil then pnl:SetVisible( t.visible ) end

	if IsValid( pnl.lblTitle ) then
		pnl.lblTitle:SetFont( "XGUI_Header" )
		xlib.registerThemed( pnl.lblTitle, function( p, th )
			if isModernSkin() then p:SetTextColor( th.text ) end
		end )
	end
	if IsValid( pnl.btnMinim ) then pnl.btnMinim:SetVisible( false ) end
	if IsValid( pnl.btnMaxim ) then pnl.btnMaxim:SetVisible( false ) end

	local oldPerformLayout = pnl.PerformLayout
	pnl.PerformLayout = function( self, w, h )
		if oldPerformLayout then oldPerformLayout( self, w, h ) end
		if isModernSkin() then
			if IsValid( self.lblTitle ) then
				self.lblTitle:SetPos( 12, 6 )
				self.lblTitle:SetSize( w - 48, 22 )
			end
			if IsValid( self.btnClose ) then
				self.btnClose:SetPos( w - 32, 4 )
				self.btnClose:SetSize( 26, 24 )
			end
		end
	end

	return pnl
end

function xlib.makepropertysheet( t )
	local pnl = vgui.Create( "DPropertySheet", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 100, t.h or 100 ) end
	if t.dock then pnl:Dock( t.dock ) end
	function pnl:Clear()
		for _, Sheet in ipairs( self.Items ) do
			Sheet.Panel:SetParent( t.offloadparent )
			Sheet.Tab:Remove()
		end
		self.m_pActiveTab = nil
		self:SetActiveTab( nil )
		self.tabScroller.Panels = {}
		self.Items = {}
	end
	return pnl
end

function xlib.maketextbox( t )
	local pnl = vgui.Create( "DTextEntry", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w then pnl:SetWide( t.w ) end
	pnl:SetTall( t.h or 24 )
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetEnterAllowed( true )
	if t.zpos ~= nil then pnl:SetZPos( t.zpos ) end
	pnl:SetFont( t.font or "XGUI_Body" )
	if t.placeholder and pnl.SetPlaceholderText then pnl:SetPlaceholderText( t.placeholder ) end
	if t.convar then pnl:SetConVar( t.convar ) end
	if t.text then pnl:SetText( t.text ) end
	if t.enableinput ~= nil then pnl:SetEnabled( t.enableinput ) end
	if t.multiline then pnl:SetMultiline( t.multiline ) end
	pnl.selectAll = t.selectall
	applyTooltip( pnl, t )

	xlib.registerThemed( pnl, function( p, th )
		if isModernSkin() then
			p:SetTextColor( th.text )
			p:SetCursorColor( th.accent )
			p:SetHighlightColor( th.accentMuted )
		end
	end )

	pnl.Paint = function( self, w, h )
		if not isModernSkin() then return derma.SkinHook( "Paint", "TextEntry", self, w, h ) end
		local th = getTheme()
		if self.m_bBackground then
			local focused = self:HasFocus()
			local border = focused and th.accent or th.border
			local bg = self:GetDisabled() and xgui.theme.alpha( th.input, 150 ) or ( focused and th.inputFocus or th.input )
			xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, border )
		end
		if self.GetPlaceholderText and self:GetPlaceholderText() and self:GetPlaceholderText():Trim() ~= "" and self:GetText() == "" then
			local oldText = self:GetText()
			local str = self:GetPlaceholderText()
			if str:StartWith( "#" ) then str = str:sub( 2 ) end
			str = language.GetPhrase( str )
			self:SetText( str )
			self:DrawTextEntryText( th.textMuted, th.accent, th.accent )
			self:SetText( oldText )
			return
		end
		self:DrawTextEntryText( th.text, th.accent, th.accent )
	end

	function pnl:SetDisabled( val )
		pnl:SetEnabled( not val )
		pnl:SetMouseInputEnabled( not val )
		pnl:SetAlpha( val and 128 or 255 )
	end
	if t.disabled then pnl:SetDisabled( t.disabled ) end

	--Replicated Convar Updating
	if t.repconvar then
		xlib.checkRepCvarCreated( t.repconvar )
		pnl:SetValue( GetConVar( t.repconvar ):GetString() )
		function pnl.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
			if cl_cvar == t.repconvar:lower() then
				if IsValid( pnl ) then pnl:SetValue( new_val ) end
			end
		end
		hook.Add( "ULibReplicatedCvarChanged", "XLIB_" .. t.repconvar, pnl.ConVarUpdated )
		function pnl:UpdateConvarValue()
			RunConsoleCommand( t.repconvar, self:GetValue() )
		end
		function pnl:OnEnter()
			RunConsoleCommand( t.repconvar, self:GetValue() )
		end
		pnl.Think = function() end
		pnl.ConVarNumberThink = function() end
		pnl.ConVarStringThink = function() end
		pnl.ConVarChanged = function() end
	end
	return pnl
end

function xlib.makesearchbox( t )
	local container = vgui.Create( "DPanel", t.parent )
	container:SetSize( t.w or 200, t.h or 30 )
	if t.x or t.y then container:SetPos( t.x or 0, t.y or 0 ) end
	if t.dock then container:Dock( t.dock ) end
	if t.dockmargin then container:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	container:SetZPos( t.zpos or 0 )

	local icon = vgui.Create( "DImage", container )
	icon:SetSize( 14, 14 )
	icon:SetImage( "icon16/magnifier.png" )

	local entry = vgui.Create( "DTextEntry", container )
	entry:SetFont( t.font or "XGUI_Body" )
	entry:SetDrawBackground( false )
	entry:SetUpdateOnType( true )
	if entry.SetPlaceholderText then
		entry:SetPlaceholderText( t.placeholder or "Search..." )
	end
	entry.selectAll = t.selectall
	container.TextEntry = entry

	local clearBtn = vgui.Create( "DButton", container )
	clearBtn:SetSize( 22, 22 )
	clearBtn:SetText( "x" )
	clearBtn:SetFont( "XGUI_SmallBold" )
	clearBtn:SetVisible( false )
	clearBtn.Paint = function( self, w, h )
		local th = getTheme()
		if self.Hovered then
			draw.RoundedBox( 4, 2, 2, w - 4, h - 4, th.buttonHover )
		end
		self:SetTextColor( self.Hovered and th.text or th.textMuted )
	end
	clearBtn.DoClick = function()
		entry:SetText( "" )
		clearBtn:SetVisible( false )
		if container.OnSearch then container:OnSearch( "" ) end
		if t.onSearch then t.onSearch( "" ) end
	end

	container.Paint = function( self, w, h )
		local th = getTheme()
		local focused = IsValid( entry ) and entry:HasFocus()
		local border = focused and th.accent or th.border
		local bg = focused and th.inputFocus or th.input
		xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, border )
	end

	container.PerformLayout = function( self, w, h )
		icon:SetPos( 8, math.floor( ( h - 14 ) * 0.5 ) )
		clearBtn:SetPos( w - 25, math.floor( ( h - 22 ) * 0.5 ) )
		entry:SetPos( 26, 2 )
		entry:SetSize( math.max( 10, w - 52 ), h - 4 )
	end

	xlib.registerThemed( entry, function( p, th )
		p:SetTextColor( th.text )
		p:SetCursorColor( th.accent )
		p:SetHighlightColor( th.accentMuted )
		if p.SetPlaceholderColor then p:SetPlaceholderColor( th.textMuted ) end
	end )

	entry.OnValueChange = function( self, val )
		clearBtn:SetVisible( val ~= "" )
		if container.OnSearch then container:OnSearch( val ) end
		if t.onSearch then t.onSearch( val ) end
	end
	entry.OnEnter = function( self )
		local val = self:GetValue()
		if container.OnEnter then container:OnEnter( val ) end
		if t.onEnter then t.onEnter( val ) end
	end

	function container:GetValue() return entry:GetValue() end
	function container:SetValue( val )
		entry:SetText( val or "" )
		clearBtn:SetVisible( ( val or "" ) ~= "" )
	end
	function container:Clear() self:SetValue( "" ) end

	return container
end

function xlib.makelistview( t )
	local pnl = vgui.Create( "DListView", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 100, t.h or 100 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetMultiSelect( t.multiselect )
	pnl:SetHeaderHeight( t.headerheight or 24 )
	if t.rowheight then pnl:SetDataHeight( t.rowheight ) end
	xlib.styleScrollBar( pnl.VBar )

	pnl.Paint = function( self, w, h )
		if not isModernSkin() then return derma.SkinHook( "Paint", "ListView", self, w, h ) end
		if not self.m_bBackground then return end
		local th = getTheme()
		xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, th.input, th.borderSubtle )
	end

	local rowFont = ( t.rowheight and t.rowheight >= 22 ) and "XGUI_Body" or "XGUI_Small"

	local oldAddColumn = pnl.AddColumn
	function pnl:AddColumn( name, pos )
		local col = oldAddColumn( self, name, pos )
		if IsValid( col.Header ) then
			col.Header:SetFont( "XGUI_SmallBold" )
			col.Header.Paint = function( s, w, h )
				if not isModernSkin() then return derma.SkinHook( "Paint", "Button", s, w, h ) end
				local th = getTheme()
				local bg = s.Hovered and th.cardHover or th.card
				surface.SetDrawColor( bg )
				surface.DrawRect( 0, 0, w, h )
				surface.SetDrawColor( th.borderSubtle )
				surface.DrawRect( 0, h - 1, w, 1 )
				surface.DrawRect( w - 1, 3, 1, h - 6 )
			end
			xlib.registerThemed( col.Header, function( h, th )
				if isModernSkin() then h:SetTextColor( th.textMuted ) end
			end )
		end
		return col
	end

	local oldAddLine = pnl.AddLine
	function pnl:AddLine( ... )
		local line = oldAddLine( self, ... )
		line.Paint = function( s, w, h )
			if not isModernSkin() then return derma.SkinHook( "Paint", "ListViewLine", s, w, h ) end
			local th = getTheme()
			if s:IsSelected() then
				surface.SetDrawColor( th.accentMuted )
				surface.DrawRect( 1, 0, w - 2, h )
				surface.SetDrawColor( th.accent )
				surface.DrawRect( 1, 0, 3, h )
			elseif s.Hovered then
				surface.SetDrawColor( th.rowHover )
				surface.DrawRect( 1, 0, w - 2, h )
			elseif s.m_bAlt then
				surface.SetDrawColor( th.rowAlt )
				surface.DrawRect( 1, 0, w - 2, h )
			end
		end
		for _, col in pairs( line.Columns ) do
			if IsValid( col ) and col.SetFont then
				col:SetFont( rowFont )
			end
			if IsValid( col ) and col.SetTextColor then
				xlib.registerThemed( col, function( c, th )
					if isModernSkin() and not c._xguiCustomColor then
						c:SetTextColor( th.text )
					end
				end )
			end
		end
		return line
	end

	return pnl
end

function xlib.makecat( t )
	local pnl = vgui.Create( "DCollapsibleCategory", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 100, t.h or 24 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	pnl:SetLabel( t.label or "" )
	if IsValid( pnl.Header ) then
		pnl.Header:SetFont( t.font or "XGUI_BodyBold" )
		pnl.Header:SetTall( t.headerheight or 24 )
		xlib.registerThemed( pnl.Header, function( h, th )
			if isModernSkin() then h:SetTextColor( th.text ) end
		end )
	end
	pnl.Paint = function( self, w, h )
		if not isModernSkin() then return derma.SkinHook( "Paint", "CollapsibleCategory", self, w, h ) end
		local th = getTheme()
		local headerH = IsValid( self.Header ) and self.Header:GetTall() or 24
		local expanded = self:GetExpanded()
		if h > headerH + 2 then
			xgui.theme.drawOutlinedRoundedBox( 3, 0, 0, w, h, th.surface, th.borderSubtle )
		end
		local hovered = IsValid( self.Header ) and self.Header.Hovered
		local hbg = hovered and th.buttonHover or th.button
		local hborder = hovered and th.accent or th.border
		xgui.theme.drawOutlinedRoundedBox( 3, 0, 0, w, headerH, hbg, hborder )
		if expanded then
			surface.SetDrawColor( th.accent )
			surface.DrawRect( 1, 1, 3, headerH - 2 )
		end
		if not IsValid( self.checkBox ) then
			local cx = w - 13
			local cy = math.floor( headerH * 0.5 )
			draw.NoTexture()
			surface.SetDrawColor( hovered and th.text or th.textMuted )
			if expanded then
				surface.DrawPoly( {
					{ x = cx - 4, y = cy - 2 },
					{ x = cx + 4, y = cy - 2 },
					{ x = cx,     y = cy + 3 },
				} )
			else
				surface.DrawPoly( {
					{ x = cx - 2, y = cy - 4 },
					{ x = cx + 3, y = cy },
					{ x = cx - 2, y = cy + 4 },
				} )
			end
		end
	end
	if t.contents then
		pnl:SetContents( t.contents )
		t.contents:SetParent( pnl )
		t.contents:Dock( TOP )
	end

	if t.expanded ~= nil then pnl:SetExpanded( t.expanded ) end
	if t.checkbox then
		pnl.checkBox = vgui.Create( "DCheckBox", pnl.Header )
		pnl.checkBox:SetValue( t.expanded )
		function pnl.checkBox:DoClick()
			self:Toggle()
			pnl:Toggle()
		end
		function pnl.Header:OnMousePressed( mcode )
			if ( mcode == MOUSE_LEFT ) then
				self:GetParent():Toggle()
				self:GetParent().checkBox:Toggle()
				return
			end
			return self:GetParent():OnMousePressed( mcode )
		end
		local tempfunc = pnl.PerformLayout
		pnl.PerformLayout = function( self )
			tempfunc( self )
			local hh = IsValid( self.Header ) and self.Header:GetTall() or 20
			self.checkBox:SetPos( self:GetWide() - 20, math.floor( ( hh - 15 ) * 0.5 ) )
		end
	end

	function pnl:SetOpen( bVal )
		if not self:GetExpanded() and bVal then
			pnl.Header:OnMousePressed( MOUSE_LEFT )
		elseif self:GetExpanded() and not bVal then
			pnl.Header:OnMousePressed( MOUSE_LEFT )
		end
	end

	return pnl
end

function xlib.makepanel( t )
	local pnl = vgui.Create( "DPanel", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 0, t.h or 0 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetZPos( t.zpos or 0 )
	if t.skin then pnl:SetSkin( t.skin ) end
	if t.visible ~= nil then pnl:SetVisible( t.visible ) end

	if t.transparent then
		pnl:SetPaintBackground( false )
		pnl.Paint = function() end
	elseif t.card then
		pnl.Paint = function( self, w, h )
			if not isModernSkin() then return derma.SkinHook( "Paint", "Panel", self, w, h ) end
			xgui.theme.drawCard( 0, 0, w, h, t.radius or 8 )
		end
	elseif t.bgcolor then
		pnl.Paint = function( self, w, h )
			draw.RoundedBox( t.radius or 6, 0, 0, w, h, t.bgcolor )
		end
	else
		pnl.Paint = function( self, w, h )
			if not isModernSkin() then return derma.SkinHook( "Paint", "Panel", self, w, h ) end
			if not self.m_bBackground then return end
			local th = getTheme()
			draw.RoundedBox( t.radius or 6, 0, 0, w, h, th.surface )
		end
	end

	return pnl
end

function xlib.makescrollpanel( t )
	local pnl = vgui.Create( "DScrollPanel", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 0, t.h or 0 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetZPos( t.zpos or 0 )
	if t.skin then pnl:SetSkin( t.skin ) end
	if t.visible ~= nil then pnl:SetVisible( t.visible ) end
	xlib.styleScrollBar( pnl:GetVBar() )
	if t.card then
		pnl.Paint = function( self, w, h )
			if not isModernSkin() then return end
			xgui.theme.drawCard( 0, 0, w, h, t.radius or 8 )
		end
	end
	return pnl
end

function xlib.makeXpanel( t )
	local pnl = vgui.Create( "xlib_Panel", t.parent )
	pnl:MakePopup()
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 0, t.h or 0 ) end
	if t.visible ~= nil then pnl:SetVisible( t.visible ) end
	return pnl
end

function xlib.makenumberwang( t )
	local pnl = vgui.Create( "DNumberWang", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	pnl:SetDecimals( t.decimal or 0 )
	pnl:SetMinMax( t.min or 0, t.max or 255 )
	pnl:SizeToContents()
	pnl:SetValue( t.value )
	pnl:SetZPos( t.zpos or 0 )
	pnl:SetFont( t.font or "XGUI_Body" )
	if t.w then pnl:SetWide( t.w ) end
	if t.h then pnl:SetTall( t.h ) end
	xlib.registerThemed( pnl, function( p, th )
		if isModernSkin() then
			p:SetTextColor( th.text )
			p:SetCursorColor( th.accent )
			p:SetHighlightColor( th.accentMuted )
		end
	end )

	pnl.Paint = function( self, w, h )
		if not isModernSkin() then return derma.SkinHook( "Paint", "TextEntry", self, w, h ) end
		local th = getTheme()
		if self.m_bBackground then
			local focused = self:HasFocus()
			local border = focused and th.accent or th.border
			local bg = self:GetDisabled() and xgui.theme.alpha( th.input, 150 ) or ( focused and th.inputFocus or th.input )
			xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, border )
		end
		if self.GetPlaceholderText and self:GetPlaceholderText() and self:GetPlaceholderText():Trim() ~= "" and self:GetText() == "" then
			local oldText = self:GetText()
			local str = self:GetPlaceholderText()
			if str:StartWith( "#" ) then str = str:sub( 2 ) end
			str = language.GetPhrase( str )
			self:SetText( str )
			self:DrawTextEntryText( th.textMuted, th.accent, th.accent )
			self:SetText( oldText )
			return
		end
		self:DrawTextEntryText( th.text, th.accent, th.accent )
	end
	return pnl
end

function xlib.makecombobox( t )
	local pnl = vgui.Create( "DComboBox", t.parent )
	t.w = t.w or 100
	t.h = t.h or 24
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	pnl:SetSize( t.w, t.h )
	pnl:SetZPos( t.zpos or 0 )
	pnl:SetFont( t.font or "XGUI_Body" )

	xlib.registerThemed( pnl, function( p, th )
		if isModernSkin() then p:SetTextColor( th.text ) end
	end )

	pnl.Paint = function( self, w, h )
		if not isModernSkin() then return derma.SkinHook( "Paint", "ComboBox", self, w, h ) end
		local th = getTheme()
		local active = self:IsMenuOpen() or self.Hovered
		local border = active and th.accent or th.border
		local bg = self:GetDisabled() and xgui.theme.alpha( th.button, 120 ) or ( active and th.buttonHover or th.button )
		xgui.theme.drawOutlinedRoundedBox( 3, 0, 0, w, h, bg, border )
		surface.SetDrawColor( active and th.accent or th.borderSubtle )
		surface.DrawRect( w - 22, 4, 1, h - 8 )
	end
	if IsValid( pnl.DropButton ) then
		pnl.DropButton.Paint = function( self, w, h )
			if not isModernSkin() then return derma.SkinHook( "Paint", "ComboDownArrow", self, w, h ) end
			local th = getTheme()
			local parent = self:GetParent()
			local active = IsValid( parent ) and ( parent:IsMenuOpen() or parent.Hovered )
			local col = ( IsValid( parent ) and parent:GetDisabled() ) and th.textDisabled or ( active and th.text or th.textMuted )
			local cx, cy = math.floor( w * 0.5 ), math.floor( h * 0.5 )
			draw.NoTexture()
			surface.SetDrawColor( col )
			surface.DrawPoly( {
				{ x = cx - 4, y = cy - 2 },
				{ x = cx + 4, y = cy - 2 },
				{ x = cx,     y = cy + 3 },
			} )
		end
	end

	--Create a textbox to use in place of the button
	if ( t.enableinput == true ) then
		pnl.TextEntry = vgui.Create( "DTextEntry", pnl )
		pnl.TextEntry.selectAll = t.selectall
		pnl.TextEntry:SetEditable( true )
		pnl.TextEntry:SetFont( t.font or "XGUI_Body" )
		xlib.registerThemed( pnl.TextEntry, function( p, th )
			if isModernSkin() then
				p:SetTextColor( th.text )
				p:SetCursorColor( th.accent )
				p:SetHighlightColor( th.accentMuted )
			end
		end )

		pnl.TextEntry.OnGetFocus = function( self )
			hook.Run( "OnTextEntryGetFocus", self )
			if ( pnl.Menu ) then
				pnl.Menu:Remove()
				pnl.Menu = nil
			end
		end

		pnl.GetValue = function( self ) return self.TextEntry:GetValue() end
		pnl.SetText = function( self, val ) self.TextEntry:SetValue( val ) end

		pnl.ChooseOption = function( self, value, index )
			if ( self.Menu ) then
				self.Menu:Remove()
				self.Menu = nil
			end
			self.TextEntry:SetText( value )
			self:OnSelect( index, value, self.Data[index] )
		end

		pnl.PerformLayout = function( self )
			self.DropButton:SetSize( 16, 16 )
			self.DropButton:AlignRight( 4 )
			self.DropButton:CenterVertical()
			self.TextEntry:SetSize( math.max( 0, self:GetWide() - 22 ), self:GetTall() )
		end
	end

	pnl:SetText( t.text or "" )
	applyTooltip( pnl, t )

	if t.choices then
		for i, v in ipairs( t.choices ) do
			pnl:AddChoice( v )
		end
	end

	function pnl:SetDisabled( val )
		self:SetMouseInputEnabled( not val )
		self:SetAlpha( val and 128 or 255 )
	end
	if t.disabled then pnl:SetDisabled( t.disabled ) end

	function pnl:OpenMenu()
		if ( #self.Choices == 0 ) then return end
		if ( IsValid( self.Menu ) ) then
			self.Menu:Remove()
			self.Menu = nil
		end
		self.Menu = DermaMenu()
		self.Menu:SetSkin( xgui.settings.skin )
		local th = getTheme()
		for k, v in pairs( self.Choices ) do
			if v == "--*" then
				self.Menu:AddSpacer()
			else
				local opt = self.Menu:AddOption( v, function() self:ChooseOption( v, k ) end )
				if IsValid( opt ) and isModernSkin() then
					opt:SetFont( "XGUI_Body" )
					opt:SetTextColor( th.text )
				end
			end
		end
		local x, y = self:LocalToScreen( 0, self:GetTall() )
		self.Menu:SetMinimumWidth( self:GetWide() )
		self.Menu:Open( x, y, false, self )
	end

	--Replicated Convar Updating
	if t.repconvar then
		xlib.checkRepCvarCreated( t.repconvar )
		if t.isNumberConvar then
			if t.numOffset == nil then t.numOffset = 1 end
			local cvar = GetConVar( t.repconvar ):GetInt()
			if tonumber( cvar ) and cvar + t.numOffset <= #pnl.Choices and cvar + t.numOffset > 0 then
				pnl:ChooseOptionID( cvar + t.numOffset )
			else
				pnl:SetText( "Invalid Convar Value" )
			end
			function pnl.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
				if cl_cvar == t.repconvar:lower() then
					if not IsValid( pnl ) then return end
					if tonumber( new_val ) and new_val + t.numOffset <= #pnl.Choices and new_val + t.numOffset > 0 then
						pnl:ChooseOptionID( new_val + t.numOffset )
					else
						pnl:SetText( "Invalid Convar Value" )
					end
				end
			end
			hook.Add( "ULibReplicatedCvarChanged", "XLIB_" .. t.repconvar, pnl.ConVarUpdated )
			function pnl:OnSelect( index )
				RunConsoleCommand( t.repconvar, tostring( index - t.numOffset ) )
			end
		else
			pnl:SetText( GetConVar( t.repconvar ):GetString() )
			function pnl.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
				if cl_cvar == t.repconvar:lower() then
					if not IsValid( pnl ) then return end
					if t.convarblanklabel and new_val == "" then new_val = t.convarblanklabel end
					pnl:SetText( new_val )
				end
			end
			hook.Add( "ULibReplicatedCvarChanged", "XLIB_" .. t.repconvar, pnl.ConVarUpdated )
			function pnl:OnSelect( index, value )
				if t.convarblanklabel and value == "<not specified>" then value = "" end
				RunConsoleCommand( t.repconvar, value )
			end
		end
	end

	return pnl
end

function xlib.maketree( t )
	local pnl = vgui.Create( "DTree", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.w or t.h then pnl:SetSize( t.w or 100, t.h or 100 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	xlib.styleScrollBar( pnl:GetVBar() )

	function pnl:Clear()
		if self.RootNode.ChildNodes then
			for _, node in ipairs( self.RootNode.ChildNodes:GetChildren() ) do
				node:Remove()
			end
			self.m_pSelectedItem = nil
			self:InvalidateLayout()
		end
	end
	return pnl
end

function xlib.makecolorpicker( t )
	local pnl = vgui.Create( "xlibColorPanel", t.parent )
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.noalphamodetwo then pnl:NoAlphaModeTwo() end
	if t.addalpha then
		pnl:AddAlphaBar()
		if t.alphamodetwo then pnl:AlphaModeTwo() end
	end
	if t.color then pnl:SetColor( t.color ) end
	if t.repconvar then
		xlib.checkRepCvarCreated( t.repconvar )
		local col = GetConVar( t.repconvar ):GetString()
		if col == "0" then col = "0 0 0" end
		col = string.Split( col, " " )
		pnl:SetColor( Color( col[1], col[2], col[3] ) )
		function pnl.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
			if cl_cvar == t.repconvar:lower() then
				if not IsValid( pnl ) then return end
				local col = string.Split( new_val, " " )
				pnl:SetColor( Color( col[1], col[2], col[3] ) )
			end
		end
		hook.Add( "ULibReplicatedCvarChanged", "XLIB_" .. t.repconvar, pnl.ConVarUpdated )
		function pnl:OnChange( color )
			RunConsoleCommand( t.repconvar, color.r .. " " .. color.g .. " " .. color.b )
		end
	end
	return pnl
end

--Thanks to Megiddo for this code! :D
function xlib.wordWrap( text, width, font )
	surface.SetFont( font )
	if not surface.GetTextSize( "" ) then
		surface.SetFont( "default" )
	end
	text = text:Trim()
	local output = ""
	local pos_start, pos_end = 1, 1
	while true do
		local begin, stop = text:find( "%s+", pos_end + 1 )

		if ( surface.GetTextSize( text:sub( pos_start, begin or -1 ):Trim() ) > width and pos_end - pos_start > 0 ) then
			output = output .. text:sub( pos_start, pos_end ):Trim() .. "\n"
			pos_start = pos_end + 1
			pos_end = pos_end + 1
		else
			pos_end = stop
		end

		if not stop then
			output = output .. text:sub( pos_start ):Trim()
			break
		end
	end
	return output
end

function xlib.makeprogressbar( t )
	local pnl = vgui.Create( "DProgress", t.parent )
	pnl.Label = xlib.makelabel{ x=6, y=3, w=( t.w or 100 ), font="XGUI_SmallBold", parent=pnl }
	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	pnl:SetSize( t.w or 100, t.h or 22 )
	pnl:SetFraction( t.value or 0 )
	if t.skin then pnl:SetSkin( t.skin ) end
	if t.visible ~= nil then pnl:SetVisible( t.visible ) end
	return pnl
end

function xlib.checkRepCvarCreated( cvar )
	if GetConVar( cvar ) == nil then
		CreateClientConVar( cvar:lower(), 0, false, false )
	end
end

function xlib.makeslider( t )
	local pnl = vgui.Create( "DNumSlider", t.parent )

	pnl.PerformLayout = function() end

	if t.x or t.y then pnl:SetPos( t.x or 0, t.y or 0 ) end
	pnl:SetWide( t.w or 100 )
	pnl:SetTall( t.h or 24 )
	pnl:SetText( t.label or "" )
	if t.dock then pnl:Dock( t.dock ) end
	if t.dockmargin then pnl:DockMargin( t.dockmargin[1], t.dockmargin[2], t.dockmargin[3], t.dockmargin[4] ) end
	if t.dockpadding then pnl:DockPadding( t.dockpadding[1], t.dockpadding[2], t.dockpadding[3], t.dockpadding[4] ) end
	pnl:SetMinMax( t.min or 0, t.max or 100 )
	pnl:SetDecimals( t.decimal or 0 )
	pnl.TextArea:SetDrawBackground( true )
	pnl.TextArea:SetFont( "XGUI_Small" )
	pnl.TextArea.selectAll = t.selectall
	pnl.Label:SetFont( t.font or "XGUI_Small" )
	pnl.Label:SizeToContents()
	if t.zpos ~= nil then pnl:SetZPos( t.zpos ) end

	if t.textcolor then
		pnl.Label:SetTextColor( t.textcolor )
	else
		xlib.registerThemed( pnl, function( p, th )
			if isModernSkin() then
				p.Label:SetTextColor( th.textMuted )
				p.TextArea:SetTextColor( th.text )
				p.TextArea:SetCursorColor( th.accent )
				p.TextArea:SetHighlightColor( th.accentMuted )
			else
				p.Label:SetTextColor( SKIN and SKIN.text_dark or th.text )
			end
		end )
	end

	-- Modern horizontal slider rail paint
	pnl.Slider.Paint = function( self, w, h )
		if not isModernSkin() then return end
		local th = getTheme()
		local cy = math.floor( h * 0.5 )
		draw.RoundedBox( 2, 4, cy - 2, math.max( 0, w - 8 ), 4, th.border )
		local frac = math.Clamp( self:GetSlideX() or 0, 0, 1 )
		local fillW = math.floor( math.max( 0, w - 8 ) * frac )
		if fillW > 0 then
			draw.RoundedBox( 2, 4, cy - 2, fillW, 4, th.accent )
		end
	end

	if t.fixclip then pnl.Slider.Knob:NoClipping( false ) end

	if t.convar then pnl:SetConVar( t.convar ) end
	applyTooltip( pnl, t )

	--Support for enabling/disabling slider
	pnl.SetDisabled = function( self, val )
		pnl:SetAlpha( val and 128 or 255 )
		pnl:SetEnabled( not val )
		pnl.TextArea:SetEnabled( not val )
		pnl.TextArea:SetMouseInputEnabled( not val )
		pnl.Scratch:SetMouseInputEnabled( not val )
		pnl.Slider:SetMouseInputEnabled( not val )
	end
	if t.disabled then pnl:SetDisabled( t.disabled ) end

	pnl:SizeToContents()

	pnl.GetValue = function( self ) return tonumber( self.TextArea:GetValue() ) end
	function pnl.SetValue( self, val )
		if ( val == nil ) then return end
		if t.clampmin then val = math.max( tonumber( val ) or 0, self:GetMin() ) end
		if t.clampmax then val = math.min( tonumber( val ) or 0, self:GetMax() ) end
		self.Scratch:SetValue( val )
		self.ValueUpdated( val )
		self:ValueChanged( val )
	end
	function pnl.ValueChanged( self, val )
		if t.clampmin then val = math.max( tonumber( val ) or 0, self:GetMin() ) end
		if t.clampmax then val = math.min( tonumber( val ) or 0, self:GetMax() ) end
		self.Slider:SetSlideX( self.Scratch:GetFraction( val ) )
		if ( self.TextArea ~= vgui.GetKeyboardFocus() ) then
			self.TextArea:SetValue( self.Scratch:GetTextValue() )
		end
		self:OnValueChanged( val )
	end

	--Textbox
	function pnl.ValueUpdated( value )
		pnl.TextArea:SetText( string.format( "%." .. ( pnl.Scratch:GetDecimals() ) .. "f", tonumber( value ) or 0 ) )
	end
	pnl.TextArea.OnTextChanged = function() end
	function pnl.TextArea:OnEnter()
		pnl.TextArea:SetText( string.format( "%." .. ( pnl.Scratch:GetDecimals() ) .. "f", tonumber( pnl.TextArea:GetText() ) or 0 ) )
		if pnl.OnEnter then pnl:OnEnter() end
	end
	function pnl.TextArea:OnLoseFocus()
		pnl:SetValue( pnl.TextArea:GetText() )
		hook.Call( "OnTextEntryLoseFocus", nil, self )
	end

	--Slider
	local pnl_val
	function pnl:TranslateSliderValues( x, y )
		pnl_val = self.Scratch:GetMin() + ( x * self.Scratch:GetRange() )
		pnl.ValueUpdated( pnl_val )
		self.Scratch:SetFraction( x )

		return self.Scratch:GetFraction(), y
	end
	local tmpfunc = pnl.Slider.Knob.OnMouseReleased
	pnl.Slider.Knob.OnMouseReleased = function( self, mcode )
		tmpfunc( self, mcode )
		pnl.Slider:OnMouseReleased( mcode )
	end
	local tmpfunc2 = pnl.Slider.SetDragging
	pnl.Slider.SetDragging = function( self, bval )
		tmpfunc2( self, bval )
		if ( not bval ) then pnl:SetValue( pnl.TextArea:GetText() ) end
	end
	pnl.Slider.OnMouseReleased = function( self, mcode )
		self:SetDragging( false )
		self:MouseCapture( false )
	end

	--Scratch
	function pnl.Scratch:OnCursorMoved( x, y )
		if ( not self:GetActive() ) then return end

		x = x - math.floor( self:GetWide() * 0.5 )
		y = y - math.floor( self:GetTall() * 0.5 )

		local zoom = self:GetZoom()
		local ControlScale = 100 / zoom
		local maxzoom = 20
		if ( self:GetDecimals() ) then
			maxzoom = 10000
		end
		zoom = math.Clamp( zoom + ( ( y * -0.6 ) / ControlScale ), 0.01, maxzoom )
		self:SetZoom( zoom )

		local value = self:GetFloatValue()
		value = math.Clamp( value + ( x * ControlScale * 0.002 ), self:GetMin(), self:GetMax() )
		self:SetFloatValue( value )
		pnl_val = value
		pnl.ValueUpdated( pnl_val )

		self:LockCursor()
	end
	pnl.Scratch.OnMouseReleased = function( self, mousecode )
		g_Active = nil

		self:SetActive( false )
		self:MouseCapture( false )
		self:SetCursor( "sizewe" )

		pnl:SetValue( pnl.TextArea:GetText() )
	end

	if t.value then pnl:SetValue( t.value ) end

	--Replicated Convar Updating
	if t.repconvar then
		xlib.checkRepCvarCreated( t.repconvar )
		pnl:SetValue( GetConVar( t.repconvar ):GetFloat() )
		function pnl.ConVarUpdated( sv_cvar, cl_cvar, ply, old_val, new_val )
			if cl_cvar == t.repconvar:lower() then
				if ( IsValid( pnl ) ) then
					pnl:SetValue( new_val )
				end
			end
		end
		hook.Add( "ULibReplicatedCvarChanged", "XLIB_" .. t.repconvar, pnl.ConVarUpdated )
		function pnl:OnValueChanged( val )
			RunConsoleCommand( t.repconvar, tostring( val ) )
		end
		pnl.ConVarNumberThink = function() end
		pnl.ConVarStringThink = function() end
		pnl.ConVarChanged = function() end
	end

	return pnl
end

-----------------------------------------
--A stripped-down customized DPanel allowing for textbox input!
-----------------------------------------
local PANEL = {}
AccessorFunc( PANEL, "m_bPaintBackground", "PaintBackground" )
Derma_Hook( PANEL, "Paint", "Paint", "Panel" )
Derma_Hook( PANEL, "ApplySchemeSettings", "Scheme", "Panel" )

function PANEL:Init()
	self:SetPaintBackground( true )
end

derma.DefineControl( "xlib_Panel", "", PANEL, "EditablePanel" )


-----------------------------------------
--Color Picker Control (xlibColorPanel)
-----------------------------------------
local PANEL = {}
function PANEL:Init()
	self.showAlpha = false

	self:SetSize( 130, 135 )

	self.RGBBar = vgui.Create( "DRGBPicker", self )
	self.RGBBar.OnChange = function( ctrl, color )
		if ( self.showAlpha ) then
			color.a = self.txtA:GetValue()
		end
		self:SetBaseColor( color )
	end
	self.RGBBar:SetSize( 15, 100 )
	self.RGBBar:SetPos( 5, 5 )
	self.RGBBar.OnMouseReleased = function( self, mcode )
		self:MouseCapture( false )
		self:OnCursorMoved( self:CursorPos() )
		self:GetParent():OnChange( self:GetParent():GetColor() )
	end
	function self.RGBBar:SetColor( color )
		local h, s, v = ColorToHSV( color )
		self.LastY = ( 1 - h / 360 ) * self:GetTall()
	end

	self.ColorCube = vgui.Create( "DColorCube", self )
	self.ColorCube.OnUserChanged = function( ctrl ) self:ColorCubeChanged( ctrl ) end
	self.ColorCube:SetSize( 100, 100 )
	self.ColorCube:SetPos( 25, 5 )
	self.ColorCube.OnMouseReleased = function( self, mcode )
		self:SetDragging( false )
		self:MouseCapture( false )
		self:GetParent():OnChange( self:GetParent():GetColor() )
	end
	self.ColorCube.Knob.OnMouseReleased = function( self, mcode )
		self:GetParent():GetParent():OnChange( self:GetParent():GetParent():GetColor() )
		return DLabel.OnMouseReleased( self, mcode )
	end

	local function bindChannelWang( wang, makeColor )
		wang.OnValueChanged = function( self, val )
			local p = self:GetParent()
			p:SetColor( makeColor( p, val ) )
		end
		wang.OnEnter = function( self )
			local val = tonumber( self:GetValue() )
			if not val then val = 0 end
			self:OnValueChanged( val )
		end
		wang.OnTextChanged = function( self )
			local val = tonumber( self:GetValue() )
			if not val then val = 0 end
			if val ~= math.Clamp( val, 0, 255 ) then self:SetValue( math.Clamp( val, 0, 255 ) ) end
			self:GetParent():UpdateColorText()
		end
		wang.OnLoseFocus = function( self )
			if not tonumber( self:GetValue() ) then self:SetValue( "0" ) end
			local p = self:GetParent()
			p:OnChange( p:GetColor() )
			hook.Call( "OnTextEntryLoseFocus", nil, self )
		end
		wang.Up.DoClick = function( button, mcode )
			wang:SetValue( tonumber( wang:GetValue() ) + 1 )
			wang:GetParent():OnChange( wang:GetParent():GetColor() )
		end
		wang.Down.DoClick = function( button, mcode )
			wang:SetValue( tonumber( wang:GetValue() ) - 1 )
			wang:GetParent():OnChange( wang:GetParent():GetColor() )
		end
		function wang.OnMouseReleased( self, mousecode )
			if ( self.Dragging ) then
				self:GetParent():OnChange( self:GetParent():GetColor() )
				self:EndWang()
				return
			end
		end
	end

	self.txtR = xlib.makenumberwang{ x=7, y=110, w=35, value=255, parent=self }
	bindChannelWang( self.txtR, function( p, val )
		return Color( val, p.txtG:GetValue(), p.txtB:GetValue(), p.showAlpha and p.txtA:GetValue() )
	end )

	self.txtG = xlib.makenumberwang{ x=47, y=110, w=35, value=100, parent=self }
	bindChannelWang( self.txtG, function( p, val )
		return Color( p.txtR:GetValue(), val, p.txtB:GetValue(), p.showAlpha and p.txtA:GetValue() )
	end )

	self.txtB = xlib.makenumberwang{ x=87, y=110, w=35, value=100, parent=self }
	bindChannelWang( self.txtB, function( p, val )
		return Color( p.txtR:GetValue(), p.txtG:GetValue(), val, p.showAlpha and p.txtA:GetValue() )
	end )

	self:SetColor( Color( 255, 0, 0, 255 ) )
end

function PANEL:AddAlphaBar()
	self.showAlpha = true
	self.txtA = xlib.makenumberwang{ x=150, y=82, w=35, value=255, parent=self }
	self.txtA.OnValueChanged = function( self, val )
		local p = self:GetParent()
		p:SetColor( Color( p.txtR:GetValue(), p.txtG:GetValue(), p.txtB:GetValue(), val ) )
	end
	self.txtA.OnEnter = function( self )
		local val = tonumber( self:GetValue() )
		if not val then val = 0 end
		self:OnValueChanged( val )
	end
	self.txtA.OnTextChanged = function( self )
		local p = self:GetParent()
		local val = tonumber( self:GetValue() )
		if not val then val = 0 end
		if val ~= math.Clamp( val, 0, 255 ) then self:SetValue( math.Clamp( val, 0, 255 ) ) end
		p.AlphaBar:SetValue( val / 255 )
		p:OnChangeImmediate( p:GetColor() )
	end
	self.txtA.OnLoseFocus = function( self )
		if not tonumber( self:GetValue() ) then self:SetValue( "0" ) end
		local p = self:GetParent()
		p:OnChange( p:GetColor() )
		hook.Call( "OnTextEntryLoseFocus", nil, self )
	end
	self.txtA.Up.DoClick = function( button, mcode )
		self.txtA:SetValue( tonumber( self.txtA:GetValue() ) + 1 )
		self.txtA:GetParent():OnChange( self.txtA:GetParent():GetColor() )
	end
	self.txtA.Down.DoClick = function( button, mcode )
		self.txtA:SetValue( tonumber( self.txtA:GetValue() ) - 1 )
		self.txtA:GetParent():OnChange( self.txtA:GetParent():GetColor() )
	end
	function self.txtA.OnMouseReleased( self, mousecode )
		if ( self.Dragging ) then
			self:GetParent():OnChange( self:GetParent():GetColor() )
			self:EndWang()
			return
		end
	end

	self.AlphaBar = vgui.Create( "DAlphaBar", self )
	self.AlphaBar.OnChange = function( ctrl, alpha ) self:SetColorAlpha( math.floor( ( alpha * 255 ) ) ) end
	self.AlphaBar:SetPos( 25, 5 )
	self.AlphaBar:SetSize( 15, 100 )
	self.AlphaBar:SetValue( 1 )
	self.AlphaBar.OnMouseReleased = function( self, mcode )
		self:MouseCapture( false )
		self:OnCursorMoved( self:CursorPos() )
		self:GetParent():OnChange( self:GetParent():GetColor() )
	end

	self.ColorCube:SetPos( 45, 5 )
	self:SetSize( 190, 110 )
	self.txtR:SetPos( 150, 7 )
	self.txtG:SetPos( 150, 32 )
	self.txtB:SetPos( 150, 57 )
end

function PANEL:AlphaModeTwo()
	self:SetSize( 156, 135 )
	self.AlphaBar:SetPos( 28, 5 )
	self.ColorCube:SetPos( 51, 5 )
	self.txtR:SetPos( 5, 110 )
	self.txtG:SetPos( 42, 110 )
	self.txtB:SetPos( 79, 110 )
	self.txtA:SetPos( 116, 110 )
end

function PANEL:NoAlphaModeTwo()
	self:SetSize( 170, 110 )
	self.txtR:SetPos( 130, 7 )
	self.txtG:SetPos( 130, 32 )
	self.txtB:SetPos( 130, 57 )
end

function PANEL:UpdateColorText()
	self.RGBBar:SetColor( Color( self.txtR:GetValue(), self.txtG:GetValue(), self.txtB:GetValue(), self.showAlpha and self.txtA:GetValue() ) )
	self.ColorCube:SetColor( Color( self.txtR:GetValue(), self.txtG:GetValue(), self.txtB:GetValue(), self.showAlpha and self.txtA:GetValue() ) )
	if ( self.showAlpha ) then self.AlphaBar:SetBarColor( Color( self.txtR:GetValue(), self.txtG:GetValue(), self.txtB:GetValue(), 255 ) ) end
	self:OnChangeImmediate( self:GetColor() )
end

function PANEL:SetColor( color )
	self.RGBBar:SetColor( color )
	self.ColorCube:SetColor( color )

	if tonumber( self.txtR:GetValue() ) ~= color.r then self.txtR:SetText( color.r or 255 ) end
	if tonumber( self.txtG:GetValue() ) ~= color.g then self.txtG:SetText( color.g or 0 ) end
	if tonumber( self.txtB:GetValue() ) ~= color.b then self.txtB:SetText( color.b or 0 ) end

	if ( self.showAlpha ) then
		self.txtA:SetText( color.a or 0 )
		self.AlphaBar:SetBarColor( Color( color.r, color.g, color.b ) )
		self.AlphaBar:SetValue( ( ( color.a or 0 ) / 255 ) )
	end

	self:OnChangeImmediate( color )
end

function PANEL:SetBaseColor( color )
	self.ColorCube:SetBaseRGB( color )

	self.txtR:SetText( self.ColorCube.m_OutRGB.r )
	self.txtG:SetText( self.ColorCube.m_OutRGB.g )
	self.txtB:SetText( self.ColorCube.m_OutRGB.b )

	if ( self.showAlpha ) then
		self.AlphaBar:SetBarColor( Color( self:GetColor().r, self:GetColor().g, self:GetColor().b ) )
	end
	self:OnChangeImmediate( self:GetColor() )
end

function PANEL:SetColorAlpha( alpha )
	if ( self.showAlpha ) then
		alpha = alpha or 0
		self.txtA:SetValue( alpha )
	end
end

function PANEL:ColorCubeChanged( cube )
	self.txtR:SetText( cube.m_OutRGB.r )
	self.txtG:SetText( cube.m_OutRGB.g )
	self.txtB:SetText( cube.m_OutRGB.b )
	if ( self.showAlpha ) then
		self.AlphaBar:SetBarColor( Color( self:GetColor().r, self:GetColor().g, self:GetColor().b ) )
	end
	self:OnChangeImmediate( self:GetColor() )
end

function PANEL:GetColor()
	local color = Color( self.txtR:GetValue(), self.txtG:GetValue(), self.txtB:GetValue() )
	if ( self.showAlpha ) then
		color.a = self.txtA:GetValue()
	else
		color.a = 255
	end
	return color
end

function PANEL:PerformLayout()
	self:SetColor( Color( self.txtR:GetValue(), self.txtG:GetValue(), self.txtB:GetValue(), self.showAlpha and self.txtA:GetValue() ) )
end

function PANEL:OnChangeImmediate( color )
	--For override
end

function PANEL:OnChange( color )
	--For override
end

vgui.Register( "xlibColorPanel", PANEL, "DPanel" )


-- Create font for Ban Message preview to match the font used in the actual banned/disconnect dialog.
surface.CreateFont( "DefaultLarge", {
	font = "Tahoma",
	size = 16,
	weight = 0,
} )

-------------------------
--Custom Animation System (with Cubic Ease-Out)
-------------------------
local xlibAnimation = {}
xlibAnimation.__index = xlibAnimation

function xlib.anim( runFunc, startFunc, endFunc )
	local anim = {}
	anim.runFunc = runFunc
	anim.startFunc = startFunc
	anim.endFunc = endFunc
	setmetatable( anim, xlibAnimation )
	return anim
end

xlib.animTypes = {}
xlib.registerAnimType = function( name, runFunc, startFunc, endFunc )
	xlib.animTypes[name] = xlib.anim( runFunc, startFunc, endFunc )
end

function xlibAnimation:Start( Length, Data )
	self.startFunc( Data )
	if ( Length == 0 ) then
		self.endFunc( Data )
		xlib.animQueue_call()
	else
		self.Length = Length
		self.StartTime = SysTime()
		self.EndTime = SysTime() + Length
		self.Data = Data
		table.insert( xlib.activeAnims, self )
	end
end

function xlibAnimation:Stop()
	self.runFunc( 1, self.Data )
	self.endFunc( self.Data )
	for i, v in ipairs( xlib.activeAnims ) do
		if v == self then table.remove( xlib.activeAnims, i ) break end
	end
	xlib.animQueue_call()
end

function xlibAnimation:Run()
	local CurTime = SysTime()
	local delta = math.Clamp( ( CurTime - self.StartTime ) / self.Length, 0, 1 )
	if ( CurTime > self.EndTime ) then
		self:Stop()
	else
		self.runFunc( delta, self.Data )
	end
end

--Animation Ticker
xlib.activeAnims = {}
xlib.animRun = function()
	for _, v in ipairs( xlib.activeAnims ) do
		v.Run( v )
	end
end
hook.Add( "XLIBDoAnimation", "xlib_runAnims", xlib.animRun )

-------------------------
--Animation chain manager
-------------------------
xlib.animQueue = {}
xlib.animBackupQueue = {}
xlib.animStep = 0

xlib.animQueue_start = function()
	if xlib.animRunning then
		xlib.animQueue_forceStop()
		return
	end
	xlib.curAnimStep = xlib.animStep
	xlib.animStep = 0
	xlib.animQueue_call()
end

xlib.animQueue_forceStop = function()
	xlib.curAnimStep = -1
	if type( xlib.animRunning ) == "table" then xlib.animRunning:Stop() end
end

xlib.animQueue_call = function()
	if #xlib.animQueue > 0 then
		local func = xlib.animQueue[1]
		table.remove( xlib.animQueue, 1 )
		func()
	else
		xlib.animRunning = nil
		if #xlib.animBackupQueue > 0 then
			xlib.animQueue = table.Copy( xlib.animBackupQueue )
			xlib.animBackupQueue = {}
			xlib.animQueue_start()
		end
	end
end

xlib.addToAnimQueue = function( obj, ... )
	local arg = { ... }
	local outTable = xlib.animRunning and xlib.animBackupQueue or xlib.animQueue

	if type( obj ) == "function" then
		table.insert( outTable, function() xlib.animRunning = true  obj( unpack( arg ) )  xlib.animQueue_call() end )
	elseif type( obj ) == "string" and xlib.animTypes[obj] then
		local length = arg[2] or xgui.settings.animTime or 1
		xlib.animStep = xlib.animStep + 1
		table.insert( outTable, function() xlib.animRunning = xlib.animTypes[obj]  xlib.animRunning:Start( ( xlib.curAnimStep ~= -1 and ( length / xlib.curAnimStep ) or 0 ), arg[1] ) end )
	else
		Msg( "Error: XLIB recieved an invalid animation call! TYPE:" .. type( obj ) .. " VALUE:" .. tostring( obj ) .. "\n" )
	end
end

-------------------------
--Default Animation Types (Cubic Ease-Out)
-------------------------
local function easeOutCubic( t )
	local inv = 1 - math.Clamp( t, 0, 1 )
	return 1 - inv * inv * inv
end

--Slide animation
local function slideAnim_run( delta, data )
	if not IsValid( data.panel ) then return end
	local e = easeOutCubic( delta )
	data.panel:SetPos( data.startx + ( ( data.endx - data.startx ) * e ), data.starty + ( ( data.endy - data.starty ) * e ) )
end

local function slideAnim_start( data )
	if not IsValid( data.panel ) then return end
	data.panel:SetPos( data.startx, data.starty )
	if data.setvisible == true then
		ULib.queueFunctionCall( data.panel.SetVisible, data.panel, true )
	end
end

local function slideAnim_end( data )
	if not IsValid( data.panel ) then return end
	data.panel:SetPos( data.endx, data.endy )
	if data.setvisible == false then
		data.panel:SetVisible( false )
	end
end
xlib.registerAnimType( "pnlSlide", slideAnim_run, slideAnim_start, slideAnim_end )

--Fade animation
local function fadeAnim_run( delta, data )
	local e = easeOutCubic( delta )
	if IsValid( data.panelOut ) then data.panelOut:SetAlpha( 255 - ( e * 255 ) ) data.panelOut:SetVisible( true ) end
	if IsValid( data.panelIn ) then data.panelIn:SetAlpha( 255 * e ) data.panelIn:SetVisible( true ) end
end

local function fadeAnim_start( data )
	if IsValid( data.panelOut ) then data.panelOut:SetAlpha( 255 ) data.panelOut:SetVisible( true ) end
	if IsValid( data.panelIn ) then data.panelIn:SetAlpha( 0 ) data.panelIn:SetVisible( true ) end
end

local function fadeAnim_end( data )
	if IsValid( data.panelOut ) then data.panelOut:SetVisible( false ) end
	if IsValid( data.panelIn ) then data.panelIn:SetAlpha( 255 ) end
end
xlib.registerAnimType( "pnlFade", fadeAnim_run, fadeAnim_start, fadeAnim_end )


-------------------------
-- Modern Themed Modals (Confirm & Notice)
-------------------------
local activeConfirmClose = nil
hook.Add( "OnPauseMenuShow", "XLIB_ModalEscapeToClose", function()
	if activeConfirmClose then
		local fn = activeConfirmClose
		activeConfirmClose = nil
		fn( true )
		return false
	end
end, HOOK_HIGH )

function xlib.confirm( text, title, yesText, yesFn, noText, noFn, opts )
	opts = opts or {}
	local backdrop = vgui.Create( "EditablePanel" )
	backdrop:SetSize( ScrW(), ScrH() )
	backdrop:SetPos( 0, 0 )
	backdrop:MakePopup()
	backdrop:SetZPos( 32000 )
	backdrop:SetAlpha( 0 )
	backdrop:AlphaTo( 255, 0.12, 0 )
	backdrop.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 145 )
		surface.DrawRect( 0, 0, w, h )
	end

	local function closeModal( runNo )
		if activeConfirmClose == closeModal then activeConfirmClose = nil end
		if not IsValid( backdrop ) then return end
		backdrop:Remove()
		if runNo and noFn then noFn() end
	end
	activeConfirmClose = closeModal

	backdrop.OnMousePressed = function( self, code )
		if code == MOUSE_LEFT then closeModal( true ) end
	end
	backdrop.OnKeyCodePressed = function( self, code )
		if code == KEY_ESCAPE then
			gui.HideGameUI()
			closeModal( true )
		end
	end

	local modalW = math.min( opts.w or 420, ScrW() - 32 )
	local modal = vgui.Create( "DPanel", backdrop )
	modal:SetWide( modalW )
	modal.Paint = function( self, w, h )
		local th = getTheme()
		draw.RoundedBox( 10, 0, 0, w, h, th.border )
		draw.RoundedBox( 9, 1, 1, w - 2, h - 2, th.card )
		draw.RoundedBoxEx( 9, 1, 1, w - 2, 38, th.header or th.surface, true, true, false, false )
		surface.SetDrawColor( th.borderSubtle )
		surface.DrawRect( 1, 38, w - 2, 1 )
		draw.SimpleText( title or "Confirm", "XGUI_Header", 16, 19, th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	local closeX = vgui.Create( "DButton", modal )
	closeX:SetSize( 28, 26 )
	closeX:SetPos( modalW - 34, 6 )
	closeX:SetText( "" )
	closeX.Paint = function( self, w, h )
		local th = getTheme()
		if self.Hovered then draw.RoundedBox( 6, 0, 0, w, h, th.danger ) end
		local col = self.Hovered and Color( 255, 255, 255 ) or th.textMuted
		surface.SetDrawColor( col )
		local cx, cy = math.floor( w * 0.5 ), math.floor( h * 0.5 )
		surface.DrawLine( cx - 4, cy - 4, cx + 4, cy + 4 )
		surface.DrawLine( cx + 4, cy - 4, cx - 4, cy + 4 )
	end
	closeX.DoClick = function() closeModal( true ) end

	local wrapped = xlib.wordWrap( tostring( text or "" ), modalW - 32, "XGUI_Body" )
	local msgLbl = xlib.makelabel{ x = 16, y = 50, w = modalW - 32, label = wrapped, font = "XGUI_Body", parent = modal }
	msgLbl:SizeToContentsY()

	local bodyBottom = 50 + msgLbl:GetTall() + 18
	local btnH = 30
	local modalH = bodyBottom + btnH + 14
	modal:SetTall( modalH )
	modal:Center()

	surface.SetFont( "XGUI_BodyBold" )
	local yesBtn = xlib.makebutton{
		w = math.max( 96, surface.GetTextSize( yesText or "Confirm" ) + 32 ),
		h = btnH,
		variant = opts.danger and "danger" or "primary",
		font = "XGUI_BodyBold",
		label = yesText or "Confirm",
		parent = modal,
	}
	yesBtn:SetPos( modalW - yesBtn:GetWide() - 16, bodyBottom )
	yesBtn.DoClick = function()
		closeModal( false )
		if yesFn then yesFn() end
	end

	if noText ~= false then
		surface.SetFont( "XGUI_Body" )
		local noW = math.max( 86, surface.GetTextSize( noText or "Cancel" ) + 28 )
		local noBtn = xlib.makebutton{
			w = noW,
			h = btnH,
			label = noText or "Cancel",
			parent = modal,
		}
		noBtn:SetPos( modalW - yesBtn:GetWide() - noW - 24, bodyBottom )
		noBtn.DoClick = function()
			closeModal( true )
		end
	end

	return backdrop
end

function xlib.notice( text, title, okText, okFn )
	return xlib.confirm( text, title or "Notice", okText or "OK", okFn, false, nil )
end


-------------------------
-- Convar/Listen helpers
-------------------------
xlib.ifListenHost = function( value )
	if LocalPlayer():IsListenServerHost() then return value end
	return nil
end
xlib.ifNotListenHost = function( value )
	if not LocalPlayer():IsListenServerHost() then return value end
	return nil
end
