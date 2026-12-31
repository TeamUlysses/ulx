--Client settings module for ULX GUI -- Modern Responsive Layout & Theme Customizer
--A settings module for modifying XGUI-based settings, theme presets, accent colors, and clientside submodules.

local client = xlib.makepanel{ parent = xgui.null, transparent = true }
client.xguiResponsive = true

---------------------------------
-- Left Card: Category List & Save
---------------------------------
local leftCard = xlib.makepanel{ dock = LEFT, w = 200, dockmargin = { 0, 0, 12, 0 }, dockpadding = { 10, 10, 10, 10 }, card = true, parent = client }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Client Settings", font = "XGUI_Header", parent = leftCard }

local saveBtn = xlib.makebutton{ dock = BOTTOM, h = 32, dockmargin = { 0, 8, 0, 0 }, variant = "primary", font = "XGUI_BodyBold", label = "Save Settings", parent = leftCard }
saveBtn.DoClick = function( self )
	xgui.saveClientSettings()
	self:SetText( "Saved!" )
	timer.Simple( 1.2, function()
		if IsValid( self ) then self:SetText( "Save Settings" ) end
	end )
end

client.catList = xlib.makelistview{ dock = FILL, rowheight = 26, headerheight = 0, parent = leftCard }
client.catList:AddColumn( "Clientside Settings" )
client.catList.Columns[1].DoClick = function() end

client.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local lw = math.Clamp( math.floor( w * 0.26 ), 145, 205 )
	if leftCard:GetWide() ~= lw then leftCard:SetWide( lw ) end
end

---------------------------------
-- Right Card: Active Submodule
---------------------------------
local rightCard = xlib.makepanel{ dock = FILL, dockpadding = { 14, 12, 14, 12 }, card = true, parent = client }
client.activeTitle = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 10 }, label = "Select a Category", font = "XGUI_Header", parent = rightCard }

client.panel = xlib.makepanel{ dock = FILL, transparent = true, parent = rightCard }
client.emptyHint = xlib.makelabel{ dock = FILL, label = "Choose a client settings category on the left.", font = "XGUI_Body", muted = true, align = 5, parent = client.panel }

client.catList.OnRowSelected = function( self, LineID, Line )
	local mod = xgui.modules.submodule[Line:GetValue( 2 )]
	if not mod then return end
	local nPanel = mod.panel
	if nPanel ~= client.curPanel then
		if IsValid( client.curPanel ) then
			client.curPanel:SetVisible( false )
		end
		client.curPanel = nPanel
		client.activeTitle:SetText( mod.name )
		client.activeTitle:SizeToContents()
		client.emptyHint:SetVisible( false )
		nPanel:SetVisible( true )
		nPanel:SetAlpha( 255 )
		if nPanel.onOpen then nPanel.onOpen() end
	end
end

function xgui.openClientModule( name )
	name = string.lower( name )
	for i = 1, #xgui.modules.submodule do
		local module = xgui.modules.submodule[i]
		if module.mtype == "client" and string.lower( module.name ) == name then
			if module.panel ~= client.curPanel then
				client.catList:ClearSelection()
				for j = 1, #client.catList.Lines do
					local line = client.catList.Lines[j]
					if string.lower( line:GetColumnText( 1 ) ) == name then
						client.catList:SelectItem( line )
						break
					end
				end
			end
			break
		end
	end
end

function client.processModules()
	client.catList:Clear()
	local firstLine = nil
	local selectedLine = nil
	for i, module in ipairs( xgui.modules.submodule ) do
		if module.mtype == "client" and ( not module.access or LocalPlayer():query( module.access ) ) then
			local w, h = module.panel:GetSize()
			if w == 0 and h == 0 then module.panel:SetSize( 425, 327 ) end
			module.panel:SetParent( client.panel )
			if module.panel.xguiResponsive then
				module.panel:Dock( FILL )
			else
				module.panel:Dock( NODOCK )
				module.panel:SetPos( 0, 0 )
			end
			local line = client.catList:AddLine( module.name, i )
			if not firstLine then firstLine = line end
			if module.panel == client.curPanel then
				selectedLine = line
			else
				module.panel:SetVisible( false )
			end
		end
	end
	client.catList:SortByColumn( 1, false )

	if selectedLine then
		client.curPanel = nil
		client.catList:SelectItem( selectedLine )
	elseif not client.curPanel and #client.catList.Lines > 0 then
		-- Auto-open Appearance & Theme by default for immediate discoverability
		local target = client.catList.Lines[1]
		for _, line in ipairs( client.catList.Lines ) do
			if line:GetColumnText( 1 ) == "Appearance & Theme" then
				target = line
				break
			end
		end
		client.catList:SelectItem( target )
	end
end
client.processModules()

xgui.hookEvent( "onProcessModules", nil, client.processModules, "xguiProcessModules" )
xgui.addSettingModule( "Client", client, "icon16/layout_content.png" )

--------------------Appearance & Theme Module--------------------
local themepnl = xlib.makescrollpanel{ parent = xgui.null }
themepnl.xguiResponsive = true

local presetHeaderRow = xlib.makepanel{ dock = TOP, h = 26, dockmargin = { 0, 0, 6, 6 }, transparent = true, parent = themepnl }
local openEditorBtn = xlib.makebutton{ dock = RIGHT, w = 132, h = 24, variant = "primary", font = "XGUI_SmallBold", label = "+ Theme Editor", tooltip = "Create, customize, import, or export your own XGUI themes", parent = presetHeaderRow }
openEditorBtn.DoClick = function()
	xgui.openClientModule( "Theme Editor" )
end
xlib.makelabel{ dock = FILL, label = "Theme Presets", font = "XGUI_BodyBold", parent = presetHeaderRow }

local presetGrid = xlib.makepanel{ dock = TOP, h = 76, dockmargin = { 0, 0, 6, 14 }, transparent = true, parent = themepnl }
local presetButtons = {}
local accentPicker
local openCustomThemeInEditor

