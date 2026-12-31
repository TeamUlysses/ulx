local CATEGORY_NAME = "User Management"

local function normalizeID( id )
	if not id then return "" end
	id = string.Trim( tostring( id ) )
	if id:match( "^7656119%d%d%d%d%d%d%d%d%d%d$" ) and util.SteamIDFrom64 then
		local converted = util.SteamIDFrom64( id )
		if converted and converted ~= "STEAM_0:0:0" then
			return converted:upper()
		end
	end
	return id:upper()
end

local function checkForValidId( calling_ply, id )
	if id == "BOT" or id == "NULL" then -- Bot check
		return true
	elseif id:find( "%." ) then -- Assume IP and check
	 	if not ULib.isValidIP( id ) then
			ULib.tsayError( calling_ply, "Invalid IP.", true )
			return false
		end
	elseif id:find( ":" ) then
	 	if not ULib.isValidSteamID( id ) then -- Assume steamid and check
			ULib.tsayError( calling_ply, "Invalid steamid.", true )
			return false
		end
	elseif not tonumber( id ) then -- Assume uniqueid and check
		ULib.tsayError( calling_ply, "Invalid Unique ID", true )
		return false
	end

	return true
end

ulx.group_names = {}
ulx.group_names_no_user = {}
local function updateNames()
	table.Empty( ulx.group_names ) -- Don't reassign so we don't lose our refs
	table.Empty( ulx.group_names_no_user )

	for group_name, _ in pairs( ULib.ucl.groups ) do
		table.insert( ulx.group_names, group_name )
		if group_name ~= ULib.ACCESS_ALL then
			table.insert( ulx.group_names_no_user, group_name )
		end
	end
end
hook.Add( ULib.HOOK_UCLCHANGED, "ULXGroupNamesUpdate", updateNames )
updateNames() -- Init

function ulx.usermanagementhelp( calling_ply )
	if calling_ply:IsValid() then
		ULib.clientRPC( calling_ply, "ulx.showUserHelp" )
	else
		ulx.showUserHelp()
	end
end
local usermanagementhelp = ulx.command( CATEGORY_NAME, "ulx usermanagementhelp", ulx.usermanagementhelp )
usermanagementhelp:defaultAccess( ULib.ACCESS_ALL )
usermanagementhelp:help( "See the user management help." )

local function getAuthKey( ply )
	return ULib.ucl.getAuthKey and ULib.ucl.getAuthKey( ply ) or ply:UniqueID()
end

function ulx.adduser( calling_ply, target_ply, group_name )
	local userInfo = ULib.ucl.authed[ getAuthKey( target_ply ) ]

	local id = ULib.ucl.getUserRegisteredID( target_ply )
	if not id then id = target_ply:SteamID() end

	if SERVER and ulx.clearTempGroup then
		ulx.clearTempGroup( id, "manual_adduser" )
	end

	ULib.ucl.addUser( id, userInfo.allow, userInfo.deny, group_name )

	ulx.fancyLogAdmin( calling_ply, "#A added #T to group #s", target_ply, group_name )
end
local adduser = ulx.command( CATEGORY_NAME, "ulx adduser", ulx.adduser, nil, false, false, true )
adduser:addParam{ type=ULib.cmds.PlayerArg }
adduser:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names_no_user, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
adduser:defaultAccess( ULib.ACCESS_SUPERADMIN )
adduser:help( "Add a user to specified group." )

function ulx.adduserid( calling_ply, id, group_name )
	id = normalizeID( id ) -- Steam id needs to be upper (supports SteamID64)

	-- Check for valid and properly formatted ID
	if not checkForValidId( calling_ply, id ) then return false end

	if SERVER and ulx.clearTempGroup then
		ulx.clearTempGroup( id, "manual_adduserid" )
	end

	-- Now add the fool!
	local userInfo = ULib.ucl.users[ id ] or ULib.DEFAULT_GRANT_ACCESS
	ULib.ucl.addUser( id, userInfo.allow, userInfo.deny, group_name )

	if ULib.ucl.users[ id ] and ULib.ucl.users[ id ].name then
		ulx.fancyLogAdmin( calling_ply, "#A added #s to group #s", ULib.ucl.users[ id ].name, group_name )
	else
		ulx.fancyLogAdmin( calling_ply, "#A added userid #s to group #s", id, group_name )
	end
