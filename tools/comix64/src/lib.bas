' shared library: filesystem on the boot floppy, and the session block at $c000
' temporaries used here: y z y$ z$
' c64 ultimate turbo: disk routines drop to 1 mhz ($d031=0) and then restore the
' speed in tb. on other machines $d031 does not exist and the pokes do nothing.
' node table: ft() type 0=free 1=dir 2=file, fp() parent, fz() size, nm$() name
' node 0 is "/". file data lives in the disk file f<node>.
'
' $c000 magic, $c001 cwd, $c002 exit code, $c003 baud, $c004 args, $c100 shell state
'
@fsinit
dim ft(63),fp(63),fz(63),nm$(63):ft(0)=1:return
'
@dskerr
input#15,e,e$,y,z:return
'
@ldfs
poke53297,0:gosub @ldfs0:poke53297,tb:return
@ldfs0
open1,8,2,"0:fs.tab,s,r":gosub @dskerr:if e<20 then @ld1
close1:open1,8,2,"0:fs.new,s,r":gosub @dskerr:if e<20 then @ld1
close1:return
@ld1
for y=1 to 63:ft(y)=0:next
@ld2
input#1,y:if y=0 then close1:return
input#1,ft(y),fp(y),fz(y),nm$(y):goto @ld2
'
@svfs
poke53297,0:gosub @svfs0:poke53297,tb:return
@svfs0
print#15,"s0:fs.new":open1,8,2,"0:fs.new,s,w":gosub @dskerr
if e>19 then print "disk: ";e$:close1:return
for y=1 to 63
if ft(y) then print#1,y:print#1,ft(y):print#1,fp(y):print#1,fz(y):print#1,nm$(y)
next
print#1,0:close1:gosub @dskerr:if e>19 then print "disk: ";e$:return
print#15,"s0:fs.tab":print#15,"r0:fs.tab=fs.new":fd=0:return
'
' find name lf$ inside directory pd -> nd (or -1)
@child
nd=-1:for y=1 to 63
if ft(y) then if fp(y)=pd then if nm$(y)=lf$ then nd=y:y=63
next:return
'
' path p$ -> nd (node or -1), pd (parent or -1), lf$ (last name)
@resolve
nd=cd:pd=fp(cd):lf$="":z$=""
if left$(p$,1)="/" then nd=0:pd=0
if p$="~" or left$(p$,2)="~/" then p$="/home"+mid$(p$,2):nd=0:pd=0
for z=1 to len(p$)
y$=mid$(p$,z,1):if y$="/" then gosub @rseg
if y$<>"/" then z$=z$+y$
next
gosub @rseg:return
@rseg
if z$="" or z$="." then z$="":return
if nd<0 then pd=-1:z$="":return
if z$=".." then nd=fp(nd):pd=fp(nd):lf$="":z$="":return
if ft(nd)<>1 then nd=-1:pd=-1:z$="":return
pd=nd:lf$=z$:z$="":goto @child
'
' node n -> absolute path p$
@path
p$="/":if n=0 then return
p$="":y=n
@pth1
if len(p$)+len(nm$(y))<250 then p$="/"+nm$(y)+p$
y=fp(y):if y then @pth1
return
'
@dn
dn$="f"+mid$(str$(n),2):return
'
' create node: type ty, name lf$ in directory pd -> nd (-1 on failure)
@mknode
nd=-1:if lf$="" then print "bad name":return
for z=1 to len(lf$):y$=mid$(lf$,z,1)
if y$="," or y$=":" or y$=chr$(34) or y$="*" then z=999
next:if z>999 then print "bad name: ";lf$:return
for y=1 to 63
if ft(y)=0 then nd=y:y=63
next
if nd<0 then print "filesystem full":return
ft(nd)=ty:fp(nd)=pd:fz(nd)=0:nm$(nd)=lf$:fd=1:return
'
' remove node n and its data
@delnode
if ft(n)=2 and fz(n)>0 then gosub @dn:poke53297,0:print#15,"s0:"+dn$:poke53297,tb
ft(n)=0:fd=1:return
'
' read lines of file node n: gosub @ropen, then @rline while hv, then close2
@ropen
poke53297,0:gosub @ropen0:poke53297,tb:return
@ropen0
ef=0:if fz(n)=0 then ef=1:return
gosub @dn:open2,8,2,"0:"+dn$+",s,r":gosub @dskerr
if e>19 then print "disk: ";e$:ef=1
return
@rline
l$="":hv=0:if ef then return
hv=1:poke53297,0:gosub @rl1:poke53297,tb:return
@rl1
get#2,y$:z=st:if y$=chr$(13) then ef=z:return
l$=l$+y$:if z then ef=1:return
if len(l$)<250 then @rl1
return
'
' write file node n (ap=1 appends): @wopen, @wline for each l$, close3
@wopen
poke53297,0:gosub @wopen0:poke53297,tb:return
@wopen0
gosub @dn:fd=1
if ap and fz(n)>0 then open3,8,3,"0:"+dn$+",s,a":goto @wo1
print#15,"s0:"+dn$:fz(n)=0:open3,8,3,"0:"+dn$+",s,w"
@wo1
gosub @dskerr:if e>19 then print "disk: ";e$
return
@wline
poke53297,0:gosub @wline0:poke53297,tb:return
@wline0
print#3,l$;chr$(13);:fz(n)=fz(n)+len(l$)+1:return
'
@fmem
f=fre(0):if f<0 then f=f+65536
return
'
' null terminated strings in the session block, pointer sp
@sw
if s$<>"" then for z=1 to len(s$):poke sp,asc(mid$(s$,z,1)):sp=sp+1:next
poke sp,0:sp=sp+1:return
@sr
s$=""
@sr1
z=peek(sp):sp=sp+1:if z then s$=s$+chr$(z):goto @sr1
return
'
' common start and end of the application programs
@appinit
poke808,234:poke650,128:gosub @fsinit:tb=15:poke53297,0:open15,8,15:gosub @ldfs
cd=peek(49153):sp=49156:gosub @sr:ar$=s$:return
' next argument from ar$ -> a$ (separator chr$(31))
@arg
a$=""
@ar1
if ar$="" then return
y$=left$(ar$,1):ar$=mid$(ar$,2):if y$=chr$(31) then return
a$=a$+y$:goto @ar1
@appexit
if fd then gosub @svfs
poke49154,rc:poke53297,0:close2:close3:close15:poke198,0
print "loading highway...":load"highway",8