local function rebuildPresetGrid()
	for _, btn in ipairs( presetButtons ) do
		if IsValid( btn ) then btn:Remove() end
	end
	presetButtons = {}

	local allIds = xgui.theme.getAllPresetIds()
	for _, presetId in ipairs( allIds ) do
		local preset = xgui.theme.getPreset( presetId )
		if preset then
			local btn = vgui.Create( "DButton", presetGrid )
			btn:SetText( "" )
			btn.presetId = presetId
			btn:SetTooltip( preset.name .. ( preset.isCustom and " (Custom — right-click to edit or share)" or " (Built-in preset)" ) )
			btn.Paint = function( self, w, h )
				local th = xgui.theme.get()
				local isSelected = ( xgui.settings.themePreset or "dark" ) == self.presetId
				local border = isSelected and th.accent or ( self.Hovered and th.border or th.borderSubtle )
				xgui.theme.drawOutlinedRoundedBox( 8, 0, 0, w, h, preset.bg, border )

				-- Mini preview mockup inside swatch card
				draw.RoundedBox( 4, 8, 8, 22, h - 32, preset.sidebar )
				draw.RoundedBox( 4, 34, 8, w - 42, h - 32, preset.card )
				draw.RoundedBox( 3, 40, 14, 28, 8, preset.defaultAccent )

				local labelTxt = preset.name
				draw.SimpleText( labelTxt, isSelected and "XGUI_SmallBold" or "XGUI_Small", 10, h - 13, preset.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				if isSelected then
					draw.RoundedBox( 4, w - 16, h - 17, 8, 8, th.accent )
				elseif preset.isCustom then
					draw.SimpleText( "★", "XGUI_Small", w - 12, 13, preset.defaultAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			btn.DoClick = function()
				xgui.theme.setPreset( presetId, preset.isCustom )
				if xgui.settings.skin ~= "XGUI_Modern" then
					xgui.settings.skin = "XGUI_Modern"
					xgui.anchor:SetSkin( "XGUI_Modern" )
					xgui.base:SetSkin( "XGUI_Modern" )
					if IsValid( xgui.null ) then xgui.null:SetSkin( "XGUI_Modern" ) end
				end
				if IsValid( accentPicker ) then
					accentPicker:SetColor( xgui.theme.get().accent )
				end
			end
			btn.OnMouseReleased = function( self, code )
				if code == MOUSE_RIGHT then
					local menu = DermaMenu()
					menu:SetSkin( xgui.settings.skin )
					menu:AddOption( preset.isCustom and "Edit in Theme Editor" or "Clone in Theme Editor", function()
						if openCustomThemeInEditor then openCustomThemeInEditor( presetId ) end
						xgui.openClientModule( "Theme Editor" )
					end ):SetIcon( "icon16/palette.png" )
					menu:AddOption( "Copy Shareable Theme Code", function()
						local codeStr = xgui.theme.exportCode( presetId )
						if codeStr then SetClipboardText( codeStr ) end
					end ):SetIcon( "icon16/page_copy.png" )
					if preset.isCustom then
						menu:AddSpacer()
						menu:AddOption( "Delete Custom Theme", function()
							xlib.confirm(
								"Are you sure you want to delete your custom theme \"" .. preset.name .. "\"?",
								"Delete Custom Theme",
								"Delete",
								function() xgui.theme.deleteCustom( presetId ) end,
								"Cancel",
								nil,
								{ danger = true }
							)
						end ):SetIcon( "icon16/delete.png" )
					end
					menu:Open()
					return
				end
				DButton.OnMouseReleased( self, code )
			end
			table.insert( presetButtons, btn )
		end
	end

	presetGrid:InvalidateLayout( true )
end

presetGrid.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local count = #presetButtons
	if count == 0 then return end
	local gap = 8
	local cols = w < 380 and 2 or 4
	local bh = w < 380 and 68 or 74
	local bw = math.floor( ( w - gap * ( cols - 1 ) ) / cols )
	for i, btn in ipairs( presetButtons ) do
		local idx = i - 1
		btn:SetPos( ( idx % cols ) * ( bw + gap ), math.floor( idx / cols ) * ( bh + gap ) )
		btn:SetSize( bw, bh )
	end
	local rows = math.ceil( count / cols )
	local targetH = rows * ( bh + gap ) - gap
	if self:GetTall() ~= targetH then self:SetTall( targetH ) end
end

rebuildPresetGrid()
hook.Add( "XGUIThemeListChanged", "xgui_RebuildPresetGrid", function()
	if IsValid( presetGrid ) then rebuildPresetGrid() end
end )

-- Accent Color Swatches + Picker
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Accent Color", font = "XGUI_BodyBold", parent = themepnl }

local swatchRow = xlib.makepanel{ dock = TOP, h = 34, dockmargin = { 0, 0, 6, 10 }, transparent = true, parent = themepnl }

for i, swatch in ipairs( xgui.theme.accentPresets ) do
	local sbtn = vgui.Create( "DButton", swatchRow )
	sbtn:Dock( LEFT )
	sbtn:SetWide( 32 )
	sbtn:DockMargin( 0, 0, 8, 0 )
	sbtn:SetText( "" )
	sbtn:SetTooltip( swatch.name )
	sbtn.Paint = function( self, w, h )
		local th = xgui.theme.get()
		local cur = th.accent
		local active = cur.r == swatch.color.r and cur.g == swatch.color.g and cur.b == swatch.color.b
		if active then
			draw.RoundedBox( 8, 0, 0, w, h, th.text )
			draw.RoundedBox( 6, 2, 2, w - 4, h - 4, swatch.color )
		else
			draw.RoundedBox( 8, 1, 1, w - 2, h - 2, swatch.color )
		end
	end
	sbtn.DoClick = function()
		xgui.theme.setAccent( swatch.color )
		if IsValid( accentPicker ) then
			accentPicker:SetColor( swatch.color )
		end
	end
end

local customAccentRow = xlib.makepanel{ dock = TOP, h = 120, dockmargin = { 0, 0, 6, 14 }, transparent = true, parent = themepnl }
accentPicker = xlib.makecolorpicker{ x = 0, y = 0, color = xgui.settings.accentColor, noalphamodetwo = true, parent = customAccentRow }
accentPicker.OnChangeImmediate = function( self, color )
	xgui.theme.setAccent( color )
	xgui.settings.infoColor = color
end

-- Window Size & Opacity
local layoutPanel = xlib.makepanel{ x = 190, y = 0, w = 260, h = 120, transparent = true, parent = customAccentRow }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Window Size (or drag bottom-right corner)", font = "XGUI_SmallBold", muted = true, parent = layoutPanel }
local sizeSelect = xlib.makecombobox{ dock = TOP, h = 26, dockmargin = { 0, 0, 0, 12 }, parent = layoutPanel }

local function refreshSizeChoices()
	if not IsValid( sizeSelect ) then return end
	sizeSelect:Clear()
	local curId = xgui.settings.windowSize or "normal"
	for _, sid in ipairs( xgui.theme.sizeOrder ) do
		sizeSelect:AddChoice( xgui.theme.getSizeLabel( sid ), sid )
	end
	if curId == "custom" and xgui.settings.customSize then
		sizeSelect:AddChoice( xgui.theme.getSizeLabel( "custom" ), "custom" )
	end
	sizeSelect:SetText( xgui.theme.getSizeLabel( curId ) )
end
refreshSizeChoices()

sizeSelect.OnSelect = function( self, index, value, data )
	xgui.settings.windowSize = data
	if xgui.UpdateWindowSize then
		xgui.UpdateWindowSize( true )
	end
	refreshSizeChoices()
end

hook.Add( "XGUIWindowResized", "xgui_ClientRefreshSizeDropdown", function()
	refreshSizeChoices()
end )

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Window Opacity", font = "XGUI_SmallBold", muted = true, parent = layoutPanel }
local alphaSlider = xlib.makeslider{ dock = TOP, label = "<--->", min = 180, max = 255, decimal = 0, value = xgui.settings.bgAlpha or 248, parent = layoutPanel }
alphaSlider.OnValueChanged = function( self, val )
	xgui.theme.setAlpha( tonumber( val ) )
end

customAccentRow.PerformLayout = function( self, w, h )
	if w < 365 then
		layoutPanel:SetPos( 0, 118 )
		layoutPanel:SetSize( math.max( 160, w ), 118 )
		if self:GetTall() ~= 240 then self:SetTall( 240 ) end
	else
		layoutPanel:SetPos( 190, 0 )
		layoutPanel:SetSize( math.max( 160, w - 196 ), 120 )
		if self:GetTall() ~= 120 then self:SetTall( 120 ) end
	end
end

-- Derma Skin Override + Reset
local skinRow = xlib.makepanel{ dock = TOP, h = 60, dockmargin = { 0, 0, 6, 8 }, transparent = true, parent = themepnl }
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Derma Skin Override (Advanced)", font = "XGUI_SmallBold", muted = true, parent = skinRow }

local skinControls = xlib.makepanel{ dock = TOP, h = 28, transparent = true, parent = skinRow }
local resetThemeBtn = xlib.makebutton{ dock = RIGHT, w = 130, h = 28, dockmargin = { 8, 0, 0, 0 }, label = "Reset Defaults", parent = skinControls }
themepnl.skinselect = xlib.makecombobox{ dock = FILL, h = 28, parent = skinControls }
if not derma.SkinList[xgui.settings.skin] then
	xgui.settings.skin = "XGUI_Modern"
end
themepnl.skinselect:SetText( derma.SkinList[xgui.settings.skin].PrintName )
xgui.base.refreshSkin = true
themepnl.skinselect.OnSelect = function( self, index, value, data )
	xgui.settings.skin = data
	xgui.anchor:SetSkin( data )
	xgui.base:SetSkin( data )
	if IsValid( xgui.null ) then xgui.null:SetSkin( data ) end
	xgui.theme.invalidate()
end
for skin, skindata in pairs( derma.SkinList ) do
	themepnl.skinselect:AddChoice( skindata.PrintName, skin )
end

resetThemeBtn.DoClick = function()
	xgui.settings.skin = "XGUI_Modern"
	xgui.settings.windowSize = "normal"
	xgui.settings.customSize = nil
	xgui.settings.bgAlpha = 248
	xgui.theme.setPreset( "classic", true )
	xgui.anchor:SetSkin( "XGUI_Modern" )
	xgui.base:SetSkin( "XGUI_Modern" )
	if IsValid( xgui.null ) then xgui.null:SetSkin( "XGUI_Modern" ) end
	if xgui.UpdateWindowSize then xgui.UpdateWindowSize( true ) end
	alphaSlider:SetValue( 248 )
	refreshSizeChoices()
	themepnl.skinselect:SetText( derma.SkinList["XGUI_Modern"].PrintName )
	accentPicker:SetColor( xgui.settings.accentColor )
end

xgui.addSubModule( "Appearance & Theme", themepnl, nil, "client" )

--------------------Custom Theme Editor Module--------------------
local editorpnl = xlib.makescrollpanel{ parent = xgui.null }
editorpnl.xguiResponsive = true

local editState = {
	editingId = nil, -- nil means creating a new custom theme
	draft = xgui.theme.extractCoreColors( xgui.theme.getPreset( xgui.settings.themePreset or "dark" ) or xgui.theme.presets.dark ),
	selectedSlot = xgui.theme.customSlots[1],
	dirty = false,
	suppressPicker = false,
}

-- Top Controls: Load/Clone Source + Name
local sourceRow = xlib.makepanel{ dock = TOP, h = 54, dockmargin = { 0, 0, 6, 10 }, transparent = true, parent = editorpnl }
local loadBox = xlib.makepanel{ transparent = true, parent = sourceRow }
local nameBox = xlib.makepanel{ transparent = true, parent = sourceRow }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Edit Existing or Clone Preset", font = "XGUI_SmallBold", muted = true, parent = loadBox }
local themePicker = xlib.makecombobox{ dock = TOP, h = 28, parent = loadBox }

xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 4 }, label = "Theme Name", font = "XGUI_SmallBold", muted = true, parent = nameBox }
local themeNameInput = xlib.maketextbox{ dock = TOP, h = 28, placeholder = "My Custom Theme", selectall = true, parent = nameBox }