end
local adduserid = ulx.command( CATEGORY_NAME, "ulx adduserid", ulx.adduserid, nil, false, false, true )
adduserid:addParam{ type=ULib.cmds.StringArg, hint="SteamID, IP, or UniqueID" }
adduserid:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names_no_user, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
adduserid:defaultAccess( ULib.ACCESS_SUPERADMIN )
adduserid:help( "Add a user by ID to specified group." )

function ulx.removeuser( calling_ply, target_ply )
	local id = ULib.ucl.getUserRegisteredID( target_ply ) or target_ply:SteamID()
	if SERVER and ulx.clearTempGroup then
		ulx.clearTempGroup( id, "manual_removeuser" )
	end

	ULib.ucl.removeUser( getAuthKey( target_ply ) )

	ulx.fancyLogAdmin( calling_ply, "#A removed all access rights from #T", target_ply )
end
local removeuser = ulx.command( CATEGORY_NAME, "ulx removeuser", ulx.removeuser, nil, false, false, true )
removeuser:addParam{ type=ULib.cmds.PlayerArg }
removeuser:defaultAccess( ULib.ACCESS_SUPERADMIN )
removeuser:help( "Permanently removes a user's access." )

function ulx.removeuserid( calling_ply, id )
	id = normalizeID( id ) -- Steam id needs to be upper (supports SteamID64)

	-- Check for valid and properly formatted ID
	if not checkForValidId( calling_ply, id ) then return false end

	if not ULib.ucl.authed[ id ] and not ULib.ucl.users[ id ] then
		ULib.tsayError( calling_ply, "No player with id \"" .. id .. "\" exists in the ULib user list", true )
		return false
	end

	if SERVER and ulx.clearTempGroup then
		ulx.clearTempGroup( id, "manual_removeuserid" )
	end

	local name = (ULib.ucl.authed[ id ] and ULib.ucl.authed[ id ].name) or (ULib.ucl.users[ id ] and ULib.ucl.users[ id ].name)

	ULib.ucl.removeUser( id )

	if name then
		ulx.fancyLogAdmin( calling_ply, "#A removed all access rights from #s", name )
	else
		ulx.fancyLogAdmin( calling_ply, "#A removed all access rights from #s", id )
	end
end
local removeuserid = ulx.command( CATEGORY_NAME, "ulx removeuserid", ulx.removeuserid, nil, false, false, true )
removeuserid:addParam{ type=ULib.cmds.StringArg, hint="SteamID, IP, or UniqueID" }
removeuserid:defaultAccess( ULib.ACCESS_SUPERADMIN )
removeuserid:help( "Permanently removes a user's access by ID." )

function ulx.userallow( calling_ply, target_ply, access_string, access_tag )
	if access_tag then access_tag = access_tag end

	local accessTable
	if access_tag and access_tag ~= "" then
		accessTable = { [access_string]=access_tag }
	else
		accessTable = { access_string }
	end

	local id = ULib.ucl.getUserRegisteredID( target_ply )
	if not id then id = target_ply:SteamID() end

	local success = ULib.ucl.userAllow( id, accessTable )
	if not success then
		ULib.tsayError( calling_ply, string.format( "User \"%s\" already has access to \"%s\"", target_ply:Nick(), access_string ), true )
	else
		if not access_tag or access_tag == "" then
			ulx.fancyLogAdmin( calling_ply, "#A granted access #q to #T", access_string, target_ply )
		else
			ulx.fancyLogAdmin( calling_ply, "#A granted access #q with tag #q to #T", access_string, access_tag, target_ply )
		end
	end
end
local userallow = ulx.command( CATEGORY_NAME, "ulx userallow", ulx.userallow, nil, false, false, true )
userallow:addParam{ type=ULib.cmds.PlayerArg }
userallow:addParam{ type=ULib.cmds.StringArg, hint="command" } -- TODO, add completes for this
userallow:addParam{ type=ULib.cmds.StringArg, hint="access tag", ULib.cmds.optional }
userallow:defaultAccess( ULib.ACCESS_SUPERADMIN )
userallow:help( "Add to a user's access." )

