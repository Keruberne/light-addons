"""Runs Polestar's walking router (GPL-3.0-or-later) offline."""
import lupa.lua51 as L, zlib, os, re, time
A='/home/claude/src/polestar/addon/'
def engine(slope=None): # slope: what a steep step costs, instead of 50 times as much; guarded places 2.6 times instead of 20
    lua=L.LuaRuntime(encoding=None,unpack_returned_tuples=True)
    g=lua.globals()
    lua.execute(b'''NS={} WANT={} C_EncodingUtil={} Enum={CompressionMethod={Zlib=1,Deflate=0,Gzip=2}}
    function wipe(t) for k in pairs(t) do t[k]=nil end return t end
    function CreateFrame() return setmetatable({},{__index=function() return function() end end}) end
    function GetTime() return os.clock() end function debugprofilestop() return os.clock()*1000 end
    bit=bit or {} function InCombatLockdown() return false end function UnitFactionGroup() return "Horde" end
    strsplit=nil tinsert=table.insert C_Timer={After=function() end}
    C_AddOns={LoadAddOn=function(n) LOADPART(n) return true end,IsAddOnLoaded=function() return true end}''')
    import base64
    g[b'PYD']=lambda s,m=None: zlib.decompress(s)
    g[b'PYB']=lambda s,*a: base64.b64decode(s)
    lua.execute(b'function C_EncodingUtil.DecompressString(s) return PYD(s) end function C_EncodingUtil.DecodeBase64(s) return PYB(s) end')
    run=lua.eval(b'function(s,n,a) local f,e=loadstring(s,n) assert(f,e) f(a,NS) end')
    def load(p,a=b'Polestar_Nav'):
        t=open(A+p,'rb').read()
        if slope and p.endswith('LocalAStar.lua'): assert t.count(b'slopeMult = 50.0'); t=t.replace(b'slopeMult = 50.0',b'slopeMult = %.1f'%slope); assert t.count(b'w = w * 20.0')==1; t=t.replace(b'w = w * 20.0',b'w = w * 2.6'); assert t.count(b'+ 100 * stepLen')==1; t=t.replace(b'+ 100 * stepLen',b'+ 1.6 * stepLen')
        run(t,b'@'+p.encode(),a)
    def part(n):
        n=n.decode()
        for f in re.findall(r'^(Nav\S+\.lua)',open(A+n+'/'+n+'.toc').read(),re.M): load(n+'/'+f,n.encode())
    g[b'LOADPART']=part
    for f in 'Nav0 Nav1 Nav2991 Nav2991_1 Nav2991_2 Chokepoints'.split(): load('Polestar_Nav/Nav/%s.lua'%f)
    for l in open(A+'Polestar_Nav/Polestar_Nav.toc'):
        l=l.strip().replace('\\','/')
        if l.endswith('.lua') and not l.startswith('#'): load('Polestar_Nav/'+l)
    return lua,g
if __name__=='__main__':
    t=time.time(); lua,g=engine(); P=g[b'Polestar_NavEngine']; print('loaded',round(time.time()-t,1),P[b'HasData'](1))
    # Crossroads -> Echo Isles style walk: Bloodhoof village to Palemane rock
    f=lua.eval(b'''function(m,x1,y1,z1,x2,y2,z2) local ok,pts,a,b,c=pcall(Polestar_NavEngine.FindSync,m,{x=x1,y=y1,z=z1},{x=x2,y=y2,z=z2},{profile="Horde"})
      if not ok then return "ERR "..tostring(pts) end if not pts then return "none "..tostring(a) end local o={} for i,p in ipairs(pts) do o[i]=("%.0f,%.0f,%.0f%s"):format(p.x,p.y,p.z or -999,p.covered and "c" or "") end return #pts..": "..table.concat(o," ").." | "..tostring(a) end''')
    t=time.time(); print(f(1,-2334.,-388.,-7.9,-1981.5,442.,133.6),round(time.time()-t,2))