sourceRow.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	if w < 360 then
		loadBox:SetPos( 0, 0 )
		loadBox:SetSize( w, 52 )
		nameBox:SetPos( 0, 58 )
		nameBox:SetSize( w, 52 )
		if self:GetTall() ~= 112 then self:SetTall( 112 ) end
	else
		local half = math.floor( ( w - 10 ) * 0.5 )
		loadBox:SetPos( 0, 0 )
		loadBox:SetSize( half, 54 )
		nameBox:SetPos( half + 10, 0 )
		nameBox:SetSize( w - half - 10, 54 )
		if self:GetTall() ~= 54 then self:SetTall( 54 ) end
	end
end

-- Action Bar: Save & Apply, Save as New, Revert, Delete
local editorActions = xlib.makepanel{ dock = TOP, h = 30, dockmargin = { 0, 0, 6, 12 }, transparent = true, parent = editorpnl }
local btnSaveTheme = xlib.makebutton{ w = 112, h = 28, variant = "primary", font = "XGUI_SmallBold", label = "Save & Apply", parent = editorActions }
local btnCloneTheme = xlib.makebutton{ w = 96, h = 28, font = "XGUI_Small", label = "Save as New", parent = editorActions }
local btnRevertTheme = xlib.makebutton{ w = 78, h = 28, font = "XGUI_Small", label = "Revert", disabled = true, parent = editorActions }
local btnDeleteTheme = xlib.makebutton{ w = 74, h = 28, variant = "danger", font = "XGUI_SmallBold", label = "Delete", disabled = true, parent = editorActions }
local actionBtnList = { btnSaveTheme, btnCloneTheme, btnRevertTheme, btnDeleteTheme }