function ulx.userallowid( calling_ply, id, access_string, access_tag )
	if access_tag then access_tag = access_tag end
	id = normalizeID( id ) -- Steam id needs to be upper (supports SteamID64)

	-- Check for valid and properly formatted ID
	if not checkForValidId( calling_ply, id ) then return false end

	if not ULib.ucl.authed[ id ] and not ULib.ucl.users[ id ] then
		ULib.tsayError( calling_ply, "No player with id \"" .. id .. "\" exists in the ULib user list", true )
		return false
	end

	local accessTable
	if access_tag and access_tag ~= "" then
		accessTable = { [access_string]=access_tag }
	else
		accessTable = { access_string }
	end

	local success = ULib.ucl.userAllow( id, accessTable )
	local name = (ULib.ucl.authed[ id ] and ULib.ucl.authed[ id ].name) or (ULib.ucl.users[ id ] and ULib.ucl.users[ id ].name) or id
	if not success then
		ULib.tsayError( calling_ply, string.format( "User \"%s\" already has access to \"%s\"", name, access_string ), true )
	else
		if not access_tag or access_tag == "" then
			ulx.fancyLogAdmin( calling_ply, "#A granted access #q to #s", access_string, name )
		else
			ulx.fancyLogAdmin( calling_ply, "#A granted access #q with tag #q to #s", access_string, access_tag, name )
		end
	end
end
local userallowid = ulx.command( CATEGORY_NAME, "ulx userallowid", ulx.userallowid, nil, false, false, true )
userallowid:addParam{ type=ULib.cmds.StringArg, hint="SteamID, IP, or UniqueID" }
userallowid:addParam{ type=ULib.cmds.StringArg, hint="command" } -- TODO, add completes for this
userallowid:addParam{ type=ULib.cmds.StringArg, hint="access tag", ULib.cmds.optional }
userallowid:defaultAccess( ULib.ACCESS_SUPERADMIN )
userallowid:help( "Add to a user's access." )

function ulx.userdeny( calling_ply, target_ply, access_string, should_use_neutral )
	local authKey = getAuthKey( target_ply )
	local success = ULib.ucl.userAllow( authKey, access_string, should_use_neutral, true )
	if should_use_neutral then
		success = success or ULib.ucl.userAllow( authKey, access_string, should_use_neutral, false ) -- Remove from both lists
	end

	if should_use_neutral then
		if success then
			ulx.fancyLogAdmin( calling_ply, "#A made access #q neutral to #T", access_string, target_ply )
		else
			ULib.tsayError( calling_ply, string.format( "User \"%s\" isn't denied or allowed access to \"%s\"", target_ply:Nick(), access_string ), true )
		end
	else
		if not success then
			ULib.tsayError( calling_ply, string.format( "User \"%s\" is already denied access to \"%s\"", target_ply:Nick(), access_string ), true )
		else
			ulx.fancyLogAdmin( calling_ply, "#A denied access #q to #T", access_string, target_ply )
		end
	end
end
local userdeny = ulx.command( CATEGORY_NAME, "ulx userdeny", ulx.userdeny, nil, false, false, true )
userdeny:addParam{ type=ULib.cmds.PlayerArg }
userdeny:addParam{ type=ULib.cmds.StringArg, hint="command" } -- TODO, add completes for this
userdeny:addParam{ type=ULib.cmds.BoolArg, hint="remove explicit allow or deny instead of outright denying", ULib.cmds.optional }
userdeny:defaultAccess( ULib.ACCESS_SUPERADMIN )
userdeny:help( "Remove from a user's access." )

