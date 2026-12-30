-- XGUI Theme Engine & Modern Derma Skin
-- Provides customizable color presets, live accent colors, typography, drawing utilities,
-- and a full Derma skin ("XGUI_Modern") so both built-in and third-party XGUI modules look modern.

xgui = xgui or {}
xgui.theme = xgui.theme or {}

---------------------------------
-- Typography
---------------------------------
surface.CreateFont( "XGUI_Brand", {
	font = "Roboto",
	size = 20,
	weight = 700,
	antialias = true,
} )

surface.CreateFont( "XGUI_Title", {
	font = "Roboto",
	size = 17,
	weight = 600,
	antialias = true,
} )

surface.CreateFont( "XGUI_Header", {
	font = "Roboto",
	size = 15,
	weight = 600,
	antialias = true,
} )

surface.CreateFont( "XGUI_Body", {
	font = "Roboto",
	size = 14,
	weight = 500,
	antialias = true,
} )

surface.CreateFont( "XGUI_BodyBold", {
	font = "Roboto",
	size = 14,
	weight = 700,
	antialias = true,
} )

surface.CreateFont( "XGUI_Small", {
	font = "Roboto",
	size = 12,
	weight = 500,
	antialias = true,
} )

surface.CreateFont( "XGUI_SmallBold", {
	font = "Roboto",
	size = 12,
	weight = 700,
	antialias = true,
} )

surface.CreateFont( "XGUI_Mono", {
	font = "Consolas",
	size = 13,
	weight = 500,
	antialias = true,
} )

---------------------------------
-- Curated Accent Swatches
---------------------------------
xgui.theme.accentPresets = {
	{ name = "Sky",     color = Color( 56, 189, 248 ) },
	{ name = "Indigo",  color = Color( 129, 140, 248 ) },
	{ name = "Emerald", color = Color( 52, 211, 153 ) },
	{ name = "Rose",    color = Color( 251, 113, 133 ) },
	{ name = "Amber",   color = Color( 251, 191, 36 ) },
	{ name = "Violet",  color = Color( 167, 139, 250 ) },
	{ name = "Blue",    color = Color( 59, 130, 246 ) },
	{ name = "Orange",  color = Color( 251, 146, 60 ) },
}

---------------------------------
-- Built-in Theme Presets
---------------------------------
xgui.theme.presets = {
	dark = {
		id = "dark",
		name = "Slate Dark",
		isLight = false,
		defaultAccent = Color( 56, 189, 248 ),
		bg = Color( 19, 23, 32 ),
		sidebar = Color( 15, 19, 27 ),
		header = Color( 22, 27, 38 ),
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
		rowAlt = Color( 29, 36, 49 ),
		rowHover = Color( 42, 52, 71 ),
		danger = Color( 239, 68, 68 ),
		dangerHover = Color( 220, 38, 38 ),
		success = Color( 34, 197, 94 ),
		warning = Color( 245, 158, 11 ),
		scrollTrack = Color( 20, 25, 35 ),
		scrollThumb = Color( 66, 79, 105 ),
		shadow = Color( 0, 0, 0, 140 ),
	},
	midnight = {
		id = "midnight",
		name = "Midnight OLED",
		isLight = false,
		defaultAccent = Color( 129, 140, 248 ),
		bg = Color( 10, 12, 18 ),
		sidebar = Color( 7, 9, 14 ),
		header = Color( 13, 16, 24 ),
		surface = Color( 16, 20, 30 ),
		card = Color( 21, 26, 39 ),
		cardHover = Color( 29, 36, 54 ),
		input = Color( 11, 14, 21 ),
		inputFocus = Color( 16, 20, 31 ),
		button = Color( 28, 35, 52 ),
		buttonHover = Color( 40, 49, 72 ),
		buttonDown = Color( 22, 28, 42 ),
		border = Color( 38, 47, 68 ),
		borderSubtle = Color( 26, 32, 48 ),
		text = Color( 244, 246, 252 ),
		textMuted = Color( 139, 150, 176 ),
		textDisabled = Color( 88, 99, 124 ),
		rowAlt = Color( 19, 24, 36 ),
		rowHover = Color( 31, 39, 58 ),
		danger = Color( 244, 63, 94 ),
		dangerHover = Color( 225, 29, 72 ),
		success = Color( 16, 185, 129 ),
		warning = Color( 245, 158, 11 ),
		scrollTrack = Color( 10, 13, 20 ),
		scrollThumb = Color( 55, 67, 96 ),
		shadow = Color( 0, 0, 0, 180 ),
	},
	light = {
		id = "light",
		name = "Clean Light",
		isLight = true,
		defaultAccent = Color( 37, 99, 235 ),
		bg = Color( 244, 247, 251 ),
		sidebar = Color( 235, 240, 247 ),
		header = Color( 255, 255, 255 ),
		surface = Color( 248, 250, 252 ),
		card = Color( 255, 255, 255 ),
		cardHover = Color( 241, 245, 249 ),
		input = Color( 255, 255, 255 ),
		inputFocus = Color( 255, 255, 255 ),
		button = Color( 226, 232, 240 ),
		buttonHover = Color( 203, 213, 225 ),
		buttonDown = Color( 190, 202, 218 ),
		border = Color( 203, 213, 225 ),
		borderSubtle = Color( 226, 232, 240 ),
		text = Color( 15, 23, 42 ),
		textMuted = Color( 100, 116, 139 ),
		textDisabled = Color( 148, 163, 184 ),
		rowAlt = Color( 248, 250, 252 ),
		rowHover = Color( 226, 235, 248 ),
		danger = Color( 220, 38, 38 ),
		dangerHover = Color( 185, 28, 28 ),
		success = Color( 22, 163, 74 ),
		warning = Color( 217, 119, 6 ),
		scrollTrack = Color( 235, 240, 247 ),
		scrollThumb = Color( 166, 180, 198 ),
		shadow = Color( 15, 23, 42, 45 ),
	},
	classic = {
		id = "classic",
		name = "ULX Classic",
		isLight = false,
		defaultAccent = Color( 66, 139, 202 ),
		bg = Color( 46, 49, 54 ),
		sidebar = Color( 38, 41, 46 ),
		header = Color( 38, 41, 46 ),
		surface = Color( 54, 58, 64 ),
		card = Color( 58, 62, 69 ),
		cardHover = Color( 68, 73, 81 ),
		input = Color( 36, 39, 44 ),
		inputFocus = Color( 42, 46, 52 ),
		button = Color( 74, 80, 89 ),
		buttonHover = Color( 88, 95, 106 ),
		buttonDown = Color( 62, 67, 75 ),
		border = Color( 92, 98, 108 ),
		borderSubtle = Color( 70, 75, 84 ),
		text = Color( 236, 238, 242 ),
		textMuted = Color( 168, 174, 184 ),
		textDisabled = Color( 118, 124, 134 ),
		rowAlt = Color( 57, 61, 68 ),
		rowHover = Color( 72, 78, 88 ),
		danger = Color( 212, 72, 72 ),
		dangerHover = Color( 190, 54, 54 ),
		success = Color( 72, 180, 114 ),
		warning = Color( 228, 172, 62 ),
		scrollTrack = Color( 40, 43, 48 ),
		scrollThumb = Color( 104, 110, 120 ),
		shadow = Color( 0, 0, 0, 120 ),
	},
}