editorActions.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	local x, y, gap, bh = 0, 0, 6, 28
	for _, b in ipairs( actionBtnList ) do
		local bw = b:GetWide()
		if x > 0 and x + bw > w then
			x = 0
			y = y + bh + gap
		end
		b:SetPos( x, y )
		x = x + bw + gap
	end
	local targetH = y + bh
	if self:GetTall() ~= targetH then self:SetTall( targetH ) end
end

-- Main Editor Area: Left Color Slots + Right Picker/Hex Editor
local editorBody = xlib.makepanel{ dock = TOP, h = 276, dockmargin = { 0, 0, 6, 12 }, transparent = true, parent = editorpnl }

local slotsCol = xlib.makepanel{ transparent = true, parent = editorBody }
local pickerCol = xlib.makepanel{ dockpadding = { 12, 10, 12, 10 }, card = true, parent = editorBody }

local slotTitleLbl = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 2 }, label = "Window Background", font = "XGUI_Header", parent = pickerCol }
local slotDescLbl = xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 10 }, label = "Main outer window backdrop", font = "XGUI_Small", muted = true, wrap = true, parent = pickerCol }

local pickerHolder = xlib.makepanel{ dock = TOP, h = 118, dockmargin = { 0, 0, 0, 10 }, transparent = true, parent = pickerCol }
local slotColorPicker = xlib.makecolorpicker{ x = 0, y = 0, noalphamodetwo = true, parent = pickerHolder }

local hexRow = xlib.makepanel{ dock = TOP, h = 28, dockmargin = { 0, 0, 0, 6 }, transparent = true, parent = pickerCol }
xlib.makelabel{ dock = LEFT, w = 68, label = "Hex Code:", font = "XGUI_SmallBold", muted = true, parent = hexRow }
local hexInput = xlib.maketextbox{ dock = FILL, h = 26, placeholder = "#131720", selectall = true, font = "XGUI_Mono", parent = hexRow }

local liveHint = xlib.makelabel{ dock = TOP, dockmargin = { 0, 4, 0, 0 }, label = "Changes preview live on XGUI. Click 'Save & Apply' to keep.", font = "XGUI_Small", muted = true, wrap = true, parent = pickerCol }

editorBody.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	if w < 425 then
		slotsCol:SetPos( 0, 0 )
		slotsCol:SetSize( w, 268 )
		pickerCol:SetPos( 0, 276 )
		pickerCol:SetSize( w, 250 )
		if self:GetTall() ~= 530 then self:SetTall( 530 ) end
	else
		local sw = math.Clamp( math.floor( w * 0.46 ), 180, 240 )
		slotsCol:SetPos( 0, 0 )
		slotsCol:SetSize( sw, 276 )
		pickerCol:SetPos( sw + 10, 0 )
		pickerCol:SetSize( w - sw - 10, 276 )
		if self:GetTall() ~= 276 then self:SetTall( 276 ) end
	end
end

local function updateEditorUI()
	local slot = editState.selectedSlot
	local col = editState.draft[slot.key] or Color( 30, 30, 30 )
	slotTitleLbl:SetText( slot.label )
	slotTitleLbl:SizeToContents()
	slotDescLbl:SetText( slot.desc )
	editState.suppressPicker = true
	slotColorPicker:SetColor( col )
	hexInput:SetText( xgui.theme.colorToHex( col ) )
	editState.suppressPicker = false

	btnRevertTheme:SetDisabled( not editState.dirty )
	btnDeleteTheme:SetDisabled( not ( editState.editingId and xgui.theme.customPresets[editState.editingId] ~= nil ) )
end

local function applyDraftPreview()
	editState.dirty = true
	editState.draft.name = themeNameInput:GetValue()
	btnRevertTheme:SetDisabled( false )
	xgui.theme.setPreview( editState.draft )
end

