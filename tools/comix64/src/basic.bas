' basic - a sandboxed basic. no poke, peek, sys or raw disk access.
' usage: basic            (repl)
'        basic -f x.bas   (run a file and return to the shell)
goto @main
'
' ---------------- scanning s$ at position p ----------------
@sk
if mid$(s$,p,1)=" " then p=p+1:goto @sk
c$=mid$(s$,p,1):return
' does keyword k$ come next?
@kw
gosub @sk:ok=0:if mid$(s$,p,len(k$))=k$ then p=p+len(k$):ok=1
return
' variable name at p -> v$ (letter, optional digit, optional $)
@vname
gosub @sk:v$="":if c$<"a" or c$>"z" then m$="syntax":return
v$=c$:p=p+1:c$=mid$(s$,p,1)
if c$>="0" and c$<="9" then v$=v$+c$:p=p+1:c$=mid$(s$,p,1)
if c$="$" then v$=v$+c$:p=p+1
return
' variable v$ -> slot i (created when missing)
@slot
if nv>0 then for i=0 to nv-1:if vn$(i)<>v$ then next:goto @sl2
if nv>0 then return
@sl2
if nv>39 then m$="too many variables":i=0:return
i=nv:vn$(i)=v$:vv(i)=0:vs$(i)="":nv=nv+1:return
' array v$ -> a (index or -1)
@afind
a=-1:if nr=0 then return
for i=0 to nr-1
if an$(i)=v$ then a=i:i=999
next:return
'
' ---------------- expression evaluator ----------------
' result: rt 0 number / 1 string, rn, r$
@eval
e=0:o=0
@operand
if m$<>"" then return
gosub @sk
if c$="(" then p=p+1:oc(o)=50:op(o)=0:o=o+1:goto @operand
if c$="-" then p=p+1:oc(o)=60:op(o)=7:o=o+1:goto @operand
if c$="+" then p=p+1:goto @operand
if e>19 or o>19 then m$="formula too complex":return
k$="not":gosub @kw:if ok then oc(o)=61:op(o)=3:o=o+1:goto @operand
if c$=chr$(34) then @estr
if (c$>="0" and c$<="9") or c$="." then @enum
for f=1 to 12
if mid$(s$,p,len(kf$(f)))=kf$(f) then p=p+len(kf$(f)):g=f:f=99
next:if f>99 then k$="(":gosub @kw:oc(o)=100+g:op(o)=0:oa(o)=1:o=o+1:goto @fnchk
gosub @vname:if m$<>"" then return
gosub @sk:if c$="(" then gosub @afind:if a<0 then m$="undim'd array":return
if c$="(" then p=p+1:oc(o)=200+a:op(o)=0:oa(o)=1:o=o+1:goto @operand
gosub @slot:if right$(v$,1)="$" then et(e)=1:es$(e)=vs$(i):e=e+1:goto @operator
et(e)=0:en(e)=vv(i):e=e+1:goto @operator
@fnchk
if ok=0 then m$="syntax":return
goto @operand
@estr
p=p+1:h$=""
@es1
c$=mid$(s$,p,1):p=p+1:if c$<>chr$(34) and c$<>"" then h$=h$+c$:goto @es1
et(e)=1:es$(e)=h$:e=e+1:goto @operator
@enum
h$=""
@en1
c$=mid$(s$,p,1):if (c$>="0" and c$<="9") or c$="." then h$=h$+c$:p=p+1:goto @en1
et(e)=0:en(e)=val(h$):e=e+1
@operator
if m$<>"" then return
gosub @sk
if c$=")" then @close
if c$="," then @comma
q=0:pr=0
if c$="+" then q=1:pr=5
if c$="-" then q=2:pr=5
if c$="*" then q=3:pr=6
if c$="/" then q=4:pr=6
if c$="{94}" then q=5:pr=8
if c$="=" then q=6:pr=4
if c$="<" then q=7:pr=4
if c$=">" then q=8:pr=4
if q then p=p+1:goto @cmp2
k$="and":gosub @kw:if ok then q=12:pr=2:goto @oppush
k$="or":gosub @kw:if ok then q=13:pr=1:goto @oppush
goto @finish
@cmp2
c$=mid$(s$,p,1)
if q=7 and c$=">" then q=9:p=p+1
if q=7 and c$="=" then q=10:p=p+1
if q=8 and c$="=" then q=11:p=p+1
@oppush
if o>0 then if op(o-1)>=pr then gosub @apply:goto @oppush
oc(o)=q:op(o)=pr:o=o+1:goto @operand
@unwind
if o>0 then if op(o-1)>0 then gosub @apply:goto @unwind
return
@close
gosub @unwind:if m$<>"" then return
if o=0 then @finish
p=p+1:o=o-1:if oc(o)=50 then @operator
if oc(o)>=200 then a=oc(o)-200:gosub @index:if m$="" then en(e-1)=av(x):et(e-1)=0
if oc(o)>=200 then @operator
gosub @func:goto @operator
@comma
gosub @unwind:if o=0 then @finish
if oc(o-1)<100 then m$="syntax":return
oa(o-1)=oa(o-1)+1:p=p+1:goto @operand
@finish
gosub @unwind:if o>0 then m$="missing )":return
if m$<>"" then return
e=e-1:rt=et(e):rn=en(e):r$="":if rt=1 then r$=es$(e)
return
' array element index from top of stack -> x
@index
x=int(en(e-1)):if x<0 or x>az(a) then m$="bad subscript":return
x=x+ab(a):return
' apply the operator on top of the operator stack
@apply
o=o-1:u=oc(o):if u=60 then en(e-1)=-en(e-1):return
if u=61 then en(e-1)=not en(e-1):return
e=e-1:l=e-1
if et(l)<>et(e) then m$="type mismatch":return
if et(l)=1 then @apstr
if u=1 then en(l)=en(l)+en(e)
if u=2 then en(l)=en(l)-en(e)
if u=3 then en(l)=en(l)*en(e)
if u=4 then if en(e)=0 then m$="division by zero":return
if u=4 then en(l)=en(l)/en(e)
if u=5 then en(l)=en(l)^en(e)
if u=6 then en(l)=(en(l)=en(e))
if u=7 then en(l)=(en(l)<en(e))
if u=8 then en(l)=(en(l)>en(e))
if u=9 then en(l)=(en(l)<>en(e))
if u=10 then en(l)=(en(l)<=en(e))
if u=11 then en(l)=(en(l)>=en(e))
if u=12 then en(l)=en(l) and en(e)
if u=13 then en(l)=en(l) or en(e)
return
@apstr
if u=1 then if len(es$(l))+len(es$(e))>255 then m$="string too long":return
if u=1 then es$(l)=es$(l)+es$(e):return
x$=es$(l):y$=es$(e):et(l)=0
if u=6 then en(l)=(x$=y$):return
if u=7 then en(l)=(x$<y$):return
if u=8 then en(l)=(x$>y$):return
if u=9 then en(l)=(x$<>y$):return
if u=10 then en(l)=(x$<=y$):return
if u=11 then en(l)=(x$>=y$):return
m$="type mismatch":return
' function oc(o)-100 with oa(o) arguments
@func
g=oc(o)-100:c=oa(o):b=e-c:e=b+1:x$=es$(b):x=en(b):y=0:z=255
if c>1 then y=en(b+1)
if c>2 then z=en(b+2)
if g<6 then et(b)=1:if y<0 or y>255 or z<0 or z>255 then m$="illegal quantity":return
if g=1 then es$(b)=left$(x$,y)
if g=2 then es$(b)=right$(x$,y)
if g=3 then if y<1 then m$="illegal quantity":return
if g=3 then es$(b)=mid$(x$,y,z)
if g=4 then es$(b)=chr$(x and 255)
if g=5 then es$(b)=str$(x)
if g<6 then return
et(b)=0
if g=6 then en(b)=asc(x$+chr$(0))
if g=7 then en(b)=val(x$)
if g=8 then en(b)=len(x$)
if g=9 then en(b)=int(x)
if g=10 then en(b)=abs(x)
if g=11 then en(b)=rnd(1)
if g=12 then if x<0 then m$="illegal quantity":return
if g=12 then en(b)=sqr(x)
return
@num
gosub @eval:if m$="" and rt=1 then m$="type mismatch"
return
'
' ---------------- statements ----------------
@stmt
gosub @sk:if c$="" or c$=":" then return
k$="print":gosub @kw:if ok then @xprint
if c$="?" then p=p+1:goto @xprint
k$="if":gosub @kw:if ok then @xif
k$="goto":gosub @kw:if ok then @xgoto
k$="gosub":gosub @kw:if ok then @xgosub
k$="return":gosub @kw:if ok then @xreturn
k$="for":gosub @kw:if ok then @xfor
k$="next":gosub @kw:if ok then @xnext
k$="input":gosub @kw:if ok then @xinput
k$="dim":gosub @kw:if ok then @xdim
k$="rem":gosub @kw:if ok then p=len(s$)+1:return
k$="end":gosub @kw:if ok then hl=1:return
k$="stop":gosub @kw:if ok then hl=1:return
k$="cls":gosub @kw:if ok then print "{147}";:return
k$="let":gosub @kw
' assignment
gosub @vname:if m$<>"" then return
a=-1:gosub @sk:if c$<>"(" then @let2
gosub @afind:if a<0 then m$="undim'd array":return
p=p+1:ta=a:gosub @num:if m$<>"" then return
a=ta:e=1:en(0)=rn:gosub @index:if m$<>"" then return
ix=x:k$=")":gosub @kw:if ok=0 then m$="syntax":return
@let2
k$="=":gosub @kw:if ok=0 then m$="syntax":return
w$=v$:tx=ix:ta=a:gosub @eval:if m$<>"" then return
if ta>=0 then if rt then m$="type mismatch":return
if ta>=0 then av(tx)=rn:return
v$=w$:if (right$(v$,1)="$")<>(rt=1) then m$="type mismatch":return
gosub @slot:vv(i)=rn:vs$(i)=r$:return
@xprint
nf=1
@pr1
gosub @sk:if c$="" or c$=":" then @pr9
if c$=";" then p=p+1:nf=0:goto @pr1
if c$="," then p=p+1:nf=0:print "     ";:goto @pr1
gosub @eval:if m$<>"" then return
nf=1:if rt then print r$;:poke212,0:goto @pr1
print rn;:goto @pr1
@pr9
if nf then print
return
@xif
gosub @num:if m$<>"" then return
k$="then":gosub @kw:if ok=0 then k$="goto":gosub @kw:if ok=0 then m$="syntax":return
if rn=0 then p=len(s$)+1:return
gosub @sk:if c$>="0" and c$<="9" then @xgoto
jp=1:return
@lineno
gosub @sk:h$=""
@ln1
c$=mid$(s$,p,1):if c$>="0" and c$<="9" then h$=h$+c$:p=p+1:goto @ln1
return
' find line val(h$) -> x
@seek
x=-1:v=val(h$):if pl=0 then @se9
for i=0 to pl-1
if ln(i)=v then x=i:i=999
next
@se9
if x<0 or h$="" then m$="undef'd statement"
return
@xgoto
gosub @lineno:gosub @seek:if m$<>"" then return
li=x:s$=pg$(li):p=1:jp=1:return
@xgosub
gosub @lineno:gosub @seek:if m$<>"" then return
if gs>14 then m$="out of memory":return
gl(gs)=li:gp(gs)=p:gs=gs+1:li=x:s$=pg$(li):p=1:jp=1:return
@xreturn
if gs=0 then m$="return without gosub":return
gs=gs-1:li=gl(gs):p=gp(gs):goto @goback
@goback
if li<0 then s$=dl$:return
s$=pg$(li):return
@xfor
gosub @vname:if m$<>"" then return
k$="=":gosub @kw:if ok=0 then m$="syntax":return
w$=v$:gosub @num:if m$<>"" then return
v$=w$:gosub @slot:vv(i)=rn:fi=i
k$="to":gosub @kw:if ok=0 then m$="syntax":return
gosub @num:if m$<>"" then return
tl=rn:sk=1:k$="step":gosub @kw:if ok then gosub @num:sk=rn
if fs>0 then for i=0 to fs-1:if fv(i)=fi then fs=i:i=999
if fs>0 then next
if fs>7 then m$="out of memory":return
fv(fs)=fi:lm(fs)=tl:fk(fs)=sk:fl(fs)=li:fq(fs)=p:fs=fs+1:return
@xnext
gosub @sk:if fs=0 then m$="next without for":return
if c$<"a" or c$>"z" then @nx2
gosub @vname:gosub @slot
@nx1
if fs>0 then if fv(fs-1)<>i then fs=fs-1:goto @nx1
if fs=0 then m$="next without for":return
@nx2
f=fs-1:i=fv(f):vv(i)=vv(i)+fk(f)
if (fk(f)>=0 and vv(i)>lm(f)) or (fk(f)<0 and vv(i)<lm(f)) then fs=f:return
li=fl(f):p=fq(f):jp=1:goto @goback
@xinput
gosub @sk:if c$<>chr$(34) then @in5
p=p+1
@in4
c$=mid$(s$,p,1):p=p+1:if c$<>chr$(34) and c$<>"" then print c$;:goto @in4
k$=";":gosub @kw
@in5
gosub @vname:if m$<>"" then return
print "? ";:gosub @inln:if br then hl=1:return
gosub @slot:if right$(v$,1)="$" then vs$(i)=l$:return
vv(i)=val(l$):return
@xdim
gosub @vname:if m$<>"" then return
if right$(v$,1)="$" then m$="no string arrays":return
k$="(":gosub @kw:if ok=0 then m$="syntax":return
w$=v$:gosub @num:if m$<>"" then return
k$=")":gosub @kw:v$=w$:gosub @afind:if a>=0 then m$="redim'd array":return
if nr>5 or au+rn+1>100 or rn<0 then m$="out of memory":return
an$(nr)=v$:ab(nr)=au:az(nr)=int(rn):nr=nr+1
for i=au to au+int(rn):av(i)=0:next:au=au+int(rn)+1
gosub @sk:if c$="," then p=p+1:goto @xdim
return
'
' ---------------- running ----------------
' run from li,p in s$ until the end
@go
hl=0:br=0:m$=""
@go1
if peek(198) then if peek(631)=3 then poke198,0:print "break";:goto @where
jp=0:gosub @stmt:if m$<>"" then print "?";m$;" error";:goto @where
if hl then return
if jp then @go1
gosub @sk:if c$=":" then p=p+1:goto @go1
if c$<>"" then m$="syntax":print "?";m$;" error";:goto @where
if li<0 then return
li=li+1:if li>=pl then return
s$=pg$(li):p=1:goto @go1
@where
if li>=0 then print " in";ln(li);
print:return
@clear
nv=0:nr=0:au=0:gs=0:fs=0:return
@run
gosub @clear:if pl=0 then return
li=0:s$=pg$(0):p=1:goto @go
' store line: number v, text t$
@store
x=0:if pl=0 then @st2
@st1
if x<pl then if ln(x)<v then x=x+1:goto @st1
@st2
ok=0:if x<pl then if ln(x)=v then ok=1
if t$="" then @del
if ok then pg$(x)=t$:return
if pl>99 then print "?program too big":return
if pl>x then for i=pl to x+1 step -1:ln(i)=ln(i-1):pg$(i)=pg$(i-1):next
ln(x)=v:pg$(x)=t$:pl=pl+1:return
@del
if ok=0 then return
if x<pl-1 then for i=x to pl-2:ln(i)=ln(i+1):pg$(i)=pg$(i+1):next
pl=pl-1:return
' split "10 text" in l$ -> v, t$ ; ok=0 when there is no number
@split
s$=l$:p=1:gosub @lineno:ok=0:if h$="" then return
v=val(h$):gosub @sk:t$=mid$(s$,p):ok=1:return
@load
p$=f$:gosub @resolve:if nd<1 then print "?file not found":return
if ft(nd)<>2 then print "?not a file":return
pl=0:n=nd:gosub @ropen
@lo1
gosub @rline:if hv then gosub @split:gosub @lo2:goto @lo1
poke53297,0:close2:poke53297,tb:return
@lo2
if ok then gosub @store
return
@save
p$=f$:gosub @resolve:if nd<0 and pd>=0 then ty=2:gosub @mknode
if nd<1 then print "?cannot save":return
if ft(nd)<>2 then print "?is a folder":return
n=nd:ap=0:gosub @wopen
if pl>0 then for q=0 to pl-1:l$=mid$(str$(ln(q)),2)+" "+pg$(q):gosub @wline:next
poke53297,0:close3:poke53297,tb:gosub @svfs:print "saved":return
' file name after load/save
@fname
gosub @sk:if c$=chr$(34) then p=p+1
f$=mid$(s$,p):if right$(f$,1)=chr$(34) then f$=left$(f$,len(f$)-1)
return
@inln
l$="":br=0
@il1
print "{18} {146}{157}";
@il2
get k$:if k$="" then @il2
k=asc(k$):print " {157}";
if k=13 then print:return
if k=20 then if l$<>"" then l$=left$(l$,len(l$)-1):print "{157} {157}";
if k=20 then @il1
if k=3 then br=1:l$="":print:return
if k<32 or (k>127 and k<160) then @il1
if len(l$)<120 then l$=l$+k$:print k$;:poke212,0
goto @il1
'
@main
gosub @appinit:print "{14}";
dim ln(99),pg$(99),vn$(39),vv(39),vs$(39),an$(5),ab(5),az(5),av(100)
dim et(20),en(20),es$(20),oc(20),op(20),oa(20),kf$(12),gl(15),gp(15)
dim fv(8),lm(8),fk(8),fl(8),fq(8)
goto @start
@start
' 1-5 string functions, 6-12 numeric
for i=1 to 12:read kf$(i):next
data "left$","right$","mid$","chr$","str$","asc","val","len","int","abs","rnd","sqr"
goto @begin
@begin
gosub @arg:if a$="-f" then gosub @arg:f$=a$:gosub @load:gosub @run:goto @appexit
print "comix basic - sandboxed":print "bye to leave"
@rep
if peek(211) then print
print "ready.":li=-1
@rep1
gosub @inln:if l$="" then @rep1
gosub @split:if ok then gosub @store:goto @rep1
s$=l$:p=1:li=-1
k$="bye":gosub @kw:if ok then rc=0:goto @appexit
k$="exit":gosub @kw:if ok then rc=0:goto @appexit
k$="run":gosub @kw:if ok then gosub @run:goto @rep
k$="new":gosub @kw:if ok then pl=0:gosub @clear:goto @rep
k$="list":gosub @kw:if ok then @list
k$="load":gosub @kw:if ok then gosub @fname:gosub @load:goto @rep
k$="save":gosub @kw:if ok then gosub @fname:gosub @save:goto @rep
s$=l$:dl$=l$:p=1:li=-1:gosub @go:goto @rep
@list
if pl>0 then for q=0 to pl-1:print mid$(str$(ln(q)),2);" ";pg$(q):poke212,0:if peek(631)<>3 or peek(198)=0 then next
goto @rep
