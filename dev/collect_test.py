from test import *
lua,g,W,ns=new('DRUID','Tauren',8)
lua.execute('''LB={1,2479.167,-3675,266.666,-3835.416}
local o=C_Map.GetWorldPosFromMapPos C_Map.GetWorldPosFromMapPos=function(m,v) if m==1412 then return 1,CreateVector2D(LB[4]+(LB[5]-LB[4])*v.y,LB[2]+(LB[3]-LB[2])*v.x) end return o(m,v) end''')
g.fire('PLAYER_LOGIN'); g.flush()
lua.execute('''A=PathlightArrow; local up=A.onOnUpdate for i=1,60 do local n,v=debug.getupvalue(up,i); if n=="dist" then D=v elseif n=="dest" then N=v end end
function F(n) for i=1,n do A.onOnUpdate(A,1/30) end end ''')
ns.db.paths=False
for q,n in [(746,1),(745,3)]: W.on[q]=True; W.lines[q]=n; W.prog[q]=lua.table()
W.x=266.666-4102.08*.533; W.y=2479.167-6154.17*.354
lua.execute('C_QuestLog.GetQuestObjectives=(function(o) return function(q) if q==746 and W.on[q] then local n=W.tools or 0 return {{text=n.."/5 Broken Tools",finished=n>=5,numFulfilled=n,numRequired=5}} end return o(q) end end)(C_QuestLog.GetQuestObjectives)')
k=next(i for i,s in ns.steps.items() if s.title=='Dwarven Digging'); ns.db.pos=k; ns.Refresh()
def see(h):
    g.fire('BAG_UPDATE_DELAYED'); g.fire('QUEST_LOG_UPDATE'); g.flush(); lua.execute('F(80)'); r=(lua.eval('N.text').split('\n')[0],lua.eval('D.text')); print(h,r); return r
assert see('no picks')[0].startswith('Collect'); 
lua.execute('for _,f in ipairs(frames) do if type(f.text)=="string" and f.text:find("Pick") then print(f.text) end end')
g.BAG[4702]=3; assert see('3 picks')[0].startswith('Collect')
g.BAG[4702]=5; r=see('5 picks'); assert r[0].startswith('Use') and 125<int(r[1].split()[0])<155
W.tools=3; g.BAG[4702]=2; assert see('3 done, 2 picks left')[0].startswith('Use')
g.BAG[4702]=1; assert see('3 done, 1 pick left')[0].startswith('Collect')
W.tools=5; W.prog[746]='all'; g.BAG[4702]=0; print(see('done'))
print('collect ok')
