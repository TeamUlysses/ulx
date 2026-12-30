ulx.common_kick_reasons = ulx.common_kick_reasons or {}
function ulx.populateKickReasons( reasons )
	table.Empty( ulx.common_kick_reasons )
	table.Merge( ulx.common_kick_reasons, reasons )
end

ulx.maps = ulx.maps or {}
function ulx.populateClMaps( maps )
	table.Empty( ulx.maps )
	table.Merge( ulx.maps, maps )
end

ulx.gamemodes = ulx.gamemodes or {}
function ulx.populateClGamemodes( gamemodes )
	table.Empty( ulx.gamemodes )
	table.Merge( ulx.gamemodes, gamemodes )
end

ulx.votemaps = ulx.votemaps or {}
function ulx.populateClVotemaps( votemaps )
	table.Empty( ulx.votemaps )
	table.Merge( ulx.votemaps, votemaps )
end

function ulx.soundComplete( ply, args )
	local targs = string.Trim( args )
	local soundList = {}

	local relpath = targs:GetPathFromFilename()
	local sounds = file.Find( "sound/" .. relpath .. "*", "GAME" )
	for _, sound in ipairs( sounds ) do
		if targs:len() == 0 or (relpath .. sound):sub( 1, targs:len() ) == targs then
			table.insert( soundList, relpath .. sound )
		end
	end

	return soundList
end

function ulx.blindUser( bool, amt )
	if bool then
		local function blind()
			draw.RoundedBox( 0, 0, 0, ScrW(), ScrH(), Color( 255, 255, 255, amt ) )
		end
		hook.Add( "HUDPaint", "ulx_blind", blind )
	else
		hook.Remove( "HUDPaint", "ulx_blind" )
	end
end



net.Receive( "ulx_blind", function( ln )
	local bool = net.ReadBool()
	local amt = net.ReadInt(16)
	ulx.blindUser( bool, amt )
end )

local curVote

local voteFallbackTheme = {
	bgWindow = Color( 46, 49, 54, 244 ),
	headerWindow = Color( 38, 41, 46, 248 ),
	surface = Color( 54, 58, 64, 235 ),
	button = Color( 74, 80, 89, 255 ),
	border = Color( 92, 98, 108, 255 ),
	borderSubtle = Color( 70, 75, 84, 255 ),
	text = Color( 236, 238, 242, 255 ),
	textMuted = Color( 168, 174, 184, 255 ),
	accent = Color( 66, 139, 202, 255 ),
	textOnAccent = Color( 255, 255, 255, 255 ),
	danger = Color( 212, 72, 72, 255 ),
}

local function getVoteTheme()
	if xgui and xgui.theme and xgui.theme.get then
		return xgui.theme.get()
	end
	return voteFallbackTheme
end

local function scaleAlpha( col, frac, maxAlpha )
	local baseA = col.a or 255
	if maxAlpha then baseA = math.min( baseA, maxAlpha ) end
	return Color( col.r, col.g, col.b, math.floor( baseA * frac ) )
end

local function wrapTextLines( text, font, maxW )
	surface.SetFont( font )
	local lines = {}
	local rawLines = string.Explode( "\n", tostring( text or "" ) )
	for _, raw in ipairs( rawLines ) do
		local words = string.Explode( " ", raw )
		local current = ""
		for _, word in ipairs( words ) do
			local candidate = current == "" and word or ( current .. " " .. word )
			if surface.GetTextSize( candidate ) <= maxW or current == "" then
				current = candidate
			else
				table.insert( lines, current )
				current = word
			end
		end
		table.insert( lines, current )
	end
	if #lines == 0 then
		lines[ 1 ] = ""
	end
	return lines
end

