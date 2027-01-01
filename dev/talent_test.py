import lupa.lua51 as L, re, json
from test import MOCK
from live import live
def tree(cls):
    """The live tree: numbers of its own for what is new."""
    t,T=live(cls); ids={n:v['node'] or 700000+i for i,(n,v) in enumerate(T.items())}
    N={ids[n]:dict(max=v['max'],spell=v['spell'] or 900000+ids[n],col=v['tree'],row=v['row'],name=n,pre=[ids[p] for p in v['pre']]) for n,v in T.items()}
    return t,N,None,None,None
LEG={1188:[('Thrill of Adventure',5),('Well Rested',5),('Talented',5),('Field Guide',3),('Field Medicine',2),('High Alert',2),('Frequent Flier',1)],
 1187:[('Bountiful Harvest',5),('Working Overtime',5),('Bartering',2),('Performance Bonus',3),('Master Chef',5),('Luremaster',2),('Dedicated Study',1)],
 1189:[('Reinforce',5),('Gourmand',3),('The Quick and the Dead',2),('For Great Honor',5),('Diplomat',5),('Permanence',2),('Reagent Economy',1)]}
# points needed in the tree, and a talent needed at a rank
NEED={'Talented':(5,('Well Rested',5)),'Field Guide':(5,None),'Field Medicine':(5,None),'High Alert':(5,None),'Frequent Flier':(10,('Field Guide',3)),'Bartering':(5,None),'Performance Bonus':(5,('Bountiful Harvest',5)),
 'Master Chef':(5,None),'Luremaster':(5,None),'Dedicated Study':(10,('Bartering',2)),'For Great Honor':(5,None),'Diplomat':(5,None),'Permanence':(5,('Gourmand',3)),'Reagent Economy':(10,('The Quick and the Dead',2))}
