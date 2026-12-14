--[[
	Format — Chess VS Checkers!
	რიცხვებისა და დროის ფორმატირება.
]]

local Format = {}

-- 1234567 → "1,234,567"
function Format.Commas(n: number): string
	local s = tostring(math.floor(n))
	local neg = string.sub(s, 1, 1) == "-"
	if neg then
		s = string.sub(s, 2)
	end
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	if string.sub(out, 1, 1) == "," then
		out = string.sub(out, 2)
	end
	return (if neg then "-" else "") .. out
end

-- 1500 → "1.5K", 2300000 → "2.3M"
function Format.Short(n: number): string
	local abs = math.abs(n)
	if abs >= 1e6 then
		return (string.gsub(string.format("%.1fM", n / 1e6), "%.0M", "M"))
	elseif abs >= 1e3 then
		return (string.gsub(string.format("%.1fK", n / 1e3), "%.0K", "K"))
	end
	return tostring(math.floor(n))
end

-- 75 → "1:15"
function Format.Time(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return Format