xgui.theme.presetOrder = { "classic", "dark", "midnight", "light" }

---------------------------------
-- Dynamic Window Size Presets (scales with screen resolution)
---------------------------------
xgui.theme.MIN_WIN_W = 620
xgui.theme.MIN_WIN_H = 440

xgui.theme.sizePresets = {
	compact = {
		name = "Compact (Auto)",
		wFrac = 0.52,
		hFrac = 0.58,
		minW = 620,
		minH = 440,
		maxW = 1080,
		maxH = 720,
	},
	normal = {
		name = "Normal (Auto)",
		wFrac = 0.64,
		hFrac = 0.70,
		minW = 660,
		minH = 460,
		maxW = 1320,
		maxH = 860,
	},
	large = {
		name = "Large (Auto)",
		wFrac = 0.78,
		hFrac = 0.82,
		minW = 720,
		minH = 500,
		maxW = 1640,
		maxH = 1040,
	},
	custom = {
		name = "Custom (Drag-Resized)",
	},
}
xgui.theme.sizeOrder = { "compact", "normal", "large" }

---------------------------------
-- Color Helpers
---------------------------------
function xgui.theme.alpha( col, a )
	return Color( col.r, col.g, col.b, math.Clamp( a or 255, 0, 255 ) )
end

function xgui.theme.shift( col, delta )
	return Color(
		math.Clamp( col.r + delta, 0, 255 ),
		math.Clamp( col.g + delta, 0, 255 ),
		math.Clamp( col.b + delta, 0, 255 ),
		col.a or 255
	)
end

function xgui.theme.lerpColor( frac, from, to )
	return Color(
		Lerp( frac, from.r, to.r ),
		Lerp( frac, from.g, to.g ),
		Lerp( frac, from.b, to.b ),
		Lerp( frac, from.a or 255, to.a or 255 )
	)
end

function xgui.theme.contrastText( col )
	local lum = ( 0.299 * col.r + 0.587 * col.g + 0.114 * col.b )
	if lum > 155 then
		return Color( 15, 23, 42 )
	end
	return Color( 255, 255, 255 )
end

function xgui.theme.colorToHex( col )
	return string.format( "#%02X%02X%02X",
		math.Clamp( math.floor( tonumber( col.r ) or 0 ), 0, 255 ),
		math.Clamp( math.floor( tonumber( col.g ) or 0 ), 0, 255 ),
		math.Clamp( math.floor( tonumber( col.b ) or 0 ), 0, 255 )
	)
end

function xgui.theme.hexToColor( str )
	if type( str ) ~= "string" then return nil end
	local hex = str:Trim():gsub( "^#", "" )
	if #hex == 3 then
		hex = hex:sub( 1, 1 ):rep( 2 ) .. hex:sub( 2, 2 ):rep( 2 ) .. hex:sub( 3, 3 ):rep( 2 )
	end
	if not hex:match( "^%x%x%x%x%x%x$" ) then return nil end
	return Color(
		tonumber( hex:sub( 1, 2 ), 16 ),
		tonumber( hex:sub( 3, 4 ), 16 ),
		tonumber( hex:sub( 5, 6 ), 16 ),
		255
	)
end

