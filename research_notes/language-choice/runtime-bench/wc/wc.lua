local f = assert(io.open(arg[1], "rb"))
local text = f:read("a"):lower()
f:close()
local counts, total, distinct = {}, 0, 0
for w in text:gmatch("%S+") do
  local c = counts[w]
  if c then counts[w] = c + 1 else counts[w] = 1; distinct = distinct + 1 end
  total = total + 1
end
local bw, bn = "", -1
for w, n in pairs(counts) do if n > bn or (n == bn and w < bw) then bw, bn = w, n end end
print(string.format("%d %d %s %d", total, distinct, bw, bn))
