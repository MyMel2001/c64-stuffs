' tinyjs - compiles a small javascript subset to stack code, then runs it
' usage: tinyjs [file.js] | tinyjs -e "code" | tinyjs (repl)
goto @main
'
' ---------------- virtual machine ----------------
@vm
if er then return
o=co%(ip):a=ca%(ip):ip=ip+1:if peek(198) then if peek(631)=3 then poke198,0:m$="break":goto @fail
if o>20 then on o-20 goto @o21,@o22,@o23,@o24,@o25,@o26,@o27,@o28:goto @vm
if o>10 then on o-10 goto @o11,@o12,@o13,@o14,@o15,@o16,@o17,@o18,@o19,@o20
on o goto @o1,@o2,@o3,@o4,@o5,@o6,@o7,@o8,@o9,@o10
goto @vm
' push pt,pn,ps$,pr
@pu
if vs>59 then m$="stack overflow":goto @fail
kt%(vs)=pt:kn(vs)=pn:ks$(vs)=ps$:kr%(vs)=pr:vs=vs+1:return
' push stack slot j again
@pc
pt=kt%(j):pn=kn(j):ps$=ks$(j):pr=kr%(j):goto @pu
@o1
pt=3:pn=kv(a):ps$="":gosub @pu:goto @vm
@o2
pt=4:pn=0:ps$=k$(a):gosub @pu:goto @vm
@o3
pt=2:pn=a-2:ps$="":if a<2 then pt=a:pn=0
gosub @pu:goto @vm
@o4
gosub @find:if i<0 then m$=k$(a)+" is not defined":goto @fail
pt=xt%(i):pn=xn(i):ps$=xs$(i):pr=xr%(i):gosub @pu:goto @vm
@o5
gosub @find:if i>=0 then @st
if dp>0 then m$=k$(a)+" is not defined":goto @fail
gosub @decl:i=vc-1
@st
j=vs-1:xt%(i)=kt%(j):xn(i)=kn(j):xs$(i)=ks$(j):xr%(i)=kr%(j):goto @vm
@o6
vs=vs-1:for i=fb to vc-1
if i<vc then if xi%(i)=a then j9=i:i=999
next:if i<999 then gosub @decl:j9=vc-1
i=j9:j=vs:xt%(i)=kt%(j):xn(i)=kn(j):xs$(i)=ks$(j):xr%(i)=kr%(j):goto @vm
@o7
vs=vs-1:goto @vm
@o8
if a=12 or a=13 then @vm
vs=vs-1:j=vs-1:t1=kt%(j):t2=kt%(vs)
if a=1 then if t1<4 and t2<4 then kt%(j)=3:kn(j)=kn(j)+kn(vs):goto @vm
if a=1 then vt=t1:vn=kn(j):vs$=ks$(j):vr=kr%(j):gosub @tos:c1$=o$
if a=1 then vt=t2:vn=kn(vs):vs$=ks$(vs):vr=kr%(vs):gosub @tos
if a=1 then kt%(j)=4:ks$(j)=left$(c1$,255-len(o$))+o$:goto @vm
if a=6 or a=7 or a>13 then @cmpeq
kt%(j)=3
if a=2 then kn(j)=kn(j)-kn(vs):goto @vm
if a=3 then kn(j)=kn(j)*kn(vs):goto @vm
if a>5 then @cmprel
if kn(vs)=0 then m$="divide by zero":goto @fail
if a=4 then kn(j)=kn(j)/kn(vs):goto @vm
kn(j)=kn(j)-int(kn(j)/kn(vs))*kn(vs):goto @vm
@cmprel
kt%(j)=2:if t1=4 and t2=4 then @cmpstr
x=kn(j):y=kn(vs)
if a=8 then kn(j)=-(x<y)
if a=9 then kn(j)=-(x>y)
if a=10 then kn(j)=-(x<=y)
if a=11 then kn(j)=-(x>=y)
goto @vm
@cmpstr
x$=ks$(j):y$=ks$(vs)
if a=8 then kn(j)=-(x$<y$)
if a=9 then kn(j)=-(x$>y$)
if a=10 then kn(j)=-(x$<=y$)
if a=11 then kn(j)=-(x$>=y$)
goto @vm
@cmpeq
x=0:if t1=4 and t2=4 then x=-(ks$(j)=ks$(vs)):goto @ce2
if t1=t2 then x=-(kn(j)=kn(vs)):goto @ce2
if a<14 then if t1<2 and t2<2 then x=1
if a<14 then if t1=4 and (t2=3 or t2=2) then x=-(val(ks$(j))=kn(vs))
if a<14 then if t2=4 and (t1=3 or t1=2) then x=-(val(ks$(vs))=kn(j))
@ce2
if a=7 or a=15 then x=1-x
kt%(j)=2:kn(j)=x:goto @vm
@o9
j=vs-1:gosub @truth:kt%(j)=2:kn(j)=1-x:goto @vm
@o10
j=vs-1:kt%(j)=3:kn(j)=-kn(j):goto @vm
@o11
ip=a:goto @vm
@o12
vs=vs-1:j=vs:gosub @truth:if x=0 then ip=a
goto @vm
@o13
j=vs-1:gosub @truth:if x=0 then ip=a:goto @vm
vs=vs-1:goto @vm
@o14
j=vs-1:gosub @truth:if x=1 then ip=a:goto @vm
vs=vs-1:goto @vm
' call with a arguments
@o15
j=vs-a-1:if kt%(j)=7 then @builtin
if kt%(j)<>6 then m$="not a function":goto @fail
if dp>29 then m$="recursion too deep":goto @fail
rt(dp)=ip:rv(dp)=vc:rb(dp)=fb:rm%(dp)=0:dp=dp+1:fb=vc
en=kn(j):np=ca%(en):ar=a:bz=j+1
if np>0 then for q=0 to np-1:gosub @param:next
vs=vs-ar-1:ip=en+1+np:goto @vm
@param
a=ca%(en+1+q):gosub @decl:i=vc-1:if q>=ar then return
j=bz+q:xt%(i)=kt%(j):xn(i)=kn(j):xs$(i)=ks$(j):xr%(i)=kr%(j):return
@o16
dp=dp-1:ip=rt(dp):vc=rv(dp):fb=rb(dp):if rm%(dp)=0 then @vm
m=rm%(dp)-1:vs=vs-1:ob=mo%(m):u$="exports":gosub @hfind
pt=0:pn=0:ps$="":pr=0:if i>=0 then pt=ht%(i):pn=hn(i):ps$=hs$(i):pr=hr%(i)
mt%(m)=pt:mv(m)=pn:mf%(m)=2:gosub @pu:goto @vm
' ---- property read: obj key
@o17
vs=vs-2:j=vs:t=kt%(j):u$=ks$(j+1):if kt%(j+1)=3 then u$=mid$(str$(kn(j+1)),2)
pt=0:pn=0:ps$="":pr=0
if t=4 then @gpstr
if t=5 then @gpobj
if t=7 and kn(j)=8 and u$="fromCharCode" then pt=7:pn=22:goto @gp9
m$="cannot read "+u$+" of non-object":goto @fail
@gpstr
h$=ks$(j):if u$="length" then pt=3:pn=len(h$):goto @gp9
if kt%(j+1)=3 then x=kn(j+1):if x>=0 and x<len(h$) then pt=4:ps$=mid$(h$,x+1,1)
if kt%(j+1)=3 then @gp9
if u$="toUpperCase" then pn=20
if u$="toLowerCase" then pn=21
if u$="indexOf" then pn=11
if u$="substring" then pn=12
if u$="charAt" then pn=13
if u$="charCodeAt" then pn=14
if pn then pt=7:ps$=h$
goto @gp9
@gpobj
ob=kn(j):if aa%(ob)=0 then @gpfind
if u$="length" then pt=3:pn=al%(ob):goto @gp9
if u$="push" then pn=10
if u$="pop" then pn=15
if u$="join" then pn=16
if u$="indexOf" then pn=11
if pn then pt=7:pr=ob:goto @gp9
@gpfind
gosub @hfind:if i>=0 then pt=ht%(i):pn=hn(i):ps$=hs$(i):pr=hr%(i)
@gp9
gosub @pu:goto @vm
' ---- property write: obj key value
@o18
vs=vs-3:j=vs:if kt%(j)<>5 then m$="cannot set property":goto @fail
ob=kn(j):u$=ks$(j+1):if kt%(j+1)=3 then u$=mid$(str$(kn(j+1)),2)
j=vs+2:gosub @hset:if er then return
if aa%(ob) and kt%(vs+1)=3 then if kn(vs+1)>=al%(ob) then al%(ob)=kn(vs+1)+1
gosub @pc:goto @vm
' find property u$ of object ob -> i
@hfind
if hc=0 then i=-1:return
for i=0 to hc-1
if ho%(i)=ob then if hk$(i)=u$ then j9=i:i=999
next:if i>999 then i=j9:return
i=-1:return
' set property u$ of ob from stack slot j
@hset
gosub @hfind:if i<0 then if hc>119 then m$="out of object memory":goto @fail
if i<0 then i=hc:hc=hc+1:ho%(i)=ob:hk$(i)=u$
ht%(i)=kt%(j):hn(i)=kn(j):hs$(i)=ks$(j):hr%(i)=kr%(j):return
@newobj
if oi>59 then m$="too many objects":goto @fail
oi=oi+1:ob=oi:aa%(ob)=0:al%(ob)=0:return
@o19
gosub @newobj:if er then return
aa%(ob)=1:al%(ob)=a:vs=vs-a
if a>0 then for q=0 to a-1:u$=mid$(str$(q),2):j=vs+q:gosub @hset:next
pt=5:pn=ob:ps$="":gosub @pu:goto @vm
@o20
gosub @newobj:if er then return
vs=vs-2*a
if a>0 then for q=0 to a-1:u$=ks$(vs+2*q):j=vs+2*q+1:gosub @hset:next
pt=5:pn=ob:ps$="":gosub @pu:goto @vm
@o21
pt=6:pn=a:ps$="":gosub @pu:goto @vm
@o22
return
@o23
j=vs-2:gosub @pc:j=vs-2:gosub @pc:goto @vm
' require module a
@o24
if mf%(a)=2 then pt=mt%(a):pn=mv(a):ps$="":gosub @pu:goto @vm
if mf%(a)=1 then m$="cyclic require":goto @fail
mf%(a)=1:gosub @newobj:mm=ob:gosub @newobj:mo%(a)=ob
' mm = module object, ob = exports object
j=59:kt%(j)=5:kn(j)=ob:ks$(j)="":ex=ob:ob=mm:u$="exports":gosub @hset
rt(dp)=ip:rv(dp)=vc:rb(dp)=fb:rm%(dp)=1:dp=dp+1:fb=vc
u$="module":gosub @kadd:a9=a:a=x:gosub @decl:xt%(vc-1)=5:xn(vc-1)=mm
u$="exports":gosub @kadd:a=x:gosub @decl:xt%(vc-1)=5:xn(vc-1)=ex
a=a9:rm%(dp-1)=a+1:mo%(a)=mm:ip=mp(a)+1:goto @vm
@o25
j=vs-1:t=kt%(j):h$="object":if t=0 then h$="undefined"
if t=2 then h$="boolean"
if t=3 then h$="number"
if t=4 then h$="string"
if t>5 then h$="function"
kt%(j)=4:ks$(j)=h$:goto @vm
@o26
goto @vm
@o27
j=vs-1:gosub @pc:goto @vm
@o28
vs=vs-1:j=vs:if kt%(j)=0 then @vm
gosub @slot:gosub @tos:print o$:goto @vm
'
@truth
t=kt%(j):x=1:if t<2 then x=0
if t=2 or t=3 then x=-(kn(j)<>0)
if t=4 then x=-(ks$(j)<>"")
return
@find
if vc>fb then for i=vc-1 to fb step -1:if xi%(i)<>a then next:goto @fi2
if vc>fb then return
@fi2
if dp=0 then i=-1:return
g=rv(0):if g>0 then for i=g-1 to 0 step -1:if xi%(i)<>a then next:goto @fi3
if g>0 then return
@fi3
i=-1:return
@decl
if vc>89 then m$="too many variables":goto @fail
xi%(vc)=a:xt%(vc)=0:xn(vc)=0:xs$(vc)="":xr%(vc)=0:vc=vc+1:return
' value in slot j -> vt vn vs$ vr
@slot
vt=kt%(j):vn=kn(j):vs$=ks$(j):vr=kr%(j):return
' value -> string o$
@tos
if vt=4 then o$=vs$:return
if vt=3 then o$=str$(vn):if vn>=0 then o$=mid$(o$,2)
if vt=3 then return
if vt=0 then o$="undefined":return
if vt=1 then o$="null":return
if vt=2 then o$="false":if vn then o$="true"
if vt=2 then return
if vt>5 then o$="function":return
ob=vn:if aa%(ob)=0 then o$="[object]":return
h$="":if al%(ob)=0 then o$="":return
for q7=0 to al%(ob)-1:u$=mid$(str$(q7),2):gosub @hfind:o$=""
if i>=0 then if ht%(i)=4 then o$=hs$(i)
if i>=0 then if ht%(i)=3 or ht%(i)=2 then o$=mid$(str$(hn(i)),2)
if i>=0 then if ht%(i)=5 then o$="[obj]"
if q7>0 then h$=h$+","
if len(h$)+len(o$)<250 then h$=h$+o$
next:o$=h$:return
'
' ---------------- builtins: function slot j, a arguments ----------------
@builtin
b=kn(j):rc$=ks$(j):ro=kr%(j):bz=j+1
pt=0:pn=0:ps$="":pr=0
a$="":x=0:if a>0 then j=bz:gosub @slot:gosub @tos:a$=o$:x=kn(j)
y=0:b$="":if a>1 then j=bz+1:gosub @slot:gosub @tos:b$=o$:y=kn(j)
if b=1 then @blog
if b=4 then pt=3:pn=int(x)
if b=5 then pt=3:pn=abs(x)
if b=6 then pt=3:pn=rnd(1)
if b=7 then pt=3:pn=sqr(abs(x))
if b=8 then pt=4:ps$=a$
if b=9 then pt=3:pn=val(a$)
if b=10 then @bpush
if b=11 then @bindex
if b=12 then pt=4:if a<2 then y=len(rc$)
if b=12 then if y>x then ps$=mid$(rc$,x+1,y-x)
if b=13 then pt=4:ps$=mid$(rc$,x+1,1)
if b=14 then pt=3:pn=asc(mid$(rc$,x+1,1)+chr$(0))
if b=15 then @bpop
if b=16 then @bjoin
if b=17 then @bread
if b=18 then @bwrite
if b=19 then p$=a$:gosub @resolve:pt=2:pn=-(nd>=0)
if b=20 or b=21 then @bcase
if b=22 then pt=4:ps$=chr$(x and 255)
if b=23 then print a$;:gosub @inln:pt=4:ps$=l$
@bret
vs=bz-1:gosub @pu:goto @vm
@blog
h$="":if a=0 then print:goto @bret
for q=0 to a-1:j=bz+q:gosub @slot:gosub @tos:print o$;:poke212,0
if q<a-1 then print " ";
next:print:goto @bret
@bpush
ob=ro:u$=mid$(str$(al%(ob)),2):j=bz:gosub @hset:al%(ob)=al%(ob)+1:pt=3:pn=al%(ob):goto @bret
@bpop
ob=ro:if al%(ob)=0 then @bret
al%(ob)=al%(ob)-1:u$=mid$(str$(al%(ob)),2):gosub @hfind:if i>=0 then pt=ht%(i):pn=hn(i):ps$=hs$(i):pr=hr%(i)
goto @bret
@bindex
pt=3:pn=-1:if ro=0 then @bis
ob=ro:if al%(ob)>0 then for q=0 to al%(ob)-1:u$=mid$(str$(q),2):gosub @hfind:gosub @bim:next
goto @bret
@bim
if i<0 or pn>=0 then return
j=bz:if kt%(j)<>ht%(i) then return
if kt%(j)=4 then if hs$(i)=ks$(j) then pn=q
if kt%(j)<>4 then if hn(i)=kn(j) then pn=q
return
@bis
m=len(a$):if m=0 then pn=0:goto @bret
for q=1 to len(rc$)-m+1
if mid$(rc$,q,m)=a$ then pn=q-1:q=999
next:goto @bret
@bjoin
if a=0 then a$=","
h$="":ob=ro:if al%(ob)=0 then pt=4:goto @bret
for q=0 to al%(ob)-1:u$=mid$(str$(q),2):gosub @hfind:vt=0:if i>=0 then vt=ht%(i):vn=hn(i):vs$=hs$(i)
if vt=5 then vt=4:vs$="[obj]"
gosub @tos
if q>0 and len(h$)+len(a$)<250 then h$=h$+a$
if len(h$)+len(o$)<250 then h$=h$+o$
next:pt=4:ps$=h$:goto @bret
@bcase
h$="":for q=1 to len(rc$):x=asc(mid$(rc$,q,1))
if b=20 and x>64 and x<91 then x=x+128
if b=21 and x>192 and x<219 then x=x-128
h$=h$+chr$(x):next:pt=4:ps$=h$:goto @bret
@bread
p$=a$:gosub @resolve:if nd<1 then m$="no such file: "+a$:goto @fail
n=nd:gosub @ropen:h$=""
@br1
gosub @rline:if hv then if len(h$)+len(l$)<254 then h$=h$+l$+chr$(13):goto @br1
poke53297,0:close2:poke53297,tb:pt=4:ps$=h$:goto @bret
@bwrite
p$=a$:gosub @resolve:if nd<0 and pd>=0 then ty=2:gosub @mknode
if nd<1 then m$="cannot write "+a$:goto @fail
if ft(nd)<>2 then m$="is a folder: "+a$:goto @fail
n=nd:ap=0:gosub @wopen:l$="":for q=1 to len(b$):u$=mid$(b$,q,1):if u$<>chr$(13) then l$=l$+u$:goto @bw2
gosub @wline:l$=""
@bw2
next:if l$<>"" then gosub @wline
poke53297,0:close3:poke53297,tb:goto @bret
'
@fail
er=1:print:print "error: ";m$:if cp then print "line";li+1
tt=0:tk$="":return
'
' ---------------- lexer ----------------
@nx
if er then tt=0:tk$="":return
@nx1
if li>=nl then tt=0:tk$="":return
if ci>len(sr$(li)) then li=li+1:ci=1:goto @nx1
k$=mid$(sr$(li),ci,1):ci=ci+1:if k$=" " then @nx1
j$=mid$(sr$(li),ci,1)
if bc then if k$="*" and j$="/" then bc=0:ci=ci+1
if bc then @nx1
if k$="/" and j$="/" then li=li+1:ci=1:goto @nx1
if k$="/" and j$="*" then bc=1:ci=ci+1:goto @nx1
tk$=k$
if k$>="0" and k$<="9" then @lxnum
if (k$>="a" and k$<="z") or (k$>="{193}" and k$<="{218}") or k$="_" or k$="$" then @lxname
if k$=chr$(34) or k$="'" then @lxstr
tt=4:if k$="<" and j$="%" then tk$="{":ci=ci+1:return
if k$="%" and j$=">" then tk$="}":ci=ci+1:return
if k$="{125}" or k$="{124}" then tk$="{221}":k$=tk$
if j$="{125}" or j$="{124}" then j$="{221}"
h$=k$+j$
if h$="==" or h$="!=" or h$="<=" or h$=">=" or h$="&&" or h$="||" then tk$=h$:ci=ci+1
if h$="++" or h$="--" or h$="+=" or h$="-=" or h$="*=" or h$="/=" then tk$=h$:ci=ci+1
if tk$="==" or tk$="!=" then if mid$(sr$(li),ci,1)="=" then tk$=tk$+"=":ci=ci+1
return
@lxnum
j$=mid$(sr$(li),ci,1):if (j$>="0" and j$<="9") or j$="." then tk$=tk$+j$:ci=ci+1:goto @lxnum
tt=1:return
@lxname
j$=mid$(sr$(li),ci,1):if (j$>="a" and j$<="z") or (j$>="{193}" and j$<="{218}") then tk$=tk$+j$:ci=ci+1:goto @lxname
if (j$>="0" and j$<="9") or j$="_" or j$="$" then tk$=tk$+j$:ci=ci+1:goto @lxname
tt=3:return
@lxstr
tt=2:q$=k$:tk$=""
@ls1
if ci>len(sr$(li)) then m$="unterminated string":goto @fail
j$=mid$(sr$(li),ci,1):ci=ci+1:if j$=q$ then return
if j$="{92}" then j$=mid$(sr$(li),ci,1):ci=ci+1:if j$="n" then j$=chr$(13)
tk$=tk$+j$:goto @ls1
'
' ---------------- compiler ----------------
' constant u$ -> index x
@kadd
if kc>0 then for x=0 to kc-1:if k$(x)<>u$ then next:goto @ka2
if kc>0 then return
@ka2
if kc>119 then m$="too many names":x=0:goto @fail
x=kc:k$(x)=u$:kc=kc+1:return
' emit op o arg a
@em
if pc>699 then m$="program too big":goto @fail
co%(pc)=o:ca%(pc)=a:pc=pc+1:return
@push
if cs>59 then m$="too deeply nested":goto @fail
cs(cs)=v:cs=cs+1:return
@pop
if cs>0 then cs=cs-1:v=cs(cs)
return
@expect
if tk$<>w$ or tt=2 then m$="expected "+w$+" got "+tk$:goto @fail
goto @nx
@semi
if tk$=";" and tt=4 then goto @nx
return
' assignment level
@ex
gosub @bin:if tt<>4 then return
bo=0:if tk$="+=" then bo=1
if tk$="-=" then bo=2
if tk$="*=" then bo=3
if tk$="/=" then bo=4
if bo=0 and tk$<>"=" then return
if pc=0 then m$="bad assignment":goto @fail
o=co%(pc-1):na=ca%(pc-1):if o<>4 and o<>17 then m$="bad assignment":goto @fail
pc=pc-1:if o=17 then na=-1
if bo and na>=0 then o=4:a=na:gosub @em
if bo and na<0 then o=23:a=0:gosub @em:o=17:gosub @em
v=na:gosub @push:v=bo:gosub @push:gosub @nx:gosub @ex
gosub @pop:bo=v:gosub @pop:na=v
if bo then o=8:a=bo:gosub @em
o=5:a=na:if na<0 then o=18:a=0
goto @em
' operator precedence climbing with an explicit stack
@bin
v=os:gosub @push:gosub @unary
@bi1
gosub @prec
@bi2
gosub @pop:bs=v:gosub @push
if os>bs then if op%(os-1)>=p then gosub @reduce:goto @bi2
if p=0 then gosub @pop:return
oa=-1:if bo=12 then o=13:a=0:gosub @em:oa=pc-1
if bo=13 then o=14:a=0:gosub @em:oa=pc-1
if os>29 then m$="expression too complex":goto @fail
oc%(os)=bo:op%(os)=p:ox%(os)=oa:os=os+1:gosub @nx:gosub @unary:goto @bi1
@reduce
os=os-1:r8=oc%(os):if r8=12 or r8=13 then ca%(ox%(os))=pc:return
o=8:a=r8:goto @em
@prec
p=0:bo=0:if tt<>4 then return
if tk$="||" then p=1:bo=13
if tk$="&&" then p=2:bo=12
if tk$="==" then p=3:bo=6
if tk$="!=" then p=3:bo=7
if tk$="===" then p=3:bo=14
if tk$="!==" then p=3:bo=15
if tk$="<" then p=4:bo=8
if tk$=">" then p=4:bo=9
if tk$="<=" then p=4:bo=10
if tk$=">=" then p=4:bo=11
if tk$="+" then p=5:bo=1
if tk$="-" then p=5:bo=2
if tk$="*" then p=6:bo=3
if tk$="/" then p=6:bo=4
if tk$="%" then p=6:bo=5
return
@unary
v=0:if tt=4 and tk$="!" then v=9
if tt=4 and tk$="-" then v=10
if tt=3 and tk$="typeof" then v=25
if v then gosub @push:gosub @nx:gosub @unary:gosub @pop:o=v:a=0:goto @em
if tt<>4 or (tk$<>"++" and tk$<>"--") then @post
v=1:if tk$="--" then v=2
gosub @push:gosub @nx:gosub @post:gosub @pop:bo=v
o=co%(pc-1):na=ca%(pc-1):if o<>4 and o<>17 then m$="bad ++":goto @fail
if o=17 then pc=pc-1:o=23:a=0:gosub @em:o=17:gosub @em
u$="#1":gosub @kadd:kv(x)=1:o=1:a=x:gosub @em:o=8:a=bo:gosub @em
if co%(pc-3)=17 then o=18:a=0:goto @em
o=5:a=na:goto @em
@post
gosub @primary
@po1
if tt<>4 then return
if tk$="(" then @pocall
if tk$="[" then gosub @nx:gosub @ex:w$="]":gosub @expect:o=17:a=0:gosub @em:goto @po1
if tk$="." then gosub @nx:u$=tk$:gosub @kadd:o=2:a=x:gosub @em:o=17:a=0:gosub @em:gosub @nx:goto @po1
if tk$<>"++" and tk$<>"--" then return
bo=1:if tk$="--" then bo=2
u$="#1":gosub @kadd:kv(x)=1:o1=x:gosub @nx
o=co%(pc-1):na=ca%(pc-1):if o<>4 and o<>17 then m$="bad ++":goto @fail
if o=17 then @pomem
o=27:a=0:gosub @em:o=1:a=o1:gosub @em:o=8:a=bo:gosub @em:o=5:a=na:gosub @em:o=7:goto @em
@pomem
pc=pc-1:o=23:a=0:gosub @em:o=17:gosub @em:o=1:a=o1:gosub @em:o=8:a=bo:gosub @em
o=18:a=0:gosub @em:o=1:a=o1:gosub @em:o=8:a=3-bo:goto @em
@pocall
gosub @nx:v=0:gosub @push
if tk$=")" and tt=4 then @poc2
@poc1
gosub @ex:gosub @pop:v=v+1:gosub @push
if tk$="," and tt=4 then gosub @nx:goto @poc1
@poc2
w$=")":gosub @expect:gosub @pop:o=15:a=v:gosub @em:goto @po1
@primary
if tt=1 then u$="#"+tk$:gosub @kadd:kv(x)=val(tk$):o=1:a=x:gosub @em:goto @nx
if tt=2 then u$=tk$:gosub @kadd:o=2:a=x:gosub @em:goto @nx
if tt=3 then @prname
if tk$="(" then gosub @nx:gosub @ex:w$=")":goto @expect
if tk$="[" then @prarr
if tk$="{" then @probj
m$="unexpected "+tk$:goto @fail
@prname
v=-1:if tk$="undefined" then v=0
if tk$="null" then v=1
if tk$="false" then v=2
if tk$="true" then v=3
if v>=0 then o=3:a=v:gosub @em:goto @nx
if tk$="function" then gosub @nx:goto @fnbody
if tk$="require" then @prreq
u$=tk$:gosub @kadd:o=4:a=x:gosub @em:goto @nx
@prreq
gosub @nx:w$="(":gosub @expect:if tt<>2 then m$="require needs a string":goto @fail
u$=tk$:gosub @nx:w$=")":gosub @expect
if u$="fs" then u$="$fs":gosub @kadd:o=4:a=x:goto @em
if left$(u$,2)="./" then u$=mid$(u$,3)
if right$(u$,3)<>".js" then u$=u$+".js"
x=-1:if nm>0 then for q=0 to nm-1:if mn$(q)=u$ then x=q
if nm>0 then next
if x<0 then if nm>5 then m$="too many modules":goto @fail
if x<0 then x=nm:mn$(x)=u$:nm=nm+1
o=24:a=x:goto @em
@prarr
gosub @nx:v=0:gosub @push
@pa1
if tk$="]" and tt=4 then @pa2
gosub @ex:gosub @pop:v=v+1:gosub @push
if tk$="," and tt=4 then gosub @nx:goto @pa1
@pa2
w$="]":gosub @expect:gosub @pop:o=19:a=v:goto @em
@probj
gosub @nx:v=0:gosub @push
@pb1
if tk$="}" and tt=4 then @pb2
if tt<>2 and tt<>3 then m$="bad object key":goto @fail
u$=tk$:gosub @kadd:o=2:a=x:gosub @em:gosub @nx:w$=":":gosub @expect
gosub @ex:gosub @pop:v=v+1:gosub @push
if tk$="," and tt=4 then gosub @nx:goto @pb1
@pb2
w$="}":gosub @expect:gosub @pop:o=20:a=v:goto @em
' function: current token is "("
@fnbody
w$="(":gosub @expect:o=11:a=0:gosub @em:v=pc-1:gosub @push
v=pc:gosub @push:o=26:a=0:gosub @em:pp=pc-1
@fb1
if tt=3 then u$=tk$:gosub @kadd:o=0:a=x:gosub @em:ca%(pp)=ca%(pp)+1:gosub @nx
if tk$="," and tt=4 then gosub @nx:goto @fb1
w$=")":gosub @expect:v=ld:gosub @push:ld=0:gosub @stmt:gosub @pop:ld=v
o=3:a=0:gosub @em:o=16:gosub @em
gosub @pop:en=v:gosub @pop:ca%(v)=pc:o=21:a=en:goto @em
'
@stmt
if tt=0 then return
if tt=4 and tk$="{" then @sblock
if tt=4 and tk$=";" then goto @nx
if tt<>3 then @sexpr
if tk$="var" or tk$="let" or tk$="const" then @svar
if tk$="if" then @sif
if tk$="while" then @swhile
if tk$="for" then @sfor
if tk$="return" then @sret
if tk$="break" or tk$="continue" then @sbrk
if tk$="function" then @sfunc
@sexpr
gosub @ex:o=7:if rp and ld=0 and cs=0 then o=28
a=0:gosub @em:goto @semi
@sblock
gosub @nx
@sb1
if tt=0 or (tt=4 and tk$="}") then w$="}":goto @expect
gosub @stmt:goto @sb1
@svar
gosub @nx:if tt<>3 then m$="name expected":goto @fail
u$=tk$:gosub @kadd:v=x:gosub @push:gosub @nx
if tt=4 and tk$="=" then gosub @nx:gosub @ex:goto @sv2
o=3:a=0:gosub @em
@sv2
gosub @pop:o=6:a=v:gosub @em
if tt=4 and tk$="," then @svar
goto @semi
@sfunc
gosub @nx:u$=tk$:gosub @kadd:v=x:gosub @push:gosub @nx:gosub @fnbody
gosub @pop:o=6:a=v:goto @em
@sif
gosub @nx:w$="(":gosub @expect:gosub @ex:w$=")":gosub @expect
o=12:a=0:gosub @em:v=pc-1:gosub @push:gosub @stmt
if tt<>3 or tk$<>"else" then gosub @pop:ca%(v)=pc:return
o=11:a=0:gosub @em:gosub @pop:ca%(v)=pc:v=pc-1:gosub @push
gosub @nx:gosub @stmt:gosub @pop:ca%(v)=pc:return
@swhile
gosub @nx:w$="(":gosub @expect:v=pc:gosub @push:gosub @ex:w$=")":gosub @expect
o=12:a=0:gosub @em:v=pc-1:gosub @push
ld=ld+1:gosub @stmt
gosub @pop:jf=v:gosub @pop:ct=v:o=11:a=ct:gosub @em:ca%(jf)=pc:goto @loopend
@sfor
gosub @nx:w$="(":gosub @expect
if tt=3 and (tk$="var" or tk$="let") then gosub @stmt:goto @sf2
if tk$<>";" then gosub @ex:o=7:a=0:gosub @em
w$=";":gosub @expect
@sf2
v=pc:gosub @push:if tk$=";" then o=3:a=3:gosub @em:goto @sf3
gosub @ex
@sf3
w$=";":gosub @expect:o=12:a=0:gosub @em:v=pc-1:gosub @push
o=11:a=0:gosub @em:v=pc-1:gosub @push:v=pc:gosub @push
if tk$<>")" then gosub @ex:o=7:a=0:gosub @em
w$=")":gosub @expect
gosub @pop:sa=v:gosub @pop:bj=v:gosub @pop:jf=v:gosub @pop:tp=v
o=11:a=tp:gosub @em:ca%(bj)=pc
v=jf:gosub @push:v=sa:gosub @push:ld=ld+1:gosub @stmt
gosub @pop:ct=v:gosub @pop:jf=v:o=11:a=ct:gosub @em:ca%(jf)=pc:goto @loopend
' patch breaks and continues of the loop that just closed
@loopend
if bn=0 then ld=ld-1:return
if bd%(bn-1)<ld then ld=ld-1:return
bn=bn-1:x=bx%(bn):ca%(x)=pc:if by%(bn) then ca%(x)=ct
goto @loopend
@sbrk
if ld=0 or bn>19 then m$="bad break":goto @fail
bd%(bn)=ld:bx%(bn)=pc:by%(bn)=-(tk$="continue"):bn=bn+1
o=11:a=0:gosub @em:gosub @nx:goto @semi
@sret
gosub @nx:if tt=0 or tk$=";" or tk$="}" then o=3:a=0:gosub @em:goto @sr2
gosub @ex
@sr2
o=16:a=0:gosub @em:goto @semi
'
' ---------------- driver ----------------
@compile
cp=1:li=0:ci=1:bc=0:cs=0:os=0:bn=0:ld=0:gosub @nx
@co1
if tt<>0 then gosub @stmt:goto @co1
cp=0:return
' load file p$ into sr$()
@source
u$=p$:gosub @resolve:nl=0:if nd<1 then m$="no such file: "+u$:goto @fail
if ft(nd)<>2 then m$="not a file: "+u$:goto @fail
n=nd:gosub @ropen
@so1
gosub @rline:if hv then if nl<150 then sr$(nl)=l$:nl=nl+1:goto @so1
poke53297,0:close2:poke53297,tb:return
' simple line input -> l$
@inln
l$=""
@in1
print "{18} {146}{157}";
@in2
get k$:if k$="" then @in2
k=asc(k$):print " {157}";
if k=13 then print:return
if k=20 then if l$<>"" then l$=left$(l$,len(l$)-1):print "{157} {157}";
if k=20 then @in1
if k=3 then l$=".exit":print:return
if k=133 then k=179
if k=134 then k=171
if k<32 or (k>127 and k<160) then @in1
if len(l$)<200 then l$=l$+chr$(k):print chr$(k);:poke212,0
goto @in1
' define global u$ as builtin b
@glob
gosub @kadd:a=x:gosub @decl:xt%(vc-1)=7:xn(vc-1)=b:return
' add property u$ = builtin b to object ob
@meth
kt%(59)=7:kn(59)=b:ks$(59)="":kr%(59)=0:j=59:goto @hset
@globals
gosub @newobj:u$="log":b=1:gosub @meth:o9=ob:u$="console":b=0:gosub @glob:xt%(vc-1)=5:xn(vc-1)=o9
gosub @newobj:u$="floor":b=4:gosub @meth:u$="abs":b=5:gosub @meth:u$="random":b=6:gosub @meth
u$="sqrt":b=7:gosub @meth:o9=ob:u$="Math":gosub @glob:xt%(vc-1)=5:xn(vc-1)=o9
gosub @newobj:u$="readFileSync":b=17:gosub @meth:u$="writeFileSync":b=18:gosub @meth
u$="existsSync":b=19:gosub @meth:o9=ob:u$="$fs":gosub @glob:xt%(vc-1)=5:xn(vc-1)=o9
u$="print":b=1:gosub @glob:u$="String":b=8:gosub @glob:u$="Number":b=9:gosub @glob
u$="input":b=23:gosub @glob:return
'
@main
gosub @appinit:print "{14}";
dim co%(699),ca%(699),k$(119),kv(119),sr$(149),cs(59),oc%(29),op%(29),ox%(29)
dim kt%(60),kn(60),ks$(60),kr%(60),xi%(90),xt%(90),xn(90),xs$(90),xr%(90)
dim rt(30),rv(30),rb(30),rm%(30),aa%(60),al%(60),bd%(20),bx%(20),by%(20)
dim ho%(120),hk$(120),ht%(120),hn(120),hs$(120),hr%(120),mn$(5),mp(5),mf%(5),mo%(5),mt%(5),mv(5)
gosub @globals
gosub @arg:f$=a$:if f$="" then @repl
if f$="-e" then gosub @arg:sr$(0)=a$:nl=1:goto @go
p$=f$:gosub @source:if er then rc=1:goto @appexit
@go
gosub @compile:o=22:a=0:gosub @em
' compile the required modules after the main program
q9=0
@mods
if q9>=nm or er then @exec
p$=mn$(q9):gosub @source:if er then @exec
mp(q9)=pc:o=26:a=0:gosub @em:gosub @compile:o=3:a=0:gosub @em:o=16:gosub @em:q9=q9+1:goto @mods
@exec
if er=0 then gosub @run9
rc=er:goto @appexit
@run9
ip=0:vs=0:dp=0:fb=0:goto @vm
'
@repl
print "tinyjs - .exit to leave":rp=1
@rl
print "> ";:gosub @inln
if l$=".exit" then rc=0:goto @appexit
if l$="" then @rl
er=0:sr$(0)=l$:nl=1:p0=pc:n0=nm:gosub @compile:o=22:a=0:gosub @em
if nm>n0 then q9=n0:gosub @rmods
if er=0 then ip=p0:vs=0:dp=0:fb=0:gosub @vm
if dp>0 then vc=rv(0):dp=0:fb=0
if nm=n0 then gosub @keep
goto @rl
@rmods
p$=mn$(q9):gosub @source:if er then return
mp(q9)=pc:o=26:a=0:gosub @em:gosub @compile:o=3:a=0:gosub @em:o=16:gosub @em:q9=q9+1
if q9<nm then @rmods
return
' keep the code of lines that defined functions
@keep
f8=0:for q=p0 to pc-1:if co%(q)=21 then f8=1
next:if f8=0 then pc=p0
return