local function normalizeColor( c, fallback )
	if type( c ) == "table" and c.r and c.g and c.b then
		return Color(
			math.Clamp( tonumber( c.r ) or 0, 0, 255 ),
			math.Clamp( tonumber( c.g ) or 0, 0, 255 ),
			math.Clamp( tonumber( c.b ) or 0, 0, 255 ),
			math.Clamp( tonumber( c.a ) or 255, 0, 255 )
		)
	elseif type( c ) == "string" then
		local parsed = xgui.theme.hexToColor( c )
		if parsed then return parsed end
	end
	return Color( fallback.r, fallback.g, fallback.b, fallback.a or 255 )
end

---------------------------------
-- Custom User Themes (Persistence, Expansion & Share Codes)
---------------------------------
xgui.theme.customSlots = {
	{ key = "bg",            label = "Window Background", desc = "Main outer window backdrop" },
	{ key = "sidebar",       label = "Sidebar",           desc = "Left navigation rail background" },
	{ key = "header",        label = "Header & Footer",   desc = "Top title bar and bottom status bar" },
	{ key = "card",          label = "Cards & Panels",    desc = "Inner content cards and category headers" },
	{ key = "input",         label = "Inputs & Lists",    desc = "Text boxes, search bars, and list backgrounds" },
	{ key = "border",        label = "Borders",           desc = "Card outlines and dividers" },
	{ key = "text",          label = "Primary Text",      desc = "Main readable text color" },
	{ key = "defaultAccent", label = "Accent Color",      desc = "Active tabs, primary buttons, and highlights" },
}

xgui.theme.customPresets = xgui.theme.customPresets or {}
local previewPreset = nil

function xgui.theme.expandCustomPreset( id, raw )
	local base = xgui.theme.presets.dark
	local bg = normalizeColor( raw.bg, base.bg )
	local sidebar = normalizeColor( raw.sidebar, base.sidebar )
	local header = normalizeColor( raw.header, base.header )
	local card = normalizeColor( raw.card, base.card )
	local input = normalizeColor( raw.input, base.input )
	local border = normalizeColor( raw.border, base.border )
	local text = normalizeColor( raw.text, base.text )
	local accent = normalizeColor( raw.defaultAccent or raw.accent, base.defaultAccent )

	local lum = ( 0.299 * bg.r + 0.587 * bg.g + 0.114 * bg.b )
	local isLight = raw.isLight ~= nil and tobool( raw.isLight ) or ( lum > 140 )
	local step = isLight and -12 or 12

	local surface = xgui.theme.lerpColor( 0.5, bg, card )
	local button = xgui.theme.shift( card, isLight and -14 or 10 )

	return {
		id = id,
		name = tostring( raw.name or id ),
		isCustom = true,
		isLight = isLight,
		defaultAccent = accent,
		bg = bg,
		sidebar = sidebar,
		header = header,
		surface = surface,
		card = card,
		cardHover = xgui.theme.shift( card, step ),
		input = input,
		inputFocus = xgui.theme.shift( input, isLight and 0 or 6 ),
		button = button,
		buttonHover = xgui.theme.shift( button, step ),
		buttonDown = xgui.theme.shift( button, -step ),
		border = border,
		borderSubtle = xgui.theme.lerpColor( 0.5, card, border ),
		text = text,
		textMuted = xgui.theme.lerpColor( 0.42, text, bg ),
		textDisabled = xgui.theme.lerpColor( 0.62, text, bg ),
		rowAlt = xgui.theme.lerpColor( 0.35, input, card ),
		rowHover = xgui.theme.shift( card, isLight and -10 or 14 ),
		danger = isLight and Color( 220, 38, 38 ) or Color( 239, 68, 68 ),
		dangerHover = isLight and Color( 185, 28, 28 ) or Color( 220, 38, 38 ),
		success = isLight and Color( 22, 163, 74 ) or Color( 34, 197, 94 ),
		warning = isLight and Color( 217, 119, 6 ) or Color( 245, 158, 11 ),
		scrollTrack = xgui.theme.lerpColor( 0.5, bg, input ),
		scrollThumb = xgui.theme.lerpColor( 0.65, border, text ),
		shadow = isLight and Color( 15, 23, 42, 45 ) or Color( 0, 0, 0, 150 ),
	}
end

function xgui.theme.extractCoreColors( preset )
	preset = preset or xgui.theme.presets.dark
	local out = { name = preset.name or "Custom Theme" }
	for _, slot in ipairs( xgui.theme.customSlots ) do
		local c = preset[slot.key] or xgui.theme.presets.dark[slot.key]
		out[slot.key] = Color( c.r, c.g, c.b, 255 )
	end
	return out
end

function xgui.theme.getPreset( presetId )
	if not presetId then return nil end
	return xgui.theme.presets[presetId] or xgui.theme.customPresets[presetId]
end

function xgui.theme.getAllPresetIds()
	local ids = {}
	for _, id in ipairs( xgui.theme.presetOrder ) do
		table.insert( ids, id )
	end
	local customIds = {}
	for id, _ in pairs( xgui.theme.customPresets ) do
		table.insert( customIds, id )
	end
	table.sort( customIds, function( a, b )
		local na = xgui.theme.customPresets[a].name or a
		local nb = xgui.theme.customPresets[b].name or b
		return string.lower( na ) < string.lower( nb )
	end )
	for _, id in ipairs( customIds ) do
		table.insert( ids, id )
	end
	return ids