-- Build the 8 interactive color slot buttons
for _, slot in ipairs( xgui.theme.customSlots ) do
	local rowBtn = vgui.Create( "DButton", slotsCol )
	rowBtn:Dock( TOP )
	rowBtn:SetTall( 31 )
	rowBtn:DockMargin( 0, 0, 0, 4 )
	rowBtn:SetText( "" )
	rowBtn.Paint = function( self, w, h )
		local th = xgui.theme.get()
		local selected = editState.selectedSlot == slot
		local bg = selected and th.accentSoft or ( self.Hovered and th.cardHover or th.card )
		local border = selected and th.accent or th.borderSubtle
		xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, border )

		local c = editState.draft[slot.key] or Color( 255, 255, 255 )
		xgui.theme.drawOutlinedRoundedBox( 4, 6, 6, 19, h - 12, c, th.border )
		draw.SimpleText( slot.label, selected and "XGUI_SmallBold" or "XGUI_Small", 32, h * 0.5, selected and th.accent or th.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( xgui.theme.colorToHex( c ), "XGUI_Small", w - 8, h * 0.5, th.textMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
	end
	rowBtn.DoClick = function()
		editState.selectedSlot = slot
		updateEditorUI()
	end
end

slotColorPicker.OnChangeImmediate = function( self, color )
	if editState.suppressPicker then return end
	local key = editState.selectedSlot.key
	editState.draft[key] = Color( color.r, color.g, color.b, 255 )
	hexInput:SetText( xgui.theme.colorToHex( editState.draft[key] ) )
	applyDraftPreview()
end

local function commitHexInput( self )
	local parsed = xgui.theme.hexToColor( self:GetValue() )
	if parsed then
		local key = editState.selectedSlot.key
		editState.draft[key] = parsed
		editState.suppressPicker = true
		slotColorPicker:SetColor( parsed )
		self:SetText( xgui.theme.colorToHex( parsed ) )
		editState.suppressPicker = false
		applyDraftPreview()
	else
		local cur = editState.draft[editState.selectedSlot.key]
		if cur then self:SetText( xgui.theme.colorToHex( cur ) ) end
	end
end
hexInput.OnEnter = commitHexInput
hexInput.OnLoseFocus = function( self )
	commitHexInput( self )
	hook.Call( "OnTextEntryLoseFocus", nil, self )
end

-- Share / Import Bar
local shareRow = xlib.makepanel{ dock = TOP, h = 32, dockmargin = { 0, 0, 6, 8 }, transparent = true, parent = editorpnl }
local btnExportCode = xlib.makebutton{ dock = LEFT, w = 148, h = 28, dockmargin = { 0, 0, 8, 0 }, icon = "icon16/page_copy.png", font = "XGUI_SmallBold", label = "Copy Theme Code", tooltip = "Copies a shareable ULXTHEME1 code for this theme", parent = shareRow }
btnExportCode.DoClick = function( self )
	editState.draft.name = themeNameInput:GetValue()
	local codeStr = xgui.theme.exportCode( editState.draft )
	if codeStr then
		SetClipboardText( codeStr )
		self:SetText( "Copied Code!" )
		timer.Simple( 1.4, function()
			if IsValid( self ) then self:SetText( "Copy Theme Code" ) end
		end )
	end
end

local btnImportCode = xlib.makebutton{ dock = LEFT, w = 152, h = 28, icon = "icon16/page_paste.png", font = "XGUI_SmallBold", label = "Import Theme Code", tooltip = "Paste a ULXTHEME1 code shared by another user", parent = shareRow }
btnImportCode.DoClick = function()
	local frame = xlib.makeframe{ label = "Import Theme Code", w = 440, h = 136, skin = xgui.settings.skin }
	xlib.makelabel{ x = 14, y = 40, w = 412, label = "Paste a ULXTHEME1|... code below to load it into the Theme Editor:", font = "XGUI_Small", muted = true, parent = frame }
	local codeBox = xlib.maketextbox{ x = 14, y = 62, w = 412, h = 26, placeholder = "ULXTHEME1|My Theme|#131720|...", selectall = true, font = "XGUI_Mono", parent = frame }

	local function doImport()
		local parsed, err = xgui.theme.importCode( codeBox:GetValue() )
		if not parsed then
			xlib.notice( err or "Could not parse theme code.", "Import Error" )
			return
		end
		editState.editingId = nil
		editState.draft = parsed
		themeNameInput:SetText( parsed.name or "Imported Theme" )
		updateEditorUI()
		applyDraftPreview()
		frame:Remove()
	end
	codeBox.OnEnter = doImport

	xlib.makebutton{ x = 250, y = 98, w = 84, h = 26, label = "Cancel", parent = frame }.DoClick = function() frame:Remove() end
	xlib.makebutton{ x = 342, y = 98, w = 84, h = 26, variant = "primary", font = "XGUI_SmallBold", label = "Load", parent = frame }.DoClick = doImport
end

local function populateThemePicker()
	if not IsValid( themePicker ) then return end
	themePicker:Clear()
	for _, id in ipairs( xgui.theme.getAllPresetIds() ) do
		local p = xgui.theme.getPreset( id )
		if p then
			local prefix = p.isCustom and "[Custom] " or "[Clone] "
			themePicker:AddChoice( prefix .. p.name, id )
		end
	end
	if editState.editingId and xgui.theme.customPresets[editState.editingId] then
		themePicker:SetText( "[Custom] " .. xgui.theme.customPresets[editState.editingId].name )
	else
		local active = xgui.theme.getPreset( xgui.settings.themePreset or "dark" )
		if active then
			themePicker:SetText( ( active.isCustom and "[Custom] " or "[Clone] " ) .. active.name )
		end
	end
end

local function loadIntoEditor( presetId )
	local preset = xgui.theme.getPreset( presetId ) or xgui.theme.presets.dark
	editState.draft = xgui.theme.extractCoreColors( preset )
	if preset.isCustom then
		editState.editingId = presetId
		themeNameInput:SetText( preset.name )
	else
		editState.editingId = nil
		themeNameInput:SetText( preset.name .. " Custom" )
		editState.draft.name = preset.name .. " Custom"
	end
	editState.dirty = false
	xgui.theme.clearPreview()
	populateThemePicker()
	updateEditorUI()
end
openCustomThemeInEditor = loadIntoEditor

themePicker.OnSelect = function( self, index, value, data )
	if data then loadIntoEditor( data ) end
end

btnSaveTheme.DoClick = function( self )
	local name = themeNameInput:GetValue():Trim()
	if name == "" then name = "Custom Theme" end
	local savedId = xgui.theme.saveCustom( editState.editingId, name, editState.draft )
	editState.editingId = savedId
	editState.dirty = false
	if xgui.settings.skin ~= "XGUI_Modern" then
		xgui.settings.skin = "XGUI_Modern"
		xgui.anchor:SetSkin( "XGUI_Modern" )
		xgui.base:SetSkin( "XGUI_Modern" )
		if IsValid( xgui.null ) then xgui.null:SetSkin( "XGUI_Modern" ) end
	end
	xgui.saveClientSettings()
	populateThemePicker()
	updateEditorUI()
	self:SetText( "Saved!" )
	timer.Simple( 1.2, function()
		if IsValid( self ) then self:SetText( "Save & Apply" ) end
	end )
end

btnCloneTheme.DoClick = function()
	local name = themeNameInput:GetValue():Trim()
	if name == "" then name = "Custom Theme" end
	if editState.editingId and xgui.theme.customPresets[editState.editingId] and xgui.theme.customPresets[editState.editingId].name == name then
		name = name .. " Copy"
		themeNameInput:SetText( name )
	end
	local savedId = xgui.theme.saveCustom( nil, name, editState.draft )
	editState.editingId = savedId
	editState.dirty = false
	xgui.saveClientSettings()
	populateThemePicker()
	updateEditorUI()
end

btnRevertTheme.DoClick = function()
	loadIntoEditor( editState.editingId or xgui.settings.themePreset or "dark" )
end

btnDeleteTheme.DoClick = function()
	if not editState.editingId or not xgui.theme.customPresets[editState.editingId] then return end
	local targetId = editState.editingId
	local targetName = xgui.theme.customPresets[targetId].name or targetId
	xlib.confirm(
		"Are you sure you want to delete your custom theme \"" .. targetName .. "\"?",
		"Delete Custom Theme",
		"Delete",
		function()
			xgui.theme.deleteCustom( targetId )
			loadIntoEditor( xgui.settings.themePreset or "dark" )
		end,
		"Cancel",
		nil,
		{ danger = true }
	)
end

hook.Add( "XGUIThemeListChanged", "xgui_ThemeEditorRefreshList", function()
	if IsValid( themePicker ) then populateThemePicker() end
end )

xgui.hookEvent( "onClose", nil, function()
	if editState.dirty then
		editState.dirty = false
		xgui.theme.clearPreview()
		if IsValid( btnRevertTheme ) then btnRevertTheme:SetDisabled( true ) end
	end
end, "themeEditorClearPreview" )

loadIntoEditor( xgui.settings.themePreset or "dark" )
xgui.addSubModule( "Theme Editor", editorpnl, nil, "client" )

--------------------General Clientside Module--------------------
local genpnl = xlib.makepanel{ parent = xgui.null, transparent = true }
genpnl.xguiResponsive = true

genpnl.pickupplayers = xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 4, 0, 8 }, label = "Enable picking up players with physgun (for yourself)", convar = "cl_pickupplayers", parent = genpnl }
genpnl.asaysound = xlib.makecheckbox{ dock = TOP, dockmargin = { 0, 0, 0, 8 }, label = "Play alert sound when receiving admin chat (@) messages", convar = "ulx_asaySound", parent = genpnl }
function genpnl.processModules()
	genpnl.pickupplayers:SetDisabled( not LocalPlayer():query( "ulx physgunplayer" ) )
	genpnl.asaysound:SetDisabled( not LocalPlayer():query( "ulx seeasay" ) )
