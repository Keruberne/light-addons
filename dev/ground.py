"""Where one can walk: a grid of 32 yards over the world, from the ground mesh of Polestar's router. Writes Pathlight/Ground.lua.
Each cell knows the way to four of its neighbours (north, west, north-west, south-west): free, slow or none."""
import math,sys,os,pickle,time
from multiprocessing import Pool
S=32; RAW='/home/claude/cm/ground2/' if 'fastest' not in sys.argv else '/home/claude/cm/ground/' # "all" and then "all fastest": two worlds, see lua below
LUA=b'''local T,P,L=NS.Nav3DTileStore,NS.Nav3DSpatial,NS.Nav3DLocal
-- balanced: steep ground counts as slower, so that an ordinary path comes before a scramble over the rocks
local O={profile="Horde",style="balanced",indoors=false,reach=14}
local st,map,rep
function START(m) map=m st=T.State(m) if T.EnsurePart then pcall(T.EnsurePart,m,PolestarPathData[m]) end rep={} return st~=nil end
local S=32
local OFF={{0,0},{10,0},{-10,0},{0,10},{0,-10},{10,10},{10,-10},{-10,10},{-10,-10}}
local cands={} -- t.p[p]%32>=24: so steep that one slides off, no place to stand
local function all(i,j) -- the places in a cell, each on another piece of ground
  local k=i*100000+j
  local l=cands[k]
  if l==nil then
    l={} local seen={}
    for n=1,9 do
      local ok,t,p,X,Y,Z=pcall(P.SnapPoly,st,i*S+OFF[n][1],j*S+OFF[n][2],nil,O)
      if ok and t and p and t.p[p]%32<24 and math.abs(X-i*S)<=16 and math.abs(Y-j*S)<=16 and not seen[t.key*4096+p] then
        seen[t.key*4096+p]=true
        l[#l+1]={t=t,p=p,x=X,y=Y,z=Z,cell=k,id=k*10+n,tileKey=t.key,poly=p,road=t.pa[p]%8==1}
      end
    end
    cands[k]=l
  end
  return l
end
local N8={{1,0},{1,1},{0,1},{-1,1},{-1,0},{-1,-1},{0,-1},{1,-1}}
local function at(i,j) -- the one that leads to the most cells round it; a road before all else
  local k=i*100000+j
  local r=rep[k]
  if r~=nil then return r end
  r=false
  local l,best=all(i,j),-1
  if #l>0 then
    local list={}
    for n=1,8 do for _,q in ipairs(all(i+N8[n][1],j+N8[n][2])) do list[#list+1]=q end end
    for m,c in ipairs(l) do
      local ok,cost,yards=pcall(L.DijkstraTargets,st,c.t,c.p,c.x,c.y,c.z,list,O,false,95,220)
      local got,n={},0
      if ok then for _,q in ipairs(list) do if yards[q.id] and not got[q.cell] and yards[q.id]<=2*math.max(20,math.sqrt((q.x-c.x)^2+(q.y-c.y)^2)) then got[q.cell]=true n=n+1 end end end
      local v=n+(c.road and n>0 and 4 or 0)
      if v>best then best,r=v,c end
      if m==1 and n>=5 or v>=8 then break end
    end
    r.id=k
  end
  rep[k]=r
  return r
end
-- Narrow roads between cliffs: where few of the cells round it are reached, 25 places are tried, against what was chosen there.
local more={}
local function reach(c,list)
  local ok,cost,yards=pcall(L.DijkstraTargets,st,c.t,c.p,c.x,c.y,c.z,list,O,false,95,220)
  local n=0
  if ok then for _,q in ipairs(list) do local d=yards[q.id] if d and d<=2*math.max(20,math.sqrt((q.x-c.x)^2+(q.y-c.y)^2)) then n=n+1 end end end
  return n
end
local function better(s,i,j)
  if s==1 then return at(i,j) end
  local m=more[s] or {} more[s]=m
  local k=i*100000+j
  if m[k]~=nil then return m[k] end
  local r,list=better(s-1,i,j),{}
  for n=1,8 do local q=better(s-1,i+N8[n][1],j+N8[n][2]) if q then list[#list+1]=q end end
  local best=r and #list>0 and reach(r,list) or 0
  if #list>=2 and best<=2 and best<#list then
    local seen={}
    for a=-12,12,8 do for b=-12,12,8 do
      local ok,t,p,X,Y,Z=pcall(P.SnapPoly,st,i*S+a,j*S+b,nil,O)
      if ok and t and p and t.p[p]%32<24 and math.abs(X-i*S)<=17 and math.abs(Y-j*S)<=17 and not seen[t.key*4096+p] then
        seen[t.key*4096+p]=true
        local c={t=t,p=p,x=X,y=Y,z=Z,id=k,tileKey=t.key,poly=p}
        local n=reach(c,list)
        if n>best then best,r=n,c end
      end
    end end
  end
  m[k]=r
  return r
end
local function final(i,j) return better(2,i,j) end
local D={{1,0},{1,1},{0,1},{-1,1},{-1,0},{-1,-1},{0,-1},{1,-1}}
function CELL(i,j)
  local r=final(i,j)
  if not r then return nil end
  local list,near={},{}
  for n=1,8 do local q=final(i+D[n][1],j+D[n][2]) near[n]=q if q then list[#list+1]=q end end
  if #list==0 then return "" end
  local ok,cost,yards=pcall(L.DijkstraTargets,st,r.t,r.p,r.x,r.y,r.z,list,O,false,170,450)
  if not ok then return "E"..tostring(cost) end
  local o={}
  for n=1,8 do
    local q=near[n] local c=q and cost[q.id]
    if c then local d=math.max(20,math.sqrt((q.x-r.x)^2+(q.y-r.y)^2)) o[n]=("%.2f/%.2f"):format(c/d,yards[q.id]/d) else o[n]="-" end
  end
  return table.concat(o," ")
end
function TRIM(i) for _,t in ipairs{rep,cands,more[2] or {},more[3] or {}} do for k in pairs(t) do if k<(i-5)*100000-50000 then t[k]=nil end end end collectgarbage() end'''
C=None
def level(v): # 0 no way, 1 free, 2 slow: a way round something, a steep or wet or guarded one
    if v is None or v[1]>2.1 or v[0]>4.2: return 0
    return 1 if v[0]<=1.4 else 2