end

function xgui.theme.loadCustomThemes()
	if not ULib or not ULib.fileExists or not ULib.fileExists( "data/ulx/xgui_themes.txt" ) then return end
	local rawText = ULib.fileRead( "data/ulx/xgui_themes.txt" )
	if not rawText then return end
	rawText = rawText:match( "^.-\n(.*)$" ) or rawText
	local parsed = ULib.parseKeyValues( rawText )
	if type( parsed ) ~= "table" then return end

	xgui.theme.customPresets = {}
	for id, entry in pairs( parsed ) do
		if type( entry ) == "table" and not xgui.theme.presets[id] then
			xgui.theme.customPresets[id] = xgui.theme.expandCustomPreset( id, entry )
		end
	end
end

function xgui.theme.saveCustomThemes()
	if not ULib or not ULib.fileWrite then return end
	if not ULib.fileIsDir( "data/ulx" ) then
		ULib.fileCreateDir( "data/ulx" )
	end
	local serial = {}
	for id, preset in pairs( xgui.theme.customPresets ) do
		local entry = { name = preset.name or id }
		for _, slot in ipairs( xgui.theme.customSlots ) do
			entry[slot.key] = xgui.theme.colorToHex( preset[slot.key] )
		end
		serial[id] = entry
	end
	local output = "// Custom user themes for ULX XGUI.\n" .. ULib.makeKeyValues( serial )
	ULib.fileWrite( "data/ulx/xgui_themes.txt", output )
end

function xgui.theme.makeCustomId( name )
	local slug = string.lower( tostring( name or "custom" ) ):gsub( "[^a-z0-9]+", "_" ):gsub( "^_+", "" ):gsub( "_+$", "" )
	if slug == "" then slug = "theme" end
	local id = "custom_" .. slug
	local suffix = 2
	while xgui.theme.presets[id] or xgui.theme.customPresets[id] do
		id = "custom_" .. slug .. "_" .. suffix
		suffix = suffix + 1
	end
	return id
end

function xgui.theme.saveCustom( id, name, colorsTable )
	if not id or id == "" or xgui.theme.presets[id] then
		id = xgui.theme.makeCustomId( name )
	end
	local raw = { name = ( name and name:Trim() ~= "" ) and name:Trim() or "Custom Theme" }
	for _, slot in ipairs( xgui.theme.customSlots ) do
		raw[slot.key] = colorsTable[slot.key]
	end
	xgui.theme.customPresets[id] = xgui.theme.expandCustomPreset( id, raw )
	xgui.theme.saveCustomThemes()
	previewPreset = nil
	xgui.settings = xgui.settings or {}
	xgui.settings.themePreset = id
	local acc = xgui.theme.customPresets[id].defaultAccent
	xgui.settings.accentColor = Color( acc.r, acc.g, acc.b, 255 )
	xgui.theme.invalidate()
	hook.Run( "XGUIThemeListChanged" )
	return id
end

function xgui.theme.deleteCustom( id )
	if not id or not xgui.theme.customPresets[id] then return false end
	xgui.theme.customPresets[id] = nil
	xgui.theme.saveCustomThemes()
	previewPreset = nil
	if xgui.settings and xgui.settings.themePreset == id then
		xgui.theme.setPreset( "dark", true )
	else
		xgui.theme.invalidate()
	end
	hook.Run( "XGUIThemeListChanged" )
	return true
end

function xgui.theme.setPreview( rawColors )
	if not rawColors then
		previewPreset = nil
	else
		previewPreset = xgui.theme.expandCustomPreset( "__preview", rawColors )
	end
	return xgui.theme.invalidate()
end

function xgui.theme.clearPreview()
	if previewPreset then
		previewPreset = nil
		xgui.theme.invalidate()
	end
end

function xgui.theme.exportCode( colorsOrId )
	local source
	if type( colorsOrId ) == "string" then
		source = xgui.theme.getPreset( colorsOrId )
	elseif type( colorsOrId ) == "table" then
		source = colorsOrId
	end
	if not source then return nil end

	local safeName = tostring( source.name or "Custom Theme" ):gsub( "[|\r\n]", " " ):Trim()
	if safeName == "" then safeName = "Custom Theme" end
	local parts = { "ULXTHEME1", safeName }
	for _, slot in ipairs( xgui.theme.customSlots ) do
		local c = source[slot.key] or xgui.theme.presets.dark[slot.key]
		table.insert( parts, xgui.theme.colorToHex( c ) )
	end
	return table.concat( parts, "|" )
end

function xgui.theme.importCode( code )
	if type( code ) ~= "string" then return nil, "Theme code must be a string." end
	local trimmed = code:Trim()
	local parts = string.Explode( "|", trimmed )
	if parts[1] ~= "ULXTHEME1" then
		return nil, "Invalid theme code header (expected ULXTHEME1)."
	end
	if #parts < 2 + #xgui.theme.customSlots then
		return nil, "Theme code is incomplete."
	end
	local out = { name = ( parts[2] and parts[2]:Trim() ~= "" ) and parts[2]:Trim() or "Imported Theme" }
	for i, slot in ipairs( xgui.theme.customSlots ) do
		local col = xgui.theme.hexToColor( parts[2 + i] )
		if not col then
			return nil, "Invalid hex color for " .. slot.label .. ": " .. tostring( parts[2 + i] )
		end
		out[slot.key] = col
	end
	return out