function ulx.userdenyid( calling_ply, id, access_string, should_use_neutral )
	id = normalizeID( id ) -- Steam id needs to be upper (supports SteamID64)

	-- Check for valid and properly formatted ID
	if not checkForValidId( calling_ply, id ) then return false end

	if not ULib.ucl.authed[ id ] and not ULib.ucl.users[ id ] then
		ULib.tsayError( calling_ply, "No player with id \"" .. id .. "\" exists in the ULib user list", true )
		return false
	end

	local success = ULib.ucl.userAllow( id, access_string, should_use_neutral, true )
	if should_use_neutral then
		success = success or ULib.ucl.userAllow( id, access_string, should_use_neutral, false ) -- Remove from both lists
	end

	local name = (ULib.ucl.authed[ id ] and ULib.ucl.authed[ id ].name) or (ULib.ucl.users[ id ] and ULib.ucl.users[ id ].name) or id
	if should_use_neutral then
		if success then
			ulx.fancyLogAdmin( calling_ply, "#A made access #q neutral to #s", access_string, name )
		else
			ULib.tsayError( calling_ply, string.format( "User \"%s\" isn't denied or allowed access to \"%s\"", name, access_string ), true )
		end
	else
		if not success then
			ULib.tsayError( calling_ply, string.format( "User \"%s\" is already denied access to \"%s\"", name, access_string ), true )
		else
			ulx.fancyLogAdmin( calling_ply, "#A denied access #q to #s", access_string, name )
		end
	end
end
local userdenyid = ulx.command( CATEGORY_NAME, "ulx userdenyid", ulx.userdenyid, nil, false, false, true )
userdenyid:addParam{ type=ULib.cmds.StringArg, hint="SteamID, IP, or UniqueID" }
userdenyid:addParam{ type=ULib.cmds.StringArg, hint="command" } -- TODO, add completes for this
userdenyid:addParam{ type=ULib.cmds.BoolArg, hint="remove explicit allow or deny instead of outright denying", ULib.cmds.optional }
userdenyid:defaultAccess( ULib.ACCESS_SUPERADMIN )
userdenyid:help( "Remove from a user's access." )

function ulx.addgroup( calling_ply, group_name, inherit_from )
	if ULib.ucl.groups[ group_name ] ~= nil then
		ULib.tsayError( calling_ply, "This group already exists!", true )
		return
	end

	if not ULib.ucl.groups[ inherit_from ] then
		ULib.tsayError( calling_ply, "The group you specified for inheritence doesn't exist!", true )
		return
	end

	ULib.ucl.addGroup( group_name, _, inherit_from )
	ulx.fancyLogAdmin( calling_ply, "#A created group #s which inherits rights from group #s", group_name, inherit_from )
end
local addgroup = ulx.command( CATEGORY_NAME, "ulx addgroup", ulx.addgroup, nil, false, false, true )
addgroup:addParam{ type=ULib.cmds.StringArg, hint="group" }
addgroup:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names, hint="inherits from", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes, default="user", ULib.cmds.optional }
addgroup:defaultAccess( ULib.ACCESS_SUPERADMIN )
addgroup:help( "Create a new group with optional inheritance." )

function ulx.renamegroup( calling_ply, current_group, new_group )
	if ULib.ucl.groups[ new_group ] then
		ULib.tsayError( calling_ply, "The target group already exists!", true )
		return
	end

	ULib.ucl.renameGroup( current_group, new_group )
	ulx.fancyLogAdmin( calling_ply, "#A renamed group #s to #s", current_group, new_group )
end
local renamegroup = ulx.command( CATEGORY_NAME, "ulx renamegroup", ulx.renamegroup, nil, false, false, true )
renamegroup:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names_no_user, hint="current group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
renamegroup:addParam{ type=ULib.cmds.StringArg, hint="new group" }
renamegroup:defaultAccess( ULib.ACCESS_SUPERADMIN )
renamegroup:help( "Renames a group." )

function ulx.setGroupCanTarget( calling_ply, group, can_target )
	if can_target and can_target ~= "" and can_target ~= "*" then
		ULib.ucl.setGroupCanTarget( group, can_target )
		ulx.fancyLogAdmin( calling_ply, "#A changed group #s to only be able to target #s", group, can_target )
	else
		ULib.ucl.setGroupCanTarget( group, nil )
		ulx.fancyLogAdmin( calling_ply, "#A changed group #s to be able to target anyone", group )
	end