def block(a):
    global C
    c,i0,i1,j0,j1=a
    if C is None or C[0]!=c:
        import nav; lua,g=nav.engine(10); lua.execute(LUA if 'fastest' not in sys.argv else LUA.replace(b'"balanced"',b'"fastest"').replace(b't.p[p]%32<24',b'true')); assert g[b'START'](c); C=(c,lua,g)
    g=C[2]; o={}
    for i in range(i0,i1):
        for j in range(j0,j1):
            r=g[b'CELL'](i,j)
            if r is not None:
                r=r.decode()
                if r.startswith('E'): o.setdefault('err',r); r=''
                o[i,j]=[None if v=='-' else tuple(map(float,v.split('/'))) for v in r.split()] or [None]*8
        g[b'TRIM'](i)
    return a,o
if __name__=='__main__' and 'try' in sys.argv:
    t=time.time(); a,o=block((1,int(3000/S),int(3300/S),int(-700/S),int(300/S))); print(round(time.time()-t,1),'s',len(o),'cells',o.get('err'))
    o.pop('err',None); import collections
    f=level
    print(collections.Counter(f(v) for r in o.values() for v in r))
def jobs():
    from frames import ER,LV
    J=[]
    for c in(1,0,2991):
        cells=set()
        for m,b in list(ER.items())+[(-k,v) for k,v in LV.items()]:
            if int(b.get('c',b.get('map',-1)))!=c or b['top']-b['bottom']>15000: continue # a continent's own map
            for i in range(int(b['bottom']//(S*16)),int(b['top']//(S*16))+1):
                for j in range(int(b['right']//(S*16)),int(b['left']//(S*16))+1): cells.add((i,j))
        J+=[(c,i*16,i*16+16,j*16,j*16+16) for i,j in sorted(cells)]
    return sorted(J,key=lambda a:(a[0]!=1,math.dist((a[1]*S,a[3]*S),(3100,-200)) if a[0]==1 else 0)) # where the owner plays first
if __name__=='__main__' and 'all' in sys.argv:
    os.makedirs(RAW,exist_ok=True); J=jobs(); todo=[a for a in J if not os.path.exists(RAW+'_'.join(map(str,a)))]; print(len(J),'blocks,',len(todo),'to do',flush=True)
    with Pool(2) as p:
        for n,(a,o) in enumerate(p.imap(block,todo,chunksize=8)):
            pickle.dump(o,open(RAW+'_'.join(map(str,a)),'wb'))
            if n%100==99: print(n+1,o.get('err'),flush=True)
    print('all done',flush=True)

if __name__=='__main__' and 'lua' in sys.argv:
    import glob,collections
    def world(d):
        C=collections.defaultdict(dict)
        for f in glob.glob(d+'*'):
            a=tuple(map(int,os.path.basename(f).split('_'))); o=pickle.load(open(f,'rb')); o.pop('err',None); C[a[0]].update(o)
        return C
    C=world('/home/claude/cm/ground2/'); OLD=world('/home/claude/cm/ground/') # what only the less careful one finds (narrow passes) counts as slow
    s="-- Where one can walk, in cells of 32 yards, from the ground mesh of Polestar's router (ground.py). Copyright (C) 2026, GPL-3.0-only.\n-- Continent, then blocks of 16 x 16 cells: one sign a cell, how free the way is to the north, west, north-west and south-west.\nlocal _, ns = ...\nns.Ground = {}\n"
    for c,T in sorted(C.items()):
        def one(T,i,j,n,i2,j2):
            if (i,j) not in T or (i2,j2) not in T: return 0
            a,b=level(T[i,j][n]),level(T[i2,j2][(n+4)%8]); return min(a,b) and max(a,b)
        both=lambda i,j,n,i2,j2:one(T,i,j,n,i2,j2) or (2 if one(OLD[c],i,j,n,i2,j2) else 0)
        B=collections.defaultdict(lambda:['#']*256); n=0
        for (i,j) in set(T)|set(OLD[c]):
            v=both(i,j,0,i+1,j)+3*both(i,j,2,i,j+1)+9*both(i,j,1,i+1,j+1)+27*both(i,j,3,i-1,j+1)
            if v: B[i//16,j//16][(i%16)*16+j%16]=chr(35+v); n+=1
        rows=[]
        for (bi,bj),t in sorted(B.items()):
            t=''.join(t); rows.append('%d,%d\t%s'%(bi,bj,t))
        s+='ns.Ground[%d] = [==[\n'%c+'\n'.join(rows)+'\n]==]\n'; print(c,len(T),'cells',n,'with ways',len(rows),'blocks')
    assert s.count(']==]')==len(C); open('Pathlight/Ground.lua','w').write(s); print('bytes',len(s))
