-- ShaaenFCT: UI reload actions and manual chat fallback.
-- WoW Forever requires a direct reload request at the START of a genuine
-- hardware button click, before a popup is hidden or any post-click work.
-- Mirrors EllesmereUI.RequestReload in EllesmereUI_Popups.lua. Event handlers
-- must not invoke RequestReload; they may offer a button or Prepare() instead.
local helper = {}

function helper:RequestReload(work)
 -- IMPORTANT: this must be the FIRST operation of the actual button click.
 -- Do not wrap in pcall, defer via a timer, or dismiss the dialog first.
 ReloadUI()
 if work then work() end
 return true
end

-- For clients blocking addon initiated reloads, the manual /reload command
-- remains available. Only the player submits it by pressing Enter in chat.

function helper:Prepare()
 if InCombatLockdown and InCombatLockdown() then
  return false, 'Leave combat, then type /reload to refresh your UI.'
 end
 -- Blizzard's chat edit box accepts prefilled commands without dispatching
 -- them. The real Enter key is required to send the slash command.
 local open = type(ChatFrame_OpenChat)=='function' and ChatFrame_OpenChat
 if not open and type(ChatFrameUtil)=='table' then
  open=type(ChatFrameUtil.OpenChat)=='function' and ChatFrameUtil.OpenChat
 end
 if open then
  local ok=pcall(open,'/reload')
  if ok then return true, 'Press ENTER in chat to run /reload.' end
 end
 return false, 'Type /reload in chat and press ENTER to apply your settings.'
end

_G.ShaaenFCTReloadHelper=helper
return helper
