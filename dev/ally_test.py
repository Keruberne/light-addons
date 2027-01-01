# an ingredient that only recipes of the Alliance ask for: no use to the Horde
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({1081:('Crisp Spider Meat','',7,5,0,''),5467:('Kodo Meat','',7,5,0,'')})
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',)); g.ITEMS[1081].price=50; g.ITEMS[5467].price=5
lua.execute('function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function(l) return l==185 and {rank=71,maxRank=150} or nil end}')
def k(i,n=11): v=ns.Keep(g.LK(i),n,False,False); t=strip(v.text); print(v.act,'|',t); return v.act,t
a=k(1081); assert a[0]=='go' and a[1].startswith('Only for Redridge Goulash, a recipe of the Alliance. Vendor pays 5s 50c')
b=k(5467); assert b[0]=='keep' and 'Roasted Kodo Meat' in b[1]
# and not sent to another character who cooks, whether this one cooks or not
lua.execute('ASKED={} NS.ForOther=function(l,kind,sub,min,lines) for _,x in ipairs(lines or {}) do if x==185 then return "X","X has Cooking" end end end'); assert k(1081)[0]=='go' and k(5467)[0]=='keep'
lua.execute('OLD=C_SkillInfo C_SkillInfo={GetSkillLineInfoByID=function() return nil end}'); a=k(1081); assert a[0]=='go' and 'Send' not in a[1],a; assert k(5467)[0]=='send'; lua.execute('C_SkillInfo=OLD')
ns.db.uses=lua.table_from({'Cooking':lua.table_from({1081:lua.table_from(['Redridge Goulash'])})}); assert k(1081)[0]=='keep' # learned after all
ns.db.uses=None; lua.execute('function UnitFactionGroup() return "Alliance" end'); assert k(1081)[0]=='keep'
print('ally ok')