end

xgui.theme.loadCustomThemes()

---------------------------------
-- Active Theme Computation
---------------------------------
local activeCache = nil

local function buildActiveTheme()
	local settings = xgui.settings or {}
	local presetId = settings.themePreset or "classic"
	local preset = previewPreset or xgui.theme.getPreset( presetId ) or xgui.theme.presets.classic

	local t = {}
	for k, v in pairs( preset ) do
		if IsColor( v ) or ( type( v ) == "table" and v.r and v.g and v.b ) then
			t[k] = Color( v.r, v.g, v.b, v.a or 255 )
		else
			t[k] = v
		end
	end

	local accent
	if previewPreset then
		accent = Color( previewPreset.defaultAccent.r, previewPreset.defaultAccent.g, previewPreset.defaultAccent.b, 255 )
	else
		accent = settings.accentColor
		if type( accent ) == "table" and accent.r and accent.g and accent.b then
			accent = Color( tonumber( accent.r ) or 56, tonumber( accent.g ) or 189, tonumber( accent.b ) or 248, 255 )
		else
			accent = Color( preset.defaultAccent.r, preset.defaultAccent.g, preset.defaultAccent.b, 255 )
		end
	end

	local bgAlpha = math.Clamp( tonumber( settings.bgAlpha ) or 248, 180, 255 )

	t.accent = accent
	t.accentHover = xgui.theme.shift( accent, preset.isLight and -18 or 18 )
	t.accentDown = xgui.theme.shift( accent, preset.isLight and -34 or -22 )
	t.accentSoft = Color( accent.r, accent.g, accent.b, preset.isLight and 32 or 36 )
	t.accentMuted = Color( accent.r, accent.g, accent.b, preset.isLight and 64 or 72 )
	t.textOnAccent = xgui.theme.contrastText( accent )
	t.bgAlpha = bgAlpha
	t.bgWindow = Color( t.bg.r, t.bg.g, t.bg.b, bgAlpha )
	t.sidebarWindow = Color( t.sidebar.r, t.sidebar.g, t.sidebar.b, bgAlpha )
	t.headerWindow = Color( t.header.r, t.header.g, t.header.b, bgAlpha )

	activeCache = t
	return t
end

function xgui.theme.get()
	if not activeCache then
		return buildActiveTheme()
	end
	return activeCache
end

function xgui.theme.getPresetSize( presetId )
	local scrW, scrH = ScrW(), ScrH()
	local maxScreenW = math.max( 600, scrW - 24 )
	local maxScreenH = math.max( 420, scrH - 24 )

	if presetId == "custom" and xgui.settings and xgui.settings.customSize then
		local cw = tonumber( xgui.settings.customSize.w ) or math.floor( scrW * 0.64 )
		local ch = tonumber( xgui.settings.customSize.h ) or math.floor( scrH * 0.70 )
		return math.Clamp( math.floor( cw ), math.min( xgui.theme.MIN_WIN_W, maxScreenW ), maxScreenW ),
			math.Clamp( math.floor( ch ), math.min( xgui.theme.MIN_WIN_H, maxScreenH ), maxScreenH )
	end

	local preset = xgui.theme.sizePresets[presetId or "normal"] or xgui.theme.sizePresets.normal
	local targetW = math.Clamp( math.floor( scrW * preset.wFrac ), preset.minW, preset.maxW )
	local targetH = math.Clamp( math.floor( scrH * preset.hFrac ), preset.minH, preset.maxH )

	return math.min( targetW, maxScreenW ), math.min( targetH, maxScreenH )
end

function xgui.theme.getWindowSize()
	local settings = xgui.settings or {}
	return xgui.theme.getPresetSize( settings.windowSize or "normal" )
end

function xgui.theme.getSizeLabel( presetId )
	local w, h = xgui.theme.getPresetSize( presetId )
	local preset = xgui.theme.sizePresets[presetId]
	local baseName = preset and preset.name or "Normal (Auto)"
	return string.format( "%s - %dx%d", baseName, w, h )
end

function xgui.theme.invalidate()
	activeCache = nil
	local t = buildActiveTheme()
	xgui.theme.syncSkin( t )
	hook.Run( "XGUIThemeChanged", t )
	return t
end

function xgui.theme.setPreset( presetId, resetAccent )
	local preset = xgui.theme.getPreset( presetId )
	if not preset then return end
	previewPreset = nil
	xgui.settings = xgui.settings or {}
	xgui.settings.themePreset = presetId
	if resetAccent or preset.isCustom then
		local def = preset.defaultAccent
		xgui.settings.accentColor = Color( def.r, def.g, def.b, 255 )
	end
	return xgui.theme.invalidate()
end

function xgui.theme.setAccent( col )
	if not col then return end
	xgui.settings = xgui.settings or {}
	xgui.settings.accentColor = Color( tonumber( col.r ) or 56, tonumber( col.g ) or 189, tonumber( col.b ) or 248, 255 )
	return xgui.theme.invalidate()
end

