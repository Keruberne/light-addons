"""Which quest places lie underground, and the mouth the walk there goes in by. Writes caves.json."""
from nav import *
from frames import LV,ER,w,rd,SP
from load import *
import json,math,collections,sys,time
lua,g=engine()
F=lua.eval(b'''function(m,x1,y1,z1,x2,y2,z2) local ok,pts,why=pcall(Polestar_NavEngine.FindSync,m,{x=x1,y=y1,z=z1},{x=x2,y=y2,z=z2},{profile="Horde"})
 if not ok or not pts then return "" end
 -- samples every 4 yd: north west height marks
 local o,buf={},{} local P=Polestar_NavEngine
 local function put(x,y,z) local n=P.SurfacesAt(m,x,y,buf) or 0 local b,f=99,0 for i=1,n do local d=math.abs(buf[i]-z) if d<b then b,f=d,buf[-i] or 0 end end
  local roof=0 for i=1,n do if buf[i]>z+6 then roof=1 end end
  o[#o+1]=("%.1f,%.1f,%.1f,%d,%d"):format(x,y,z,f,roof) end
 for i=1,#pts do local p,q=pts[i],pts[i+1] put(p.x,p.y,p.z or 0) if q then local d=((p.x-q.x)^2+(p.y-q.y)^2)^.5 local n=math.floor(d/4) for k=1,n do local t=k/(n+1) put(p.x+(q.x-p.x)*t,p.y+(q.y-p.y)*t,(p.z or 0)+((q.z or 0)-(p.z or 0))*t) end end end
 return table.concat(o,";") end''')
def walk(m,a,b):
    s=F(m,*map(float,a),*map(float,b)).decode()
    return [tuple(map(float,p.split(','))) for p in s.split(';')] if s else None
if __name__=='__main__':
    # known cases: Fargodeep-like: Palemane rock / Venture Co mine / Thistlefur Hold / inn
    for n,m,a,b in [('forge',1,(-2334,-388,-7.9),(-1981.5,442,133.6)),('Bloodhoof inn',1,(-2334,-388,-7.9),SP[('npc',6747)][0][1:]+(0,)),]:
        p=walk(m,a,b); print(n,len(p),''.join('%d'%q[3] for q in p),''.join('%d'%q[4] for q in p))
    # Venture Co. mine Mulgore, Skull Rock Durotar(era), Dustwind cave
    for n,m,a,b in [('venture mine',1,(-2334,-388,-7.9),(-1482,-1100,0)),('Skull rock',1,(1634,-4439,16),(1470,-4830,10)),('Thistlefur',1,(2322,-2520,100),(3400,-1000,150))]:
        p=walk(m,a,b); print(n,p and len(p),p and ''.join('%d'%q[3] for q in p)[-120:],p and p[-1])
    s=open(A+'Polestar_Nav/Nav/Chokepoints.lua').read()
    for c,b in re.findall(r'PolestarNavChokepoints\[(\d+)\] = \{\n(.*?)\n\}',s,re.S):
        for l in b.split('\n'):
            k=re.search(r'kind = "(\w+)", name = "([^"]*)".*?zone = "([^"]*)"',l)
            if k and k[1] in('cave','mine','crypt','barrow','tunnel','tomb') and c=='1': print(k[1],k[2],'/',k[3],re.findall(r'(?:wx|wy|z|r) = ([-\d.]+)',l)[:4])