end

xgui.hookEvent( "onProcessModules", nil, genpnl.processModules, "clientGeneralProcessModules" )
xgui.addSubModule( "General Settings", genpnl, nil, "client" )

--------------------XGUI Clientside Module--------------------
local xguipnl = xlib.makescrollpanel{ parent = xgui.null }
xguipnl.xguiResponsive = true

-- Quick Actions Row
local actionsRow = xlib.makepanel{ dock = TOP, h = 32, dockmargin = { 0, 0, 6, 12 }, transparent = true, parent = xguipnl }
xlib.makebutton{ dock = LEFT, w = 165, h = 30, dockmargin = { 0, 0, 8, 0 }, label = "Refresh XGUI Modules", parent = actionsRow }.DoClick = function()
	xgui.processModules()
end
local databutton = xlib.makebutton{ dock = LEFT, w = 165, h = 30, label = "Refresh Server Data", parent = actionsRow }
databutton.DoClick = function( self )
	if xgui.offlineMode then
		self:SetDisabled( true )
		RunConsoleCommand( "_xgui", "getInstalled" )
		timer.Simple( 10, function() if IsValid( self ) then self:SetDisabled( false ) end end )
	elseif xgui.isInstalled then
		self:SetDisabled( true )
		RunConsoleCommand( "xgui", "refreshdata" )
		timer.Simple( 10, function() if IsValid( self ) then self:SetDisabled( false ) end end )
	end
end

-- Tab Ordering Section
xlib.makelabel{ dock = TOP, dockmargin = { 0, 0, 0, 6 }, label = "Module & Tab Ordering", font = "XGUI_BodyBold", parent = xguipnl }
local orderRow = xlib.makepanel{ dock = TOP, h = 152, dockmargin = { 0, 0, 6, 14 }, transparent = true, parent = xguipnl }

local mainOrderBox = xlib.makepanel{ transparent = true, parent = orderRow }
local settingOrderBox = xlib.makepanel{ transparent = true, parent = orderRow }

orderRow.PerformLayout = function( self, w, h )
	local half = math.floor( ( w - 12 ) * 0.5 )
	mainOrderBox:SetPos( 0, 0 )
	mainOrderBox:SetSize( half, h )
	settingOrderBox:SetPos( half + 12, 0 )
	settingOrderBox:SetSize( w - half - 12, h )
end

local mainOrderBtns = xlib.makepanel{ dock = BOTTOM, h = 24, dockmargin = { 0, 4, 0, 0 }, transparent = true, parent = mainOrderBox }
xguipnl.downbtnM = xlib.makebutton{ dock = RIGHT, w = 26, icon = "icon16/bullet_arrow_down.png", centericon = true, disabled = true, parent = mainOrderBtns }
xguipnl.upbtnM = xlib.makebutton{ dock = RIGHT, w = 26, dockmargin = { 0, 0, 4, 0 }, icon = "icon16/bullet_arrow_up.png", centericon = true, disabled = true, parent = mainOrderBtns }