def new(cls,level=14,db=None,legacy=True,traits=True,shift=0):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals(); g.W['class']=cls; g.W['level']=level
    t,N,G,E,M=tree(cls)
    lua.execute('''ND={} R={} FREE=0 LFREE=0 LN={} TR={} CFG={} FIGHT=false SND=0
    function InCombatLockdown() return FIGHT end function PlaySound() SND=SND+1 end
    C_Spell={GetSpellName=function(s) for id,n in pairs(ND) do if n.spell==s then return n.name end end end}
    function CAN(id) local n=ND[id] if n.tree~=TREE then return LFREE>0 and (NOLEG or LCAN(id)) end
      if FREE<1 or (R[id] or 0)>=n.max then return false end local s=0 for i,m in pairs(ND) do if m.tree==TREE and m.col==n.col then s=s+(R[i] or 0) end end
      if s<5*(n.row-1) then return false end if #n.pre==0 then return true end for _,p in ipairs(n.pre) do if (R[p] or 0)>=ND[p].max then return true end end return false end
    function LCAN() return true end''')
    import json
    g.COLS=lua.table_from(json.load(open('/home/claude/src/polestar/talents/forever/%s.json'%cls.lower(),encoding='utf8'))['order'])
    if traits: lua.execute('''C_ClassTalents={GetActiveConfigID=function() return 9 end}
    C_Traits={GetConfigInfo=function(c) return {treeIDs={TREE}} end,GetConfigIDByTreeID=function(t) return CFG[t] end,
     GetTreeNodes=function(t) local o={} for id,n in pairs(ND) do if n.tree==t then o[#o+1]=id end end table.sort(o) return o end,
     GetNodeInfo=function(c,id) local n=ND[id] return {ID=id,currentRank=R[id] or 0,activeRank=R[id] or 0,maxRanks=n.max,entryIDs={id},groupIDs={1,n.col and 100+n.col or nil},canPurchaseRank=CAN(id)} end,
     GetGroupDisplayInfoByTreeID=function(t) local o={} for i=1,3 do o[i]={groupID=100+i,displayName=COLS[i]} end return o end,
     GetEntryInfo=function(c,e) return {definitionID=e} end,GetDefinitionInfo=function(d) return {spellID=ND[d].spell,overrideName=ND[d].tree>1180 and ND[d].name or nil} end,
     GetTreeCurrencyInfo=function(c,t) return {{traitCurrencyID=1,quantity=t==TREE and FREE or LFREE}} end}''')
    g.TREE=t
    for i,n in N.items(): g.ND[i+shift]=lua.table_from(dict(n,tree=t,pre=lua.table_from([x+shift for x in n['pre']]),legacy=False))
    k=500000; ids={}
    if legacy:
        for tr,l in LEG.items():
            g.CFG[tr]=tr*10
            for name,mx in l: k+=1; ids[name]=k; g.ND[k]=lua.table_from(dict(name=name,max=mx,spell=k,tree=tr))
    lua.execute('NS={}')
    for f in('Menu','Builds','Core','Spells','Train','UI'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Talentlight",NS) end')(open('Talentlight/%s.lua'%f,encoding='utf8').read(),f)
    if db: g.TalentlightDB=lua.table_from(db)
    g.fire('PLAYER_LOGIN'); g.flush(); return lua,g,g.NS,(N,G,E,M),ids
if __name__=='__main__':
    body=lambda lua: re.sub(r'\|c........|\|r','',lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(TalentlightWindow and NS.Toggle or NS.Toggle,i) end for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="remind" then for j=1,60 do local m,b=debug.getupvalue(v,j) if m=="body" then return b.text end end end end end)()') or '')
    # every build of every class, one point at a time, as the game's own rules allow
    for cls in('DRUID','HUNTER','MAGE','PALADIN','PRIEST','ROGUE','SHAMAN','WARLOCK','WARRIOR'):
        keys=re.findall(r'^B\t(\w+)\t',open('Talentlight/Builds.lua',encoding='utf8').read().split('B.%s ='%cls)[1].split(']==]')[0],re.M); assert len(keys)==(5 if cls=='DRUID' else 3)
        for key in keys:
            lua,g,ns,(N,G,E,M),ids=new(cls,60,{'build':key})
            for p in range(51):
                g.FREE=1; ns.Refresh(); T=ns.talents; assert T.lost==0 and T.outside==0,(cls,key,T.lost,T.outside)
                assert len(T.take)==1; e=T.take[1]; n=e.row.node; have=g.R[n] or 0
                assert e['to']==have+1<=N[n]['max'],(cls,key,p,e.row.name)
                assert g.CAN(n),(cls,key,p,N[n]['name'])
                g.R[n]=have+1
            g.FREE=1; ns.Refresh(); assert 'complete' in body(lua) and not ns.talents.next
        print(cls,keys,'51 points each ok')
    for plan in('level','craft','gather','dungeon'):
        lua,g,ns,_,ids=new('DRUID',30,{'legacyPlan':plan}); tot=0; names={v:k for k,v in ids.items()}; tr={n:t for t,l in LEG.items() for n,_ in l}; order=[]
        while tot<17:
            g.LFREE=1; ns.Refresh(); s=ns.legacy
            if len(s.take)==0: break
            n=s.take[1].row.node; nm=names[n]
            if nm in NEED:
                need,pre=NEED[nm]; assert sum((g.R[ids[x]] or 0) for x,_ in LEG[tr[nm]])>=need,nm
                assert not pre or (g.R[ids[pre[0]]] or 0)>=pre[1],nm
            g.R[n]=(g.R[n] or 0)+1; tot+=1; order.append(nm) if nm not in order else 0
        print('legacy',plan,tot,order); assert tot==16
    # the druid at 14 with nothing spent, then in feral, then changed his mind
    lua,g,ns,(N,*_),ids=new('DRUID',14); assert not g.TalentlightFrame.shown
    g.FREE=5; g.LFREE=2; g.fire('PLAYER_LEVEL_UP'); g.flush(); print('---\n'+body(lua)); assert g.TalentlightFrame.shown and 'Ferocity 5/5' in body(lua) and 'Thrill of Adventure 2/5' in body(lua)
    nid=lambda nm:next(i for i,n in N.items() if n['name']==nm)
    g.R[nid('Starlight Wrath')]=3; g.FREE=2; g.LFREE=0; ns.Refresh(); print('---\n'+body(lua)); assert ns.talents.build.key=='balance' and ns.talents.auto
    ns.db.build='feral'; ns.Refresh(); assert ns.talents.outside==3 and 'Ferocity 2/5' in body(lua)
    ns.db.build=None; g.R[nid('Starlight Wrath')]=None
    # a druid: five points in Furor, one to spend
    g.R[nid('Furor')]=5; g.FREE=1; g.LFREE=1; ns.Refresh(); print('--- a druid\n'+body(lua)); T=ns.talents
    assert T.build.key=='feral' and T.lost==0 and 'Ferocity 1/5' in body(lua)
    # at 20 with Furor 5 and Ferocity 5: as a bear, and the plan known by its points
    g.R[nid('Ferocity')]=5; g.FREE=5; ns.Refresh(); assert ns.talents.build.key=='feral'
    ns.db.build='bear'; ns.Refresh(); print('--- as a bear\n'+body(lua)); assert 'Feral Swiftness 2/2' in body(lua) and 'Feral Instinct 3/3' in body(lua) and 'Feral: bear tank' in body(lua)
    ns.db.build='both'; ns.Refresh(); print('--- as both\n'+body(lua)); assert 'Feral: bear and cat' in body(lua) and 'Savage Fury 2/2' in body(lua) and 'Thick Hide' not in body(lua); ns.db.build='bear'; ns.Refresh()
    # his points at 24: the third row is open through Furor, so Savage Fury comes before Thick Hide
    ns.db.build='both'; keep={k:g.R[nid(k)] for k in('Ferocity','Furor','Feral Swiftness','Feral Instinct')}; free=g.FREE
    for k,v in(('Ferocity',5),('Furor',5),('Feral Swiftness',2),('Feral Instinct',2)): g.R[nid(k)]=v
    g.FREE=1; ns.Refresh(); assert ns.talents.take[1].row.name=='Savage Fury',ns.talents.take[1].row.name
    seq=[]; lv=24; was={}
    for p in range(37):
        g.FREE=1; ns.Refresh()
        if not len(ns.talents.take): break
        e=ns.talents.take[1]; n=e.row.node; assert g.CAN(n),e.row.name; was.setdefault(n,g.R[n]); g.R[n]=(g.R[n] or 0)+1
        if not seq or seq[-1][0]!=e.row.name: seq.append([e.row.name,0])
        seq[-1][1]+=1
    print('bear and cat from 24:',', '.join('%s +%d'%tuple(x) for x in seq)); assert [x[0] for x in seq][:3]==['Savage Fury','Sharpened Claws','Feral Charge'] and any(x[0]=='Thick Hide' for x in seq)
    for n,v in was.items(): g.R[n]=v
    for k,v in keep.items(): g.R[nid(k)]=v
    g.FREE=free; ns.db.build='bear'; ns.Refresh()
    X=ns.talents.extra; print([(e.name,e.n,e.more) for e in X.values()]); assert len(X)==1 and (X[1].name,X[1].n,X[1].more)==('Furor',2,True) and ns.talents.outside==2
    lua.execute('OLD=nil') ; ns.Toggle(); tx=lua.eval('function() local seen,o={},{} local function go(f,d) if d>4 or seen[f] then return end seen[f]=true for i=1,60 do local n,v=debug.getupvalue(f,i) if not n then break end if n=="left" and type(v)=="table" and type(v.text)=="string" then o[1]=v.text elseif type(v)=="function" then go(v,d+1) end end end go(NS.Toggle,1) return o[1] end')(); print('window:',tx[-130:]); assert '2 extra in Furor. That is fine' in tx; ns.Toggle()
    ns.db.build=None; g.R[nid('Feral Swiftness')]=2; g.R[nid('Feral Instinct')]=3; g.R[nid('Savage Fury')]=2; g.R[nid('Thick Hide')]=3; ns.Refresh(); assert ns.talents.build.key=='bear' and ns.talents.auto; g.R[nid('Thick Hide')]=None
    g.R[nid('Feral Instinct')]=None; g.R[nid('Savage Fury')]=2; g.R[nid('Sharpened Claws')]=1; ns.Refresh(); assert ns.talents.build.key=='feral'
    for n in('Ferocity','Feral Swiftness','Savage Fury','Sharpened Claws'): g.R[nid(n)]=None
    g.FREE=1; ns.Refresh()
    seq=[]
    for p in range(46):
        ns.Refresh(); T=ns.talents; e=T.take[1]; n=e.row.node; assert g.CAN(n),e.row.name; g.R[n]=(g.R[n] or 0)+1
        if not seq or seq[-1][0]!=e.row.name: seq.append([e.row.name,0])
        seq[-1][1]+=1
    print('his way to 60:',', '.join('%s +%d'%tuple(x) for x in seq)); assert ns.talents.lost==0
    for i in list(g.R): g.R[i]=None
    # points elsewhere: the game says no to the plan's next one
    for a,b in(('Ferocity',5),('Furor',3),('Feral Swiftness',2),('Savage Fury',2),('Sharpened Claws',2),('Shredding Attacks',1),('Predatory Discipline',1),('Predatory Strikes',3)): g.R[nid(a)]=b
    g.LFREE=0; g.FREE=3; ns.Refresh(); print('---\n'+body(lua)); assert 'Blood Frenzy 2/2, Leader of the Pack 1/1' in body(lua)
    lua.execute('OLD=CAN BAD="Blood Frenzy" function CAN(id) return ND[id].name~=BAD and OLD(id) end'); ns.Refresh(); assert ns.talents.take[1].row.name!='Blood Frenzy' and g.OLD(ns.talents.take[1].row.node); print('refused, so:',ns.talents.take[1].row.name)
    lua.execute('CAN=function(id) return ND[id].name=="Thick Hide" end'); ns.Refresh(); assert 'is not open yet' in body(lua); lua.execute('CAN=OLD')
    # closing it, a new point, combat, turning it off
    lua.execute('for _,f in ipairs(frames) do if f.onOnClick and not f.text then X=X or f end end X.onOnClick(X)'); assert not g.TalentlightFrame.shown
    ns.Refresh(); assert not g.TalentlightFrame.shown; g.FREE=5; ns.Refresh(); assert g.TalentlightFrame.shown
    g.FIGHT=True; g.fire('PLAYER_REGEN_DISABLED'); assert not g.TalentlightFrame.shown; ns.Refresh(); assert not g.TalentlightFrame.shown
    g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); g.flush(); assert g.TalentlightFrame.shown
    # the way to the game's talent window: its own button is pressed, never by us, and nothing is touched in a fight
    lua.execute('TalentMicroButton={}'); g.FREE=5; ns.Refresh(); o=g.TalentlightOpen; print('open',o.shown); assert o.shown
    lua.execute('HID=0 local h=TalentlightFrame.Hide TalentlightFrame.Hide=function(s) if FIGHT then HID=HID+1 end return h(s) end'); g.FIGHT=True; ns.Refresh(); ns.Place(); assert g.HID==0; g.FIGHT=False
    lua.execute('TalentMicroButton=nil'); ns.Refresh(); assert not o.shown
    ns.db.talents=False; ns.Refresh(); assert not g.TalentlightFrame.shown; ns.db.talents=True
    g.FREE=0; ns.Refresh(); assert not g.TalentlightFrame.shown
    # marks in the talent window
    lua.execute('''BT={} for id,n in pairs(ND) do local b=CreateFrame("Button") b.GetNodeID=function() return id end b.GetFrameLevel=function() return 1 end BT[id]=b end
     TF=CreateFrame("Frame") TF.GetConfigID=function() return 9 end TF.IsInspecting=function() return INS end TF.EnumerateAllTalentButtons=function() local l={} for _,b in pairs(BT) do l[b]=true end return pairs(l) end PlayerSpellsFrame=CreateFrame("Frame") PlayerSpellsFrame.TalentsFrame=TF PlayerSpellsFrame.HookScript=function(s,e,f) s["h"..e]=f end
     function RINGS() local o={} for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="mark" then for j=1,60 do local m,t=debug.getupvalue(v,j) if m=="marks" then for b,r in pairs(t) do if r.shown then o[#o+1]=ND[b:GetNodeID()].name end end end end end end table.sort(o) return table.concat(o,",") end''')
    g.FREE=2; ns.Refresh(); print('marked:',g.RINGS()); assert g.RINGS()=='Blood Frenzy,Leader of the Pack' and not g.TalentlightFrame.shown
    lua.execute('function EYE(k) for _,f in ipairs(frames) do if rawget(f,"onOnShow") and rawget(f,"onOnHide") then f[k](f) end end end PlayerSpellsFrame:Hide() EYE("onOnHide")'); g.flush(); assert g.TalentlightFrame.shown; lua.execute('PlayerSpellsFrame:Show() EYE("onOnShow")'); g.flush(); assert not g.TalentlightFrame.shown
    g.INS=True; ns.Refresh(); assert g.RINGS()==''; g.INS=False; ns.db.marks=False; ns.Refresh(); assert g.RINGS()==''; ns.db.marks=True
    # the plan on top of the game's talent window
    lua.execute('PlayerSpellsFrame.GetEffectiveScale=function() return 1 end PlayerSpellsFrame.GetTop=function() return 900 end UIParent.GetEffectiveScale=function() return 1 end UIParent.GetHeight=function() return 1080 end'); ns.db.build='both'; ns.Refresh(); B=g.TalentlightBanner; clean=lambda t: re.sub(r'\|c........|\|r','',t)
    print(clean(B.name.text),'|',clean(B.next.text)); assert B.shown and clean(B.name.text)=='Plan: Feral: bear and cat' and clean(B.next.text).startswith('Take now: ')
    f0=g.FREE; g.FREE=0; ns.Refresh(); print(clean(B.next.text)); assert clean(B.next.text).startswith('Next point: '); g.FREE=f0
    g.INS=True; ns.Refresh(); assert not B.shown; g.INS=False; ns.Refresh(); assert B.shown
    b=B.change; b.onOnClick(b); assert ns.db.build!='both' and clean(B.name.text)!='Plan: Feral: bear and cat'
    lua.execute('EYE("onOnHide")'); assert not B.shown; ns.db.banner=False; ns.Refresh(); assert not B.shown; ns.db.banner=True; ns.db.build=None; ns.Refresh()
    # the window
    g.SlashCmdList.TALENTLIGHT(); 
    W=lambda k: lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="fill" then for j=1,60 do local m,t=debug.getupvalue(v,j) if m=="%s" then return t end end end end end)()'%k)
    print('---',W('build').text,'|',W('goal').text); print(re.sub(r'\|c........|\|r','',W('left').text)); print('--\n'+re.sub(r'\|c........|\|r','',W('right').text))
    seen=[]
    for i in range(6): b=W('build'); seen.append(b.text); b.onOnClick(b)
    print(seen); assert seen==['Auto: Feral: cat','Feral: cat','Feral: bear tank','Feral: bear and cat','Balance','Restoration'] and W('build').text=='Auto: Feral: cat'
    seen=[]
    for i in range(5): b=W('goal'); seen.append(b.text); b.onOnClick(b)
    print(seen); assert W('goal').text=='Auto: Levelling'
    # the game moved every talent to another number; no traits at all; no Legacy yet
    lua,g,ns,_,_=new('WARLOCK',21,shift=7000); g.FREE=1; ns.Refresh(); assert ns.talents.lost==0 and 'Improved Corruption 1/5' in body(lua)
    lua,g,ns,_,_=new('SHAMAN',21,legacy=False); g.FREE=0; g.SlashCmdList.TALENTLIGHT(); assert ns.legacy.live is False and not g.TalentlightFrame.shown
    lua,g,ns,_,_=new('MAGE',21,traits=False); g.SlashCmdList.TALENTLIGHT(); assert not g.TalentlightFrame.shown
    lua,g,ns,_,_=new('DRUID',60); assert ns.legacy.plan.key=='dungeon'
    lua.execute('collectgarbage() collectgarbage() local a=collectgarbage("count") print(a) local t=os.clock() for i=1,200 do NS.Refresh() end TM=(os.clock()-t)/200*1000'); print('memory with the pretend game %s KB, a look %.2f ms'%(g.SAY[len(g.SAY)],g.TM))
    v=re.search(r'Version: (\S+)',open('Talentlight/Talentlight.toc').read())[1]; assert ns.VERSION==v and v in open('Talentlight/README.txt').read()
    print('talent ok')
