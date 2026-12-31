from test import *
lua,g,W,ns=start('DRUID','Tauren',8)
lua.execute('''OUT={} 
for id,G in pairs(NS.G) do if G.cat=="Leveling" then for i,s in ipairs(NS.Parse(id)) do if not s.flags:find("L",1,true) then for j=1,#s do local o=s[j]
 if o.k=="O" then local w=NS.Points(o) local n=w and #w/2 or 0 local m=0
 for a=1,n*2,2 do for b=a+2,n*2,2 do m=math.max(m,((w[a]-w[b])^2+(w[a+1]-w[b+1])^2)^.5) end end
 OUT[#OUT+1]={id,s.title,o.text,n,m} end end end end end end''')
r=[tuple(x.values()) for x in g.OUT.values()]
print(len(r)); 
for t in(400,500,600,800,1000): print(t,sum(x[3]>=5 and x[4]>=t for x in r))
for x in sorted(r):
    if x[3]>=5 and x[4]>=600 and x[0][:10] in('horde/taur','horde/02-t','horde/04-t'): print(x[0][6:],'|',x[1][:40],'|',x[2][:60],x[3],int(x[4]))
print('-----')
lua.execute('''OUT={}
for id,G in pairs(NS.G) do if G.cat=="Leveling" then for i,s in ipairs(NS.Parse(id)) do if not s.flags:find("L",1,true) then for j=1,#s do local o=s[j]
 if o.k=="O" then local w=NS.Points(o) local n=w and #w/2 or 0
 if n>=5 then local m,nn=0,{} for a=1,n*2,2 do local z for b=1,n*2,2 do if a~=b then local d=((w[a]-w[b])^2+(w[a+1]-w[b+1])^2)^.5 m=math.max(m,d) z=math.min(z or d,d) end end nn[#nn+1]=z end table.sort(nn)
 if m>=600 then OUT[#OUT+1]={id,s.title,o.text,m,nn[math.ceil(#nn/2)]} end end end end end end end end''')
r=[tuple(x.values()) for x in g.OUT.values()]
for x in sorted(r,key=lambda x:-x[4]): print(int(x[4]),int(x[3]),x[0][6:26],'|',x[1][:32],'|',x[2][:55])
