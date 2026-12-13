-- Regression: direct-first UI reload on a hardware click (EllesmereUI pattern),
-- with a separate manual /reload chat fallback for clients that prohibit it.
local actions={}
_G.ReloadUI=function()actions[#actions+1]='reload';return true end
local combat=false
_G.InCombatLockdown=function()return combat end
local lastCommand
_G.ChatFrame_OpenChat=function(cmd)lastCommand=cmd;actions[#actions+1]='chat' end
local h=assert(dofile('ReloadHelper.lua'))
assert(h:RequestReload(function()actions[#actions+1]='post-reload' end))
assert(#actions==2 and actions[1]=='reload' and actions[2]=='post-reload',
 'native reload must happen before any callback work')
-- Do not swallow a protected failure or perform another UI action first:
-- other builds can always reload by manually typing /reload instead.
_G.ReloadUI=function()actions[#actions+1]='blocked';error('protected Reload') end
local ok=pcall(function()h:RequestReload(function()actions[#actions+1]='should-not-run' end) end)
assert(not ok and actions[3]=='blocked' and #actions==3,
 'a blocked reload must not run callback work or open chat automatically')
-- Chat handoff is a separate manual fallback, used e.g. for profile loading.
actions={}
local prepared,msg=h:Prepare()
assert(prepared and msg:find('ENTER') and lastCommand=='/reload')
assert(#actions==1 and actions[1]=='chat', 'Prepare must never call ReloadUI')
_G.ChatFrame_OpenChat=nil
_G.ChatFrameUtil={OpenChat=function(cmd)lastCommand=cmd end}
lastCommand=nil
assert(h:Prepare() and lastCommand=='/reload')
_G.ChatFrameUtil=nil
local success,help=h:Prepare()
assert(not success and help:find('/reload',1,true))
_G.ChatFrame_OpenChat=function()error('unavailable chat UI') end
success,help=h:Prepare()
assert(not success and help:find('/reload',1,true))
combat=true;lastCommand=nil
success,help=h:Prepare()
assert(not success and help:find('combat') and lastCommand==nil)
print('PASS reload: native first-click order, callback ordering, protected refusal, manual chat fallback')