function xgui.theme.setAlpha( alpha )
	xgui.settings = xgui.settings or {}
	xgui.settings.bgAlpha = math.Clamp( tonumber( alpha ) or 248, 180, 255 )
	return xgui.theme.invalidate()
end

---------------------------------
-- Drawing Primitives
---------------------------------
function xgui.theme.drawOutlinedRoundedBox( radius, x, y, w, h, bgCol, borderCol )
	local r = math.min( radius or 4, 4 )
	if borderCol then
		draw.RoundedBox( r, x, y, w, h, borderCol )
		if w > 2 and h > 2 then
			draw.RoundedBox( math.max( 0, r - 1 ), x + 1, y + 1, w - 2, h - 2, bgCol )
		end
	else
		draw.RoundedBox( r, x, y, w, h, bgCol )
	end
end

function xgui.theme.drawCard( x, y, w, h, radius )
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( radius or 4, x, y, w, h, t.card, t.borderSubtle )
end

---------------------------------
-- Modern Derma Skin ("XGUI_Modern")
---------------------------------
local MODERN_SKIN = {}
MODERN_SKIN.PrintName = "ULX Modern"
MODERN_SKIN.Author = "ULX Modern UI"
MODERN_SKIN.DermaVersion = 1

function xgui.theme.syncSkin( t )
	t = t or xgui.theme.get()
	MODERN_SKIN.text_dark = t.text
	MODERN_SKIN.text_normal = t.text
	MODERN_SKIN.text_bright = t.text
	MODERN_SKIN.text_highlight = t.accent
	MODERN_SKIN.colTextEntryText = t.text
	MODERN_SKIN.colTextEntryTextHighlight = t.accent
	MODERN_SKIN.colTextEntryTextCursor = t.accent
	MODERN_SKIN.colTextEntryTextPlaceholder = t.textMuted
	MODERN_SKIN.colMenuBG = t.card
	MODERN_SKIN.colMenuBorder = t.border
	MODERN_SKIN.control_color = t.button
	MODERN_SKIN.control_color_highlight = t.buttonHover
	MODERN_SKIN.control_color_active = t.accent
	MODERN_SKIN.control_color_dark = t.surface

	MODERN_SKIN.Colours = {
		Window = {
			TitleActive = t.text,
			TitleInactive = t.textMuted,
		},
		Button = {
			Normal = t.text,
			Hover = t.text,
			Down = t.text,
			Disabled = t.textDisabled,
		},
		Tab = {
			Active = {
				Normal = t.text,
				Hover = t.text,
				Down = t.text,
				Disabled = t.textDisabled,
			},
			Inactive = {
				Normal = t.textMuted,
				Hover = t.text,
				Down = t.text,
				Disabled = t.textDisabled,
			},
		},
		Label = {
			Default = t.text,
			Bright = t.text,
			Dark = t.text,
			Highlight = t.accent,
		},
		Tree = {
			Lines = t.border,
			Normal = t.text,
			Hover = t.text,
			Selected = t.textOnAccent,
		},
		Properties = {
			Line_Normal = t.surface,
			Line_Selected = t.accentSoft,
			Line_Hover = t.rowHover,
			Title = t.text,
			Column_Normal = t.surface,
			Column_Selected = t.accentSoft,
			Column_Hover = t.rowHover,
			Border = t.border,
			Label_Normal = t.text,
			Label_Selected = t.text,
			Label_Hover = t.text,
			Label_Disabled = t.textDisabled,
		},
		Category = {
			Header = t.text,
			Header_Closed = t.textMuted,
			Line = {
				Text = t.text,
				Text_Hover = t.text,
				Text_Selected = t.textOnAccent,
				Button = t.surface,
				Button_Hover = t.rowHover,
				Button_Selected = t.accent,
			},
			LineAlt = {
				Text = t.text,
				Text_Hover = t.text,
				Text_Selected = t.textOnAccent,
				Button = t.rowAlt,
				Button_Hover = t.rowHover,
				Button_Selected = t.accent,
			},
		},
		TooltipText = t.text,
	}

	if derma.SkinList and derma.SkinList["XGUI_Modern"] then
		local existing = derma.SkinList["XGUI_Modern"]
		for k, v in pairs( MODERN_SKIN ) do
			if type( v ) ~= "function" then
				existing[k] = v
			end
		end
	end
end

function MODERN_SKIN:PaintFrame( panel, w, h )
	local t = xgui.theme.get()
	draw.RoundedBox( 10, 0, 0, w, h, t.border )
	draw.RoundedBox( 9, 1, 1, w - 2, h - 2, t.bgWindow )
	draw.RoundedBoxEx( 9, 1, 1, w - 2, 32, t.headerWindow, true, true, false, false )
	surface.SetDrawColor( t.borderSubtle )
	surface.DrawRect( 1, 32, w - 2, 1 )
end

function MODERN_SKIN:PaintPanel( panel, w, h )
	if not panel.m_bBackground then return end
	local t = xgui.theme.get()
	draw.RoundedBox( 6, 0, 0, w, h, t.surface )
end

function MODERN_SKIN:PaintButton( panel, w, h )
	if not panel.m_bBackground then return end
	local t = xgui.theme.get()
	local bg = t.button
	if panel:GetDisabled() then
		bg = xgui.theme.alpha( t.button, 120 )
	elseif panel.Depressed or panel:IsSelected() or panel:GetToggle() then
		bg = t.buttonDown
	elseif panel.Hovered then
		bg = t.buttonHover
	end
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, t.borderSubtle )
end

