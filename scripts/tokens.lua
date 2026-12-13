local folder = "tokens/QuickSummon/"
local module = "@Quick Summon Tokens"

function resolve(filename)
  local token = folder .. filename
  if Interface.isToken(token) then return token end
  token = token .. module
  if Interface.isToken(token) then return token end
end

function setDefender(node)
  local token = resolve("Steel_Defender.png")
  if not token and not Interface.isToken(DB.getValue(node, "token", "")) then
    local picture = DB.getValue(node, "picture", "")
    if Interface.isToken(picture) then token = picture end
  end
  if token then DB.setValue(node, "token", "token", token) end
end

local function repairLegacyArt(node)
  for _, field in ipairs({"token", "picture"}) do
    local asset = DB.getValue(node, field, "")
    local filename = asset:match("^tokens/QuickSummon/([^/@]+%.png)$")
    if filename and not Interface.isToken(asset) then
      local token = resolve(filename)
      if token then DB.setValue(node, field, "token", token) end
    end
  end
end

function repairLegacySummon(node)
  repairLegacyArt(node)
  local record = DB.findNode(DB.getValue(node, "qs_record", ""))
  if record then repairLegacyArt(record) end
end
