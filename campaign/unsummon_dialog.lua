local items={}
local index=1

local function setArt(icon,token,art,isIcon)
  icon.setVisible(isIcon)
  token.setVisible(not isIcon)
  if isIcon then icon.setIcon(art); else token.setPrototype(art); end
end

function page(delta)
  index=math.max(1,math.min(#items,index+delta))
  local card=items[index]
  if not card then return end
  summonName.setValue(card.name)
  reason.setValue(card.reason)
  ownerName.setValue(card.owner)
  setArt(summonIcon,summonToken,card.summonArt,card.summonIcon)
  setArt(ownerIcon,ownerToken,card.ownerArt,card.ownerIcon)
  counter.setValue(index.." / "..#items)
  counter.setVisible(#items>1)
  previous.setVisible(#items>1)
  next.setVisible(#items>1)
end

function refresh()
  title.setValue("Confirm Unsummon")
  summonName.setColor("FFF4E4C4")
  reason.setColor("FFD7C8B2")
  ownerCaption.setColor("FFCCA66C")
  ownerName.setColor("FFF4E4C4")
  counter.setColor("FFDECBAD")
  items=QuickSummonUnsummon.cards()
  if #items==0 then QuickSummonUnsummon.decide(true); return end
  index=1
  notice.setColor("FFFFFFFF")
  local message=#items>1 and "This removes the entire group and clears its HP and conditions."
    or "Removing this summon clears its HP and conditions."
  notice.setValue(message.." Use /undounsummon to restore the last removal this session.")
  ignore.setText("Ignore")
  page(0)
end

function showConflict(message)
  notice.setColor("FFFFBD74")
  notice.setValue(message.." Select Restore to continue, or Unsummon to keep the current concentration.")
  ignore.setText("Restore")
end

function onClose()
  QuickSummonUnsummon.closed()
end