end
local setgroupcantarget = ulx.command( CATEGORY_NAME, "ulx setgroupcantarget", ulx.setGroupCanTarget, nil, false, false, true )
setgroupcantarget:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
setgroupcantarget:addParam{ type=ULib.cmds.StringArg, hint="target string", ULib.cmds.optional }
setgroupcantarget:defaultAccess( ULib.ACCESS_SUPERADMIN )
setgroupcantarget:help( "Sets what a group is allowed to target" )

function ulx.removegroup( calling_ply, group_name )
	ULib.ucl.removeGroup( group_name )
	ulx.fancyLogAdmin( calling_ply, "#A removed group #s", group_name )
end
local removegroup = ulx.command( CATEGORY_NAME, "ulx removegroup", ulx.removegroup, nil, false, false, true )
removegroup:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names_no_user, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
removegroup:defaultAccess( ULib.ACCESS_SUPERADMIN )
removegroup:help( "Removes a group. USE WITH CAUTION." )

function ulx.groupallow( calling_ply, group_name, access_string, access_tag )
	access_tag = access_tag

	local accessTable
	if access_tag and access_tag ~= "" then
		accessTable = { [access_string]=access_tag }
	else
		accessTable = { access_string }
	end

	local success = ULib.ucl.groupAllow( group_name, accessTable )
	if not success then
		ULib.tsayError( calling_ply, string.format( "Group \"%s\" already has access to \"%s\"", group_name, access_string ), true )
	else
		if not access_tag or access_tag == "" then
			ulx.fancyLogAdmin( calling_ply, "#A granted access #q to group #s", access_string, group_name )
		else
			ulx.fancyLogAdmin( calling_ply, "#A granted access #q with tag #q to group #s", access_string, access_tag, group_name )
		end
	end
end
local groupallow = ulx.command( CATEGORY_NAME, "ulx groupallow", ulx.groupallow, nil, false, false, true )
groupallow:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
groupallow:addParam{ type=ULib.cmds.StringArg, hint="command" } -- TODO, add completes for this
groupallow:addParam{ type=ULib.cmds.StringArg, hint="access tag", ULib.cmds.optional }
groupallow:defaultAccess( ULib.ACCESS_SUPERADMIN )
groupallow:help( "Add to a group's access." )

function ulx.groupdeny( calling_ply, group_name, access_string )
	local accessTable
	if access_tag and access_tag ~= "" then
		accessTable = { [access_string]=access_tag }
	else
		accessTable = { access_string }
	end

	local success = ULib.ucl.groupAllow( group_name, access_string, true )
	if success then
		ulx.fancyLogAdmin( calling_ply, "#A revoked access #q to group #s", access_string, group_name )
	else
		ULib.tsayError( calling_ply, string.format( "Group \"%s\" doesn't have access to \"%s\"", group_name, access_string ), true )
	end
end
local groupdeny = ulx.command( CATEGORY_NAME, "ulx groupdeny", ulx.groupdeny, nil, false, false, true )
groupdeny:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
groupdeny:addParam{ type=ULib.cmds.StringArg, hint="command" } -- TODO, add completes for this
groupdeny:defaultAccess( ULib.ACCESS_SUPERADMIN )
groupdeny:help( "Remove from a group's access." )