local function buildVoteLayout( vote, titleFont, bodyFont, smallFont )
	local pad = 12
	local keySize = 22
	local rowGap = 5
	local minW = 250
	local maxW = math.max( minW, math.min( 380, math.floor( ScrW() * 0.36 ) ) )

	surface.SetFont( titleFont )
	local titleW, titleLineH = surface.GetTextSize( vote.title )
	local desiredW = titleW + pad * 2 + 4

	surface.SetFont( bodyFont )
	local _, bodyLineH = surface.GetTextSize( "Ag" )

	local entries = {}
	for i = 1, 10 do
		local opt = vote.options[ i ]
		if opt and opt ~= "" then
			local optW = surface.GetTextSize( opt )
			desiredW = math.max( desiredW, optW + pad * 2 + keySize + 24 )
			table.insert( entries, {
				id = i,
				key = tostring( i % 10 ),
				text = opt,
			} )
		end
	end

	local cardW = math.Clamp( math.ceil( desiredW ), minW, maxW )
	local titleLines = wrapTextLines( vote.title, titleFont, cardW - pad * 2 )

	local optTextMaxW = cardW - pad * 2 - keySize - 22
	local optionsH = 0
	for idx, entry in ipairs( entries ) do
		entry.lines = wrapTextLines( entry.text, bodyFont, optTextMaxW )
		entry.h = math.max( 28, #entry.lines * ( bodyLineH + 2 ) + 10 )
		optionsH = optionsH + entry.h
		if idx < #entries then
			optionsH = optionsH + rowGap
		end
	end

	surface.SetFont( smallFont )
	local _, smallLineH = surface.GetTextSize( "Ag" )

	local eyebrowH = 20
	local headerH = pad + eyebrowH + 6 + #titleLines * ( titleLineH + 2 ) + 10
	local barH = 3
	local footerH = smallLineH + 10
	local totalH = headerH + barH + 10 + optionsH + 8 + footerH + 4

	vote.layout = {
		scrW = ScrW(),
		titleFont = titleFont,
		pad = pad,
		keySize = keySize,
		rowGap = rowGap,
		cardW = cardW,
		totalH = totalH,
		eyebrowH = eyebrowH,
		headerH = headerH,
		barH = barH,
		titleLineH = titleLineH,
		bodyLineH = bodyLineH,
		smallLineH = smallLineH,
		titleLines = titleLines,
		entries = entries,
	}
end

local function optionsDraw()
	if not curVote then return end

	local now = CurTime()
	local endtime = curVote.endtime
	if now > endtime then
		curVote = nil
		return -- Expired
	end

	local hasThemeFonts = xgui and xgui.theme ~= nil
	local titleFont = hasThemeFonts and "XGUI_Header" or "DermaDefaultBold"
	local bodyFont = hasThemeFonts and "XGUI_Body" or "DermaDefault"
	local keyFont = hasThemeFonts and "XGUI_SmallBold" or "DermaDefaultBold"
	local smallFont = hasThemeFonts and "XGUI_Small" or "DermaDefault"

	if not curVote.layout or curVote.layout.scrW ~= ScrW() or curVote.layout.titleFont ~= titleFont then
		buildVoteLayout( curVote, titleFont, bodyFont, smallFont )
	end

	local L = curVote.layout
	local th = getVoteTheme()

	-- Smooth cubic ease-out slide & fade in
	local elapsed = math.max( 0, now - curVote.startTime )
	local t = math.Clamp( elapsed / 0.18, 0, 1 )
	local ease = 1 - math.pow( 1 - t, 3 )
	local alphaFrac = ease

	local x = math.floor( 16 - ( 1 - ease ) * 18 )
	local y = math.Clamp( math.floor( ScrH() * 0.42 - L.totalH * 0.5 ), 16, math.max( 16, ScrH() - L.totalH - 16 ) )
	local w = L.cardW
	local h = L.totalH

	local remaining = math.max( 0, endtime - now )
	local frac = math.Clamp( remaining / curVote.duration, 0, 1 )
	local urgent = remaining <= 5
	local statusCol = urgent and ( th.danger or voteFallbackTheme.danger ) or th.accent

	-- Outer card border & body (crisp classic corners)
	draw.RoundedBox( 4, x, y, w, h, scaleAlpha( th.border, alphaFrac ) )
	draw.RoundedBox( 3, x + 1, y + 1, w - 2, h - 2, scaleAlpha( th.bgWindow, alphaFrac ) )

	-- Header surface with top accent rule
	draw.RoundedBoxEx( 3, x + 1, y + 1, w - 2, L.headerH - 1, scaleAlpha( th.headerWindow, alphaFrac ), true, true, false, false )
	surface.SetDrawColor( scaleAlpha( th.accent, alphaFrac ) )
	surface.DrawRect( x + 1, y + 1, w - 2, 2 )

	-- Eyebrow row: classic label + remaining time
	local ey = y + L.pad
	draw.SimpleText( "ULX Vote", keyFont, x + L.pad, ey + L.eyebrowH * 0.5, scaleAlpha( th.textMuted, alphaFrac ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	local timeStr = tostring( math.ceil( remaining ) ) .. "s"
	draw.SimpleText( timeStr, keyFont, x + w - L.pad, ey + L.eyebrowH * 0.5, scaleAlpha( statusCol, alphaFrac ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

	-- Title lines
	local ty = ey + L.eyebrowH + 6
	local textCol = scaleAlpha( th.text, alphaFrac )
	for _, line in ipairs( L.titleLines ) do
		draw.SimpleText( line, titleFont, x + L.pad, ty, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		ty = ty + L.titleLineH + 2
	end

	-- Countdown progress bar
	local barY = y + L.headerH
	surface.SetDrawColor( scaleAlpha( th.borderSubtle, alphaFrac ) )
	surface.DrawRect( x + 1, barY, w - 2, L.barH )
	local fillW = math.floor( ( w - 2 ) * frac )
	if fillW > 0 then
		surface.SetDrawColor( scaleAlpha( statusCol, alphaFrac ) )
		surface.DrawRect( x + 1, barY, fillW, L.barH )
	end

	-- Option rows
	local oy = barY + L.barH + 10
	local rowBorderCol = scaleAlpha( th.borderSubtle, alphaFrac )
	local rowBgCol = scaleAlpha( th.surface, alphaFrac )
	local keyBgCol = scaleAlpha( th.button, alphaFrac )
	local keyTxtCol = scaleAlpha( th.accent, alphaFrac )

	local selBorderCol = scaleAlpha( th.accent, alphaFrac )
	local selBgCol = Color(
		math.floor( th.surface.r * 0.82 + th.accent.r * 0.18 ),
		math.floor( th.surface.g * 0.82 + th.accent.g * 0.18 ),
		math.floor( th.surface.b * 0.82 + th.accent.b * 0.18 ),
		math.floor( ( th.surface.a or 255 ) * alphaFrac )
	)
	local selKeyTxtCol = scaleAlpha( th.textOnAccent, alphaFrac )

	for _, entry in ipairs( L.entries ) do
		local rx = x + L.pad
		local rw = w - L.pad * 2
		local rh = entry.h
		local isSelected = curVote.pendingId == entry.id

		draw.RoundedBox( 3, rx, oy, rw, rh, isSelected and selBorderCol or rowBorderCol )
		draw.RoundedBox( 2, rx + 1, oy + 1, rw - 2, rh - 2, isSelected and selBgCol or rowBgCol )

		-- Keycap badge
		local kx = rx + 6
		local ky = oy + math.floor( ( rh - L.keySize ) * 0.5 )
		draw.RoundedBox( 3, kx, ky, L.keySize, L.keySize, isSelected and selBorderCol or keyBgCol )
		draw.SimpleText( entry.key, keyFont, kx + L.keySize * 0.5, ky + L.keySize * 0.5, isSelected and selKeyTxtCol or keyTxtCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		-- Option text
		local textBlockH = #entry.lines * ( L.bodyLineH + 2 ) - 2
		local oty = oy + math.floor( ( rh - textBlockH ) * 0.5 )
		for _, line in ipairs( entry.lines ) do
			draw.SimpleText( line, bodyFont, kx + L.keySize + 10, oty, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			oty = oty + L.bodyLineH + 2
		end

		oy = oy + rh + L.rowGap
	end

	-- Footer hint
	local footerY = y + h - L.smallLineH - 8
	if curVote.pendingId then
		local confirmKey = tostring( curVote.pendingId % 10 )
		local fullHint = "Press [" .. confirmKey .. "] again to confirm  •  Or pick another"
		local shortHint = "Press [" .. confirmKey .. "] again to confirm"
		surface.SetFont( keyFont )
		local hint = surface.GetTextSize( fullHint ) <= ( w - L.pad * 2 ) and fullHint or shortHint
		draw.SimpleText( hint, keyFont, x + L.pad, footerY, scaleAlpha( th.accent, alphaFrac ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
	else
		draw.SimpleText( "Press a number key to vote", smallFont, x + L.pad, footerY, scaleAlpha( th.textMuted, alphaFrac ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
	end
end


net.Receive( "ulx_vote", function( ln )
	local title = net.ReadString()
	local timeout = net.ReadInt(16)
	local options = net.ReadTable()

	local function callback( id )
		if id == 0 then id = 10 end

		if not options[ id ] or options[ id ] == "" then
			return -- Returning nil will keep our hook
		end

		if not curVote then return true end

		if curVote.pendingId ~= id then
			curVote.pendingId = id
			surface.PlaySound( "UI/buttonclick.wav" )
			return -- Keep hook open until the player confirms
		end

		RunConsoleCommand( "ulx_vote", id )
		surface.PlaySound( "UI/buttonclickrelease.wav" )
		curVote = nil
		return true -- Let it know we're done here
	end
	LocalPlayer():AddPlayerOption( title, timeout, callback, optionsDraw )

	local now = CurTime()
	curVote = {
		title = title,
		options = options,
		pendingId = nil,
		startTime = now,
		duration = math.max( 0.001, timeout ),
		endtime = now + timeout,
	}
end )

-- Any language stuff for ULX should go here...

language.Add( "Undone_ulx_ent", "Undone ulx ent command" )