xguipnl.mainorder = xlib.makelistview{ dock = FILL, rowheight = 22, parent = mainOrderBox }
xguipnl.mainorder:AddColumn( "Main Modules" )
xguipnl.mainorder.OnRowSelected = function( self, LineID )
	xguipnl.upbtnM:SetDisabled( LineID <= 1 )
	xguipnl.downbtnM:SetDisabled( LineID >= #xgui.settings.moduleOrder )
end
xguipnl.updateMainOrder = function()
	local selected = xguipnl.mainorder:GetSelectedLine() and xguipnl.mainorder:GetSelected()[1]:GetColumnText( 1 )
	xguipnl.mainorder:Clear()
	for i = #xgui.settings.moduleOrder, 1, -1 do
		local v = xgui.settings.moduleOrder[i]
		local found = false
		for _, tab in pairs( xgui.modules.tab ) do
			if tab.name == v then found = true break end
		end
		if not found then table.remove( xgui.settings.moduleOrder, i ) end
	end
	for _, v in ipairs( xgui.settings.moduleOrder ) do
		local l = xguipnl.mainorder:AddLine( v )
		if v == selected then xguipnl.mainorder:SelectItem( l ) end
	end
end
xgui.hookEvent( "onProcessModules", nil, xguipnl.updateMainOrder, "clientXGUIUpdateTabOrder" )
xguipnl.upbtnM.DoClick = function( self )
	self:SetDisabled( true )
	local i = xguipnl.mainorder:GetSelectedLine()
	table.insert( xgui.settings.moduleOrder, i - 1, xgui.settings.moduleOrder[i] )
	table.remove( xgui.settings.moduleOrder, i + 1 )
	xgui.processModules()
end
xguipnl.downbtnM.DoClick = function( self )
	self:SetDisabled( true )
	local i = xguipnl.mainorder:GetSelectedLine()
	table.insert( xgui.settings.moduleOrder, i + 2, xgui.settings.moduleOrder[i] )
	table.remove( xgui.settings.moduleOrder, i )
	xgui.processModules()
end

local setOrderBtns = xlib.makepanel{ dock = BOTTOM, h = 24, dockmargin = { 0, 4, 0, 0 }, transparent = true, parent = settingOrderBox }
xguipnl.downbtnS = xlib.makebutton{ dock = RIGHT, w = 26, icon = "icon16/bullet_arrow_down.png", centericon = true, disabled = true, parent = setOrderBtns }
xguipnl.upbtnS = xlib.makebutton{ dock = RIGHT, w = 26, dockmargin = { 0, 0, 4, 0 }, icon = "icon16/bullet_arrow_up.png", centericon = true, disabled = true, parent = setOrderBtns }

xguipnl.settingorder = xlib.makelistview{ dock = FILL, rowheight = 22, parent = settingOrderBox }
xguipnl.settingorder:AddColumn( "Setting Modules" )
xguipnl.settingorder.OnRowSelected = function( self, LineID )
	xguipnl.upbtnS:SetDisabled( LineID <= 1 )
	xguipnl.downbtnS:SetDisabled( LineID >= #xgui.settings.settingOrder )
end
xguipnl.updateSettingOrder = function()
	local selected = xguipnl.settingorder:GetSelectedLine() and xguipnl.settingorder:GetSelected()[1]:GetColumnText( 1 )
	xguipnl.settingorder:Clear()
	for i = #xgui.settings.settingOrder, 1, -1 do
		local v = xgui.settings.settingOrder[i]
		local found = false
		for _, tab in pairs( xgui.modules.setting ) do
			if tab.name == v then found = true break end
		end
		if not found then table.remove( xgui.settings.settingOrder, i ) end
	end
	for _, v in ipairs( xgui.settings.settingOrder ) do
		local l = xguipnl.settingorder:AddLine( v )
		if v == selected then xguipnl.settingorder:SelectItem( l ) end
	end
end
xgui.hookEvent( "onProcessModules", nil, xguipnl.updateSettingOrder, "clientXGUIUpdateSettingOrder" )
xguipnl.upbtnS.DoClick = function( self )
	self:SetDisabled( true )
	local i = xguipnl.settingorder:GetSelectedLine()
	table.insert( xgui.settings.settingOrder, i - 1, xgui.settings.settingOrder[i] )
	table.remove( xgui.settings.settingOrder, i + 1 )
	xgui.processModules()
end
xguipnl.downbtnS.DoClick = function( self )
	self:SetDisabled( true )
	local i = xguipnl.settingorder:GetSelectedLine()
	table.insert( xgui.settings.settingOrder, i + 2, xgui.settings.settingOrder[i] )
	table.remove( xgui.settings.settingOrder, i )
	xgui.processModules()
end

-- Positioning & Animations Row
local bottomGrid = xlib.makepanel{ dock = TOP, h = 148, dockmargin = { 0, 0, 6, 8 }, transparent = true, parent = xguipnl }

-- Left: Positioning
local posBox = xlib.makepanel{ x = 0, y = 0, w = 215, h = 148, transparent = true, parent = bottomGrid }
xlib.makelabel{ x = 0, y = 0, label = "Window Positioning", font = "XGUI_BodyBold", parent = posBox }

local pos = tonumber( xgui.settings.xguipos.pos )
xguipnl.b7 = xlib.makebutton{ x = 0, y = 26, w = 26, h = 26, disabled = pos == 7, parent = posBox }
xguipnl.b7.DoClick = function() xguipnl.updatePos( 7 ) end
xguipnl.b8 = xlib.makebutton{ x = 28, y = 26, w = 26, h = 26, icon = "icon16/arrow_up.png", centericon = true, disabled = pos == 8, parent = posBox }
xguipnl.b8.DoClick = function() xguipnl.updatePos( 8 ) end
xguipnl.b9 = xlib.makebutton{ x = 56, y = 26, w = 26, h = 26, disabled = pos == 9, parent = posBox }
xguipnl.b9.DoClick = function() xguipnl.updatePos( 9 ) end
xguipnl.b4 = xlib.makebutton{ x = 0, y = 54, w = 26, h = 26, icon = "icon16/arrow_left.png", centericon = true, disabled = pos == 4, parent = posBox }
xguipnl.b4.DoClick = function() xguipnl.updatePos( 4 ) end
xguipnl.b5 = xlib.makebutton{ x = 28, y = 54, w = 26, h = 26, icon = "icon16/bullet_green.png", centericon = true, disabled = pos == 5, parent = posBox }
xguipnl.b5.DoClick = function() xguipnl.updatePos( 5 ) end
xguipnl.b6 = xlib.makebutton{ x = 56, y = 54, w = 26, h = 26, icon = "icon16/arrow_right.png", centericon = true, disabled = pos == 6, parent = posBox }
xguipnl.b6.DoClick = function() xguipnl.updatePos( 6 ) end
xguipnl.b1 = xlib.makebutton{ x = 0, y = 82, w = 26, h = 26, disabled = pos == 1, parent = posBox }
xguipnl.b1.DoClick = function() xguipnl.updatePos( 1 ) end
xguipnl.b2 = xlib.makebutton{ x = 28, y = 82, w = 26, h = 26, icon = "icon16/arrow_down.png", centericon = true, disabled = pos == 2, parent = posBox }
xguipnl.b2.DoClick = function() xguipnl.updatePos( 2 ) end
xguipnl.b3 = xlib.makebutton{ x = 56, y = 82, w = 26, h = 26, disabled = pos == 3, parent = posBox }
xguipnl.b3.DoClick = function() xguipnl.updatePos( 3 ) end

function xguipnl.updatePos( position, xoffset, yoffset, ignoreanim )
	position = position or 5
	xoffset = xoffset or tonumber( xgui.settings.xguipos.xoff )
	yoffset = yoffset or tonumber( xgui.settings.xguipos.yoff )
	xgui.settings.xguipos = { pos = position, xoff = xoffset, yoff = yoffset }
	xgui.SetPos( position, xoffset, yoffset, ignoreanim )
	xguipnl.b1:SetDisabled( position == 1 )
	xguipnl.b2:SetDisabled( position == 2 )
	xguipnl.b3:SetDisabled( position == 3 )
	xguipnl.b4:SetDisabled( position == 4 )
	xguipnl.b5:SetDisabled( position == 5 )
	xguipnl.b6:SetDisabled( position == 6 )
	xguipnl.b7:SetDisabled( position == 7 )
	xguipnl.b8:SetDisabled( position == 8 )
	xguipnl.b9:SetDisabled( position == 9 )
end

xguipnl.xwang = xlib.makenumberwang{ x = 94, y = 34, w = 56, h = 24, min = -1000, max = 1000, value = xgui.settings.xguipos.xoff, decimal = 0, parent = posBox }
xguipnl.xwang.OnValueChanged = function( self, val )
	xguipnl.updatePos( xgui.settings.xguipos.pos, tonumber( val ), xgui.settings.xguipos.yoff, true )
end
xguipnl.xwang.OnEnter = function( self )
	xguipnl.updatePos( xgui.settings.xguipos.pos, tonumber( self:GetValue() ) or 0, xgui.settings.xguipos.yoff )
end
xguipnl.xwang.OnLoseFocus = function( self )
	hook.Call( "OnTextEntryLoseFocus", nil, self )
	self:OnEnter()
end
xlib.makelabel{ x = 156, y = 38, label = "X Offset", font = "XGUI_Small", muted = true, parent = posBox }

xguipnl.ywang = xlib.makenumberwang{ x = 94, y = 68, w = 56, h = 24, min = -1000, max = 1000, value = xgui.settings.xguipos.yoff, decimal = 0, parent = posBox }
xguipnl.ywang.OnValueChanged = function( self, val )
	xguipnl.updatePos( xgui.settings.xguipos.pos, xgui.settings.xguipos.xoff, tonumber( val ), true )
end
xguipnl.ywang.OnEnter = function( self )
	xguipnl.updatePos( xgui.settings.xguipos.pos, xgui.settings.xguipos.xoff, tonumber( self:GetValue() ) or 0 )
end
xguipnl.ywang.OnLoseFocus = function( self )
	hook.Call( "OnTextEntryLoseFocus", nil, self )
	self:OnEnter()
end
xlib.makelabel{ x = 156, y = 72, label = "Y Offset", font = "XGUI_Small", muted = true, parent = posBox }

-- Right: Animations
local animBox = xlib.makepanel{ x = 225, y = 0, w = 240, h = 148, transparent = true, parent = bottomGrid }
bottomGrid.PerformLayout = function( self, w, h )
	if w <= 0 then return end
	if w < 455 then
		posBox:SetPos( 0, 0 )
		posBox:SetSize( w, 118 )
		animBox:SetPos( 0, 126 )
		animBox:SetSize( w, 148 )
		if self:GetTall() ~= 278 then self:SetTall( 278 ) end
	else
		posBox:SetPos( 0, 0 )
		posBox:SetSize( 215, 148 )
		animBox:SetPos( 225, 0 )
		animBox:SetSize( math.max( 230, w - 225 ), 148 )
		if self:GetTall() ~= 148 then self:SetTall( 148 ) end
	end
end
xlib.makelabel{ x = 0, y = 0, label = "Animations & Startup", font = "XGUI_BodyBold", parent = animBox }
xlib.makelabel{ x = 0, y = 30, label = "On Open:", font = "XGUI_Small", muted = true, parent = animBox }
xguipnl.inAnim = xlib.makecombobox{ x = 68, y = 26, w = 165, h = 24, choices = { "Fade In", "Slide From Top", "Slide From Left", "Slide From Bottom", "Slide From Right" }, parent = animBox }
xguipnl.inAnim:ChooseOptionID( tonumber( xgui.settings.animIntype ) or 1 )
function xguipnl.inAnim:OnSelect( index ) xgui.settings.animIntype = index end

xlib.makelabel{ x = 0, y = 60, label = "On Close:", font = "XGUI_Small", muted = true, parent = animBox }
xguipnl.outAnim = xlib.makecombobox{ x = 68, y = 56, w = 165, h = 24, choices = { "Fade Out", "Slide To Top", "Slide To Left", "Slide To Bottom", "Slide To Right" }, parent = animBox }
xguipnl.outAnim:ChooseOptionID( tonumber( xgui.settings.animOuttype ) or 1 )
function xguipnl.outAnim:OnSelect( index ) xgui.settings.animOuttype = index end

xlib.makelabel{ x = 0, y = 88, label = "Speed (sec):", font = "XGUI_Small", muted = true, parent = animBox }
local animSlider = xlib.makeslider{ x = 76, y = 84, w = 158, label = "<--->", min = 0, max = 2, value = xgui.settings.animTime, decimal = 2, parent = animBox }
animSlider.OnValueChanged = function( self, val )
	local testval = math.Clamp( tonumber( val ) or 0, 0, 2 )
	if testval ~= tonumber( val ) then self:SetValue( testval ) end
	xgui.settings.animTime = testval
end

xlib.makecheckbox{ x = 0, y = 116, label = "Show Startup Console Messages", value = xgui.settings.showLoadMsgs, parent = animBox }.OnChange = function( self, bVal )
	xgui.settings.showLoadMsgs = bVal
end

xgui.addSubModule( "XGUI Settings", xguipnl, nil, "client" )