-----------------------------------
-- Temporary Usergroups (SQLite) --
-----------------------------------
if SERVER then
	ulx.tempGroups = ulx.tempGroups or {}
	ulx._applyingTempGroup = false

	local function findOnlinePlayerByID( id )
		for _, ply in ipairs( player.GetAll() ) do
			if ply:SteamID() == id or ply:SteamID64() == id or ply:UniqueID() == id or ULib.splitPort( ply:IPAddress() ) == id then
				return ply
			end
		end
		return nil
	end

	local function ensureTempGroupsTable()
		sql.Query( [[
			CREATE TABLE IF NOT EXISTS ulx_tempgroups (
				id TEXT PRIMARY KEY,
				name TEXT NOT NULL DEFAULT '',
				temp_group TEXT NOT NULL,
				return_group TEXT NOT NULL DEFAULT 'user',
				expires INTEGER NOT NULL,
				admin TEXT NOT NULL DEFAULT '',
				created INTEGER NOT NULL DEFAULT 0
			)
		]] )
	end

	function ulx.saveTempGroupRow( id, data )
		ensureTempGroupsTable()
		local q = string.format(
			"INSERT OR REPLACE INTO ulx_tempgroups (id, name, temp_group, return_group, expires, admin, created) VALUES (%s, %s, %s, %s, %d, %s, %d)",
			sql.SQLStr( id ),
			sql.SQLStr( data.name or "" ),
			sql.SQLStr( data.temp_group ),
			sql.SQLStr( data.return_group or ULib.ACCESS_ALL ),
			math.floor( tonumber( data.expires ) or 0 ),
			sql.SQLStr( data.admin or "" ),
			math.floor( tonumber( data.created ) or os.time() )
		)
		sql.Query( q )
	end

	function ulx.deleteTempGroupRow( id )
		ensureTempGroupsTable()
		sql.Query( "DELETE FROM ulx_tempgroups WHERE id = " .. sql.SQLStr( id ) )
	end

	function ulx.broadcastTempGroupUpdate( id )
		if xgui and xgui.updateData and ulx.tempGroups[ id ] then
			local payload = {}
			payload[ id ] = ulx.tempGroups[ id ]
			xgui.updateData( {}, "tempgroups", payload )
		end
	end

	function ulx.broadcastTempGroupRemove( id )
		if xgui and xgui.removeData then
			xgui.removeData( {}, "tempgroups", { id } )
		end
	end

	function ulx.clearTempGroup( id, reason )
		if not id then return false end
		id = id:upper()
		local entry = ulx.tempGroups[ id ]
		if not entry then return false end

		ulx.tempGroups[ id ] = nil
		ulx.deleteTempGroupRow( id )
		ulx.broadcastTempGroupRemove( id )
		hook.Run( "ULXTempGroupCleared", id, entry, reason or "manual" )
		return true
	end

	function ulx.expireTempGroup( id, silent )
		if not id then return false end
		id = id:upper()
		local entry = ulx.tempGroups[ id ]
		if not entry then return false end

		ulx.tempGroups[ id ] = nil
		ulx.deleteTempGroupRow( id )
		ulx.broadcastTempGroupRemove( id )

		local returnGroup = entry.return_group or ULib.ACCESS_ALL
		if returnGroup == "" or not ULib.ucl.groups[ returnGroup ] then
			returnGroup = ULib.ACCESS_ALL
		end

		local userInfo = ULib.ucl.users[ id ]
		local allows = userInfo and userInfo.allow or {}
		local denies = userInfo and userInfo.deny or {}
		local hasCustomAccess = ( next( allows ) ~= nil ) or ( next( denies ) ~= nil )

		ulx._applyingTempGroup = true
		local ok, err = pcall( function()
			if returnGroup == ULib.ACCESS_ALL and not hasCustomAccess then
				if ULib.ucl.users[ id ] or ULib.ucl.authed[ id ] then
					ULib.ucl.removeUser( id )
				end
			else
				ULib.ucl.addUser( id, allows, denies, returnGroup )
			end
		end )
		ulx._applyingTempGroup = false
		if not ok then
			ErrorNoHalt( "ULX: Failed to revert expired temp group for " .. id .. ": " .. tostring( err ) .. "\n" )
		end

		local displayName = ( entry.name and entry.name ~= "" ) and entry.name or id
		local ply = findOnlinePlayerByID( id )
		if IsValid( ply ) then
			displayName = ply:Nick()
			if not silent then
				ULib.tsay( ply, string.format( "Your temporary group (%s) has expired. You have been returned to %s.", entry.temp_group, returnGroup ) )
			end
		end

		ulx.logString( string.format( "Temporary group %s expired for %s (%s); returned to %s", entry.temp_group, displayName, id, returnGroup ) )
		hook.Run( "ULXTempGroupExpired", id, entry.temp_group, returnGroup )
		return true
	end

	function ulx.setTempUserGroup( id, tempGroup, durationSeconds, name, adminName )
		id = id:upper()
		durationSeconds = math.max( 60, math.floor( tonumber( durationSeconds ) or 60 ) )

		local existing = ulx.tempGroups[ id ]
		local onlinePly = findOnlinePlayerByID( id )
		local resolvedName = name
		if ( not resolvedName or resolvedName == "" ) and IsValid( onlinePly ) then
			resolvedName = onlinePly:Nick()
		end
		if ( not resolvedName or resolvedName == "" ) and ULib.ucl.users[ id ] and ULib.ucl.users[ id ].name then
			resolvedName = ULib.ucl.users[ id ].name
		end
		if ( not resolvedName or resolvedName == "" ) and existing and existing.name then
			resolvedName = existing.name
		end
		resolvedName = resolvedName or id

		-- Preserve the original return_group if reapplying to an active temp user; otherwise capture current group
		local returnGroup
		if existing and existing.return_group and existing.return_group ~= "" then
			returnGroup = existing.return_group
		else
			if IsValid( onlinePly ) then
				returnGroup = onlinePly:GetUserGroup()
			elseif ULib.ucl.users[ id ] and ULib.ucl.users[ id ].group then
				returnGroup = ULib.ucl.users[ id ].group
			else
				returnGroup = ULib.ACCESS_ALL
			end
		end
		if not returnGroup or returnGroup == "" or returnGroup == tempGroup then
			returnGroup = ULib.ACCESS_ALL
		end

		local now = os.time()
		local expires = now + durationSeconds

		local userInfo = ( IsValid( onlinePly ) and ULib.ucl.authed[ getAuthKey( onlinePly ) ] ) or ULib.ucl.users[ id ] or ULib.DEFAULT_GRANT_ACCESS
		local allows = userInfo and userInfo.allow or {}
		local denies = userInfo and userInfo.deny or {}

		ulx._applyingTempGroup = true
		local ok, err = pcall( function()
			ULib.ucl.addUser( id, allows, denies, tempGroup )
		end )
		ulx._applyingTempGroup = false
		if not ok then
			ErrorNoHalt( "ULX: Failed to apply temp group for " .. id .. ": " .. tostring( err ) .. "\n" )
			return false
		end

		local data = {
			id = id,
			name = resolvedName,
			temp_group = tempGroup,
			return_group = returnGroup,
			expires = expires,
			admin = adminName or "(Console)",
			created = now,
		}
		ulx.tempGroups[ id ] = data
		ulx.saveTempGroupRow( id, data )
		ulx.broadcastTempGroupUpdate( id )
		hook.Run( "ULXTempGroupAdded", id, tempGroup, returnGroup, expires, data.admin )
		return true, data
	end

	function ulx.checkExpiredTempGroups()
		local now = os.time()
		local expired = {}
		for id, entry in pairs( ulx.tempGroups ) do
			if now >= ( tonumber( entry.expires ) or 0 ) then
				table.insert( expired, id )
			end
		end
		for _, id in ipairs( expired ) do
			ulx.expireTempGroup( id )
		end
	end

	function ulx.loadTempGroups()
		ensureTempGroupsTable()
		ulx.tempGroups = {}
		local rows = sql.Query( "SELECT id, name, temp_group, return_group, expires, admin, created FROM ulx_tempgroups" )
		if istable( rows ) then
			for _, row in ipairs( rows ) do
				local id = tostring( row.id or "" ):upper()
				if id ~= "" and row.temp_group and row.temp_group ~= "" then
					ulx.tempGroups[ id ] = {
						id = id,
						name = tostring( row.name or "" ),
						temp_group = tostring( row.temp_group ),
						return_group = tostring( row.return_group or ULib.ACCESS_ALL ),
						expires = tonumber( row.expires ) or 0,
						admin = tostring( row.admin or "" ),
						created = tonumber( row.created ) or 0,
					}
				end
			end
		end
		ulx.checkExpiredTempGroups()
	end

	hook.Add( "InitPostEntity", "ULXLoadTempGroups", ulx.loadTempGroups )
	timer.Create( "ULXCheckTempGroups", 30, 0, ulx.checkExpiredTempGroups )

	hook.Add( ULib.HOOK_UCLAUTH, "ULXCheckTempGroupOnAuth", function( ply )
		if not IsValid( ply ) then return end
		local id = ( ULib.ucl.getUserRegisteredID( ply ) or ply:SteamID() ):upper()
		local entry = ulx.tempGroups[ id ]
		if not entry then return end

		if entry.name ~= ply:Nick() then
			entry.name = ply:Nick()
			ulx.saveTempGroupRow( id, entry )
			ulx.broadcastTempGroupUpdate( id )
		end

		if os.time() >= ( tonumber( entry.expires ) or 0 ) then
			ulx.expireTempGroup( id )
		end
	end )

	-- If a user's group is manually changed or removed outside of temp group management, clear the temp group record
	hook.Add( ULib.HOOK_UCLCHANGED, "ULXClearTempGroupOnManualChange", function()
		if ulx._applyingTempGroup then return end
		local toClear = {}
		for id, entry in pairs( ulx.tempGroups ) do
			local uclUser = ULib.ucl.users[ id ]
			if not uclUser or uclUser.group ~= entry.temp_group then
				table.insert( toClear, id )
			end
		end
		for _, id in ipairs( toClear ) do
			ulx.clearTempGroup( id, "manual_ucl_change" )
		end
	end )
