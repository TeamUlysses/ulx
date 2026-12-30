--Settings module v3 for ULX GUI -- Modern Segmented Tab Bar + Legacy Compatibility
--Holds the various setting modules (Sandbox, Server, Client, plus third-party setting modules).

local settings = xlib.makepanel{ parent = xgui.null, transparent = true }
settings.xguiResponsive = true

local autorefreshTabName
if xgui.settings_tabs and xgui.settings_tabs:GetActiveTab() then
	autorefreshTabName = xgui.settings_tabs:GetActiveTab():GetValue()
end

local tabBar = vgui.Create( "DPanel", settings )
tabBar:Dock( TOP )
tabBar:SetTall( 28 )
tabBar:DockMargin( 0, 0, 0, 6 )
tabBar.Paint = function( self, w, h )
	local th = xgui.theme.get()
	surface.SetDrawColor( th.border )
	surface.DrawRect( 0, h - 1, w, 1 )
end

local tabScroller = vgui.Create( "DHorizontalScroller", tabBar )
tabScroller:Dock( FILL )
tabScroller:SetOverlap( -2 )

local contentHost = xlib.makepanel{ dock = FILL, transparent = true, parent = settings }

xgui.settings_tabs = contentHost
xgui.settings_tabs.Items = {}
xgui.settings_tabs.m_pActiveTab = nil

function xgui.settings_tabs:GetActiveTab()
	return self.m_pActiveTab
end

function xgui.settings_tabs:Clear()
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
	tabScroller.Panels = {}
end

function xgui.settings_tabs:AddSheet( label, panel, material, noStretchX, noStretchY, tooltip )
	local displayPanel = panel
	local wrapper = nil

	if panel.xguiResponsive then
		panel:SetParent( self )
		panel:Dock( FILL )
		panel:SetVisible( false )
	else
		wrapper = xgui.wrapLegacyPanel( self, panel, 584, 332 )
		wrapper:SetVisible( false )
		displayPanel = wrapper
	end

	local tabBtn = vgui.Create( "DButton", tabScroller )
	tabBtn:SetText( "" )
	tabBtn:SetTall( 28 )
	surface.SetFont( "XGUI_BodyBold" )
	local tw = surface.GetTextSize( label )
	tabBtn:SetWide( tw + ( material and 38 or 22 ) )
	tabBtn._label = label
	tabBtn._panel = displayPanel
	tabBtn._originalPanel = panel
	if tooltip and tooltip ~= "" then tabBtn:SetTooltip( tooltip ) end

	local iconMat = material and Material( material ) or nil

	function tabBtn:GetValue() return self._label end
	function tabBtn:GetPanel() return self._panel end
	function tabBtn:IsActive() return xgui.settings_tabs:GetActiveTab() == self end

	tabBtn.Paint = function( self, w, h )
		local th = xgui.theme.get()
		local active = self:IsActive()
		if active then
			draw.RoundedBoxEx( 3, 0, 0, w, h, th.border, true, true, false, false )
			draw.RoundedBoxEx( 2, 1, 1, w - 2, h - 1, th.bgWindow, true, true, false, false )
			surface.SetDrawColor( th.accent )
			surface.DrawRect( 1, 1, w - 2, 2 )
		else
			local yOff = 2
			local bg = self.Hovered and th.cardHover or th.surface
			draw.RoundedBoxEx( 3, 0, yOff, w, h - yOff - 1, th.borderSubtle, true, true, false, false )
			draw.RoundedBoxEx( 2, 1, yOff + 1, w - 2, h - yOff - 2, bg, true, true, false, false )
		end

		local textX = 10
		local contentY = active and math.floor( h * 0.5 ) + 1 or math.floor( ( h + 2 ) * 0.5 )
		if iconMat and not iconMat:IsError() then
			surface.SetDrawColor( 255, 255, 255, active and 255 or 210 )
			surface.SetMaterial( iconMat )
			surface.DrawTexturedRect( 9, contentY - 8, 16, 16 )
			textX = 30
		end

		local txtCol = active and th.text or ( self.Hovered and th.text or th.textMuted )
		draw.SimpleText( self._label, active and "XGUI_BodyBold" or "XGUI_Body", textX, contentY, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	tabBtn.DoClick = function( self )
		xgui.settings_tabs:SetActiveTab( self )
	end

	tabScroller:AddPanel( tabBtn )

	local sheet = {
		Name = label,
		Tab = tabBtn,
		Panel = displayPanel,
		OriginalPanel = panel,
		Wrapper = wrapper,
	}
	table.insert( self.Items, sheet )

	if not self.m_pActiveTab then
		self:SetActiveTab( tabBtn, true )
	end

	return sheet
end

function xgui.settings_tabs:SetActiveTab( active, ignoreAnim )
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

if autorefreshTabName then
	for _, sheet in ipairs( xgui.settings_tabs.Items ) do
		if sheet.Tab:GetValue() == autorefreshTabName then
			xgui.settings_tabs:SetActiveTab( sheet.Tab, true )
			break
		end
	end
end

xgui.addModule( "Settings", settings, "icon16/wrench.png" )
