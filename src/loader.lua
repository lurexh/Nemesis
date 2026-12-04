--[[
	Nemesis Loader - Fully Self-Contained
	Single HttpGet, zero file system dependencies, full console logging
]]

print('[Nemesis] Starting load...')

local function safeHttpGet(url)
	print('[Nemesis] HttpGet: ' .. tostring(url))
	local suc, res = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not suc then
		warn('[Nemesis] HttpGet failed: ' .. tostring(res))
		return nil
	end
	if res:sub(1, 1) == '<' then
		warn('[Nemesis] HttpGet returned HTML (blocked?)')
		return nil
	end
	print('[Nemesis] HttpGet success, ' .. tostring(#res) .. ' bytes')
	return res
end

print('[Nemesis] Fetching main script...')
local mainSource = safeHttpGet('https://raw.githubusercontent.com/lurexh/Nemesis/main/src/guis/new.lua')

if not mainSource then
	warn('[Nemesis] CRITICAL: Could not fetch main script!')
	print('[Nemesis] Trying fallback URL...')
	mainSource = safeHttpGet('https://raw.githubusercontent.com/lurexh/Nemesis/main/src/loader.lua')
	if not mainSource then
		error('[Nemesis] All fetch attempts failed')
	end
end

print('[Nemesis] Compiling main script...')
local suc, func = pcall(function()
	return loadstring(mainSource, 'nemesis_gui')
end)

if not suc then
	warn('[Nemesis] Compilation failed: ' .. tostring(func))
	error('[Nemesis] Could not compile script')
end

print('[Nemesis] Executing main script...')
local suc2, result = pcall(function()
	return func()
end)

if not suc2 then
	warn('[Nemesis] Execution failed: ' .. tostring(result))
	error('[Nemesis] Script execution error')
end

print('[Nemesis] Loaded successfully!')
shared.nemesis = result
return result