end

function ulx.tempadduser( calling_ply, target_ply, group_name, minutes )
	local id = ULib.ucl.getUserRegisteredID( target_ply )
	if not id then id = target_ply:SteamID() end

	local adminName = IsValid( calling_ply ) and calling_ply:Nick() or "(Console)"
	local ok, data = ulx.setTempUserGroup( id, group_name, minutes * 60, target_ply:Nick(), adminName )
	if not ok then
		ULib.tsayError( calling_ply, "Failed to assign temporary group.", true )
		return
	end

	local timeStr = ULib.secondsToStringTime( minutes * 60 )
	ulx.fancyLogAdmin( calling_ply, "#A temporarily added #T to group #s for #s (returns to #s)", target_ply, group_name, timeStr, data.return_group )
end
local tempadduser = ulx.command( CATEGORY_NAME, "ulx tempadduser", ulx.tempadduser, "!tempadduser", false, false, true )
tempadduser:addParam{ type=ULib.cmds.PlayerArg }
tempadduser:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names_no_user, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
tempadduser:addParam{ type=ULib.cmds.NumArg, min=1, default=1440, hint="duration (e.g. 30d, 1w, 12h)", ULib.cmds.allowTimeString }
tempadduser:defaultAccess( ULib.ACCESS_SUPERADMIN )
tempadduser:help( "Temporarily add a user to a group; automatically returns them to their previous group when expired." )