function MODERN_SKIN:PaintWindowCloseButton( panel, w, h )
	if not panel.m_bBackground then return end
	local t = xgui.theme.get()
	local bg = panel.Hovered and t.danger or Color( 0, 0, 0, 0 )
	if panel.Depressed then bg = t.dangerHover end
	if bg.a > 0 then
		draw.RoundedBox( 6, 2, 2, w - 4, h - 4, bg )
	end
	local col = panel.Hovered and Color( 255, 255, 255 ) or t.textMuted
	surface.SetDrawColor( col )
	local cx, cy = math.floor( w * 0.5 ), math.floor( h * 0.5 )
	local s = 4
	surface.DrawLine( cx - s, cy - s, cx + s, cy + s )
	surface.DrawLine( cx - s + 1, cy - s, cx + s + 1, cy + s )
	surface.DrawLine( cx + s, cy - s, cx - s, cy + s )
	surface.DrawLine( cx + s - 1, cy - s, cx - s - 1, cy + s )
end

function MODERN_SKIN:PaintTextEntry( panel, w, h )
	local t = xgui.theme.get()
	if panel.m_bBackground then
		local focused = panel:HasFocus()
		local border = focused and t.accent or t.border
		local bg = panel:GetDisabled() and xgui.theme.alpha( t.input, 150 ) or ( focused and t.inputFocus or t.input )
		xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, bg, border )
	end

	if panel.GetPlaceholderText and panel.GetPlaceholderColor and panel:GetPlaceholderText() and panel:GetPlaceholderText():Trim() ~= "" and panel:GetText() == "" then
		local oldText = panel:GetText()
		local str = panel:GetPlaceholderText()
		if str:StartWith( "#" ) then str = str:sub( 2 ) end
		str = language.GetPhrase( str )
		panel:SetText( str )
		panel:DrawTextEntryText( t.textMuted, t.accent, t.accent )
		panel:SetText( oldText )
		return
	end

	panel:DrawTextEntryText( t.text, t.accent, t.accent )
end

function MODERN_SKIN:PaintComboBox( panel, w, h )
	local t = xgui.theme.get()
	local active = panel:IsMenuOpen() or panel.Hovered
	local border = active and t.accent or t.border
	local bg = panel:GetDisabled() and xgui.theme.alpha( t.button, 120 ) or ( active and t.buttonHover or t.button )
	xgui.theme.drawOutlinedRoundedBox( 3, 0, 0, w, h, bg, border )
	surface.SetDrawColor( active and t.accent or t.borderSubtle )
	surface.DrawRect( w - 22, 4, 1, h - 8 )
end

function MODERN_SKIN:PaintComboDownArrow( panel, w, h )
	local t = xgui.theme.get()
	local col = panel:GetDisabled() and t.textDisabled or t.text
	local cx, cy = math.floor( w * 0.5 ), math.floor( h * 0.5 )
	draw.NoTexture()
	surface.SetDrawColor( col )
	surface.DrawPoly( {
		{ x = cx - 4, y = cy - 2 },
		{ x = cx + 4, y = cy - 2 },
		{ x = cx,     y = cy + 3 },
	} )
end

function MODERN_SKIN:PaintCheckBox( panel, w, h )
	local t = xgui.theme.get()
	local checked = panel:GetChecked()
	local bg = checked and t.accent or t.input
	local border = checked and t.accent or ( panel.Hovered and t.accent or t.border )
	xgui.theme.drawOutlinedRoundedBox( 4, 0, 0, w, h, bg, border )
	if checked then
		surface.SetDrawColor( t.textOnAccent )
		surface.DrawLine( 3, math.floor( h * 0.5 ), math.floor( w * 0.42 ), h - 4 )
		surface.DrawLine( 3, math.floor( h * 0.5 ) + 1, math.floor( w * 0.42 ), h - 3 )
		surface.DrawLine( math.floor( w * 0.42 ), h - 4, w - 3, 3 )
		surface.DrawLine( math.floor( w * 0.42 ), h - 3, w - 3, 4 )
	end
end

function MODERN_SKIN:PaintListView( panel, w, h )
	if not panel.m_bBackground then return end
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, t.input, t.borderSubtle )
end

function MODERN_SKIN:PaintListViewLine( panel, w, h )
	local t = xgui.theme.get()
	if panel:IsSelected() then
		surface.SetDrawColor( t.accentMuted )
		surface.DrawRect( 1, 0, w - 2, h )
		surface.SetDrawColor( t.accent )
		surface.DrawRect( 1, 0, 3, h )
	elseif panel.Hovered then
		surface.SetDrawColor( t.rowHover )
		surface.DrawRect( 1, 0, w - 2, h )
	elseif panel.m_bAlt then
		surface.SetDrawColor( t.rowAlt )
		surface.DrawRect( 1, 0, w - 2, h )
	end
end

function MODERN_SKIN:PaintMenu( panel, w, h )
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, t.card, t.border )
end

