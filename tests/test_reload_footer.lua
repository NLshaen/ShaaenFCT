-- Test the REAL footer button click body extracted from Core.lua, so a
-- subsequent refactor cannot silently change the button into chat-only UI.
local file=assert(io.open('Core.lua','r'))
local source=file:read('*a');file:close()
local body=assert(source:match("local reloadFooterButton=button%(w,'RELOAD UI',0,0,130,32,function%(%)%s*(.-)%s*end,true%)"),
 'Missing original RELOAD UI footer button')
assert(source:find("reloadFooterButton:RegisterForClicks('LeftButtonUp')",1,true),
 'Footer button must explicitly register hardware clicks')
local events={}
_G.ReloadUI=function()events[#events+1]='reload' end
_G.ChatFrame_OpenChat=function()events[#events+1]='chat' end
local helper=assert(dofile('ReloadHelper.lua'))
local click=assert(load('return function()\n'..body..'\nend'))()
click()
assert(#events==1 and events[1]=='reload',
 'Click must invoke native ReloadUI immediately, NOT only prefill /reload in chat')
_G.ReloadUI=function()events[#events+1]='blocked';error('protected Reload') end
local accepted=pcall(click)
assert(not accepted and events[2]=='blocked' and #events==2,
 'A refused native request must not execute a second protected reload or chat UI')
print('PASS footer: actual Reload UI click uses direct native reload first')