function ulx.tempadduserid( calling_ply, id, group_name, minutes )
	id = normalizeID( id )
	if not checkForValidId( calling_ply, id ) then return false end

	local adminName = IsValid( calling_ply ) and calling_ply:Nick() or "(Console)"
	local existingName = ULib.ucl.users[ id ] and ULib.ucl.users[ id ].name or nil
	local ok, data = ulx.setTempUserGroup( id, group_name, minutes * 60, existingName, adminName )
	if not ok then
		ULib.tsayError( calling_ply, "Failed to assign temporary group.", true )
		return
	end

	local timeStr = ULib.secondsToStringTime( minutes * 60 )
	local display = ( data.name and data.name ~= "" and data.name ~= id ) and data.name or id
	ulx.fancyLogAdmin( calling_ply, "#A temporarily added #s to group #s for #s (returns to #s)", display, group_name, timeStr, data.return_group )
end
local tempadduserid = ulx.command( CATEGORY_NAME, "ulx tempadduserid", ulx.tempadduserid, nil, false, false, true )
tempadduserid:addParam{ type=ULib.cmds.StringArg, hint="SteamID, IP, or UniqueID" }
tempadduserid:addParam{ type=ULib.cmds.StringArg, completes=ulx.group_names_no_user, hint="group", error="invalid group \"%s\" specified", ULib.cmds.restrictToCompletes }
tempadduserid:addParam{ type=ULib.cmds.NumArg, min=1, default=1440, hint="duration (e.g. 30d, 1w, 12h)", ULib.cmds.allowTimeString }
tempadduserid:defaultAccess( ULib.ACCESS_SUPERADMIN )
tempadduserid:help( "Temporarily add a user by ID to a group; automatically returns them to their previous group when expired." )