function MODERN_SKIN:PaintMenuOption( panel, w, h )
	local t = xgui.theme.get()
	if panel.m_bBackground and ( panel.Hovered or panel.Highlight ) then
		draw.RoundedBox( 4, 3, 1, w - 6, h - 2, t.accentSoft )
	end
	if panel:GetChecked() then
		draw.SimpleText( "*", "XGUI_BodyBold", 10, h * 0.5, t.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
end

function MODERN_SKIN:PaintMenuSpacer( panel, w, h )
	local t = xgui.theme.get()
	surface.SetDrawColor( t.borderSubtle )
	surface.DrawRect( 6, math.floor( h * 0.5 ), w - 12, 1 )
end

function MODERN_SKIN:PaintVScrollBar( panel, w, h )
	local t = xgui.theme.get()
	draw.RoundedBox( 4, 2, 0, w - 4, h, t.scrollTrack )
end

function MODERN_SKIN:PaintScrollBarGrip( panel, w, h )
	local t = xgui.theme.get()
	local col = ( panel.Hovered or panel.Depressed ) and t.accent or t.scrollThumb
	draw.RoundedBox( 4, 3, 1, w - 6, h - 2, col )
end

function MODERN_SKIN:PaintButtonUp( panel, w, h )
	-- Slim modern scrollbar: no bulky arrows
end

function MODERN_SKIN:PaintButtonDown( panel, w, h )
	-- Slim modern scrollbar: no bulky arrows
end

function MODERN_SKIN:PaintCollapsibleCategory( panel, w, h )
	local t = xgui.theme.get()
	local headerH = panel.Header and panel.Header:GetTall() or 24
	local expanded = panel:GetExpanded()
	if h > headerH + 2 then
		xgui.theme.drawOutlinedRoundedBox( 3, 0, 0, w, h, t.surface, t.borderSubtle )
	end
	local hovered = panel.Header and panel.Header.Hovered
	local hbg = hovered and t.buttonHover or t.button
	local hborder = hovered and t.accent or t.border
	xgui.theme.drawOutlinedRoundedBox( 3, 0, 0, w, headerH, hbg, hborder )
	if expanded then
		surface.SetDrawColor( t.accent )
		surface.DrawRect( 1, 1, 3, headerH - 2 )
	end
	if not IsValid( panel.checkBox ) then
		local cx = w - 13
		local cy = math.floor( headerH * 0.5 )
		draw.NoTexture()
		surface.SetDrawColor( hovered and t.text or t.textMuted )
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

function MODERN_SKIN:PaintCategoryList( panel, w, h )
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, t.surface, t.borderSubtle )
end

function MODERN_SKIN:PaintTooltip( panel, w, h )
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, t.card, t.accent )
end

function MODERN_SKIN:PaintProgress( panel, w, h )
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, t.input, t.borderSubtle )
	local frac = math.Clamp( panel:GetFraction() or 0, 0, 1 )
	if frac > 0 then
		draw.RoundedBox( 5, 2, 2, math.max( 6, ( w - 4 ) * frac ), h - 4, t.accent )
	end
end

function MODERN_SKIN:PaintPropertySheet( panel, w, h )
	local t = xgui.theme.get()
	local activeTab = panel:GetActiveTab()
	local offset = activeTab and ( activeTab:GetTall() - 4 ) or 0
	xgui.theme.drawOutlinedRoundedBox( 8, 0, offset, w, h - offset, t.surface, t.borderSubtle )
end

function MODERN_SKIN:PaintTab( panel, w, h )
	local t = xgui.theme.get()
	local isActive = panel:IsActive()
	local bg = isActive and t.card or ( panel.Hovered and t.cardHover or t.surface )
	draw.RoundedBoxEx( 6, 0, 0, w, h - ( isActive and 0 or 3 ), bg, true, true, false, false )
	if isActive then
		surface.SetDrawColor( t.accent )
		surface.DrawRect( 6, h - 3, w - 12, 2 )
	end
end

function MODERN_SKIN:PaintTree( panel, w, h )
	if not panel.m_bBackground then return end
	local t = xgui.theme.get()
	xgui.theme.drawOutlinedRoundedBox( 6, 0, 0, w, h, t.input, t.borderSubtle )
end

function MODERN_SKIN:PaintTreeNodeButton( panel, w, h )
	if not panel.m_bSelected then return end
	local t = xgui.theme.get()
	draw.RoundedBox( 4, 34, 0, w - 36, h, t.accentMuted )
end

function MODERN_SKIN:PaintNumberUp( panel, w, h )
	local t = xgui.theme.get()
	local col = panel.Hovered and t.accent or t.textMuted
	draw.SimpleText( "+", "XGUI_SmallBold", w * 0.5, h * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function MODERN_SKIN:PaintNumberDown( panel, w, h )
	local t = xgui.theme.get()
	local col = panel.Hovered and t.accent or t.textMuted
	draw.SimpleText( "-", "XGUI_SmallBold", w * 0.5, h * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function MODERN_SKIN:PaintSliderKnob( panel, w, h )
	local t = xgui.theme.get()
	local col = ( panel.Hovered or panel.Depressed ) and t.accentHover or t.accent
	draw.RoundedBox( math.floor( math.min( w, h ) * 0.5 ), 1, 1, w - 2, h - 2, col )
end

xgui.theme.syncSkin()
derma.DefineSkin( "XGUI_Modern", "Modern customizable dark/light theme for ULX XGUI", MODERN_SKIN )
