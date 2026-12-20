' highway - the comix64 shell, with the core utilities built in
goto @main
'
' ---------------- output ----------------
' l$ as a full line, to screen or to the pipe buffer
@outln
if om=0 then print l$:return
if oc>119 then if oc=120 then print "highway: pipe full":oc=121
if oc>119 then return
if (oc and 15)=15 then gosub @fmem:if f<1500 then print "highway: pipe: out of memory":oc=121:return
if len(pl$)+len(l$)>255 then l$=left$(l$,255-len(pl$))
ob$(oc)=pl$+l$:oc=oc+1:pl$="":return
' l$ without newline
@outraw
if om=0 then print l$;:return
if len(pl$)+len(l$)<256 then pl$=pl$+l$
return
@err
print cm$;": ";m$:rc=1:return
'
' ---------------- input for filters ----------------
' fi=1: file node n, fi=0: piped lines
@inopen
if fi then goto @ropen
ii=0:return
@innext
if fi then goto @rline
hv=0:if ii<ic then l$=ib$(ii):ii=ii+1:hv=1
return
'
' ---------------- split a line into statements ----------------
' appends to q$() / qo(): 0 ";"  1 "&&"  2 "||"  3 "&"
@split
g$="":qc$="":i=1
@sp1
if i>len(c$) then o=0:goto @add
k$=mid$(c$,i,1):i=i+1:if qc$="" then @sp2
g$=g$+k$:if k$=qc$ then qc$=""
goto @sp1
@sp2
if k$="'" or k$=chr$(34) then qc$=k$:g$=g$+k$:goto @sp1
if k$="#" then if g$="" or right$(g$,1)=" " then o=0:i=len(c$)+1:goto @add
j$=mid$(c$,i,1):o=-1
if k$=";" then o=0
if k$="&" then o=3:if j$="&" then o=1:i=i+1
if k$="{221}" or k$="{125}" or k$="{124}" then if j$=k$ then o=2:i=i+1
if o<0 then g$=g$+k$:goto @sp1
gosub @add:goto @sp1
@add
if left$(g$,1)=" " then g$=mid$(g$,2):goto @add
@ad1
if right$(g$,1)=" " then g$=left$(g$,len(g$)-1):goto @ad1
j$=left$(g$,5)
if j$="then " or j$="else " then h$=g$:g$=left$(g$,4):gosub @put:g$=mid$(h$,6):goto @add
if left$(g$,3)="do " then h$=g$:g$="do":gosub @put:g$=mid$(h$,4):goto @add
if g$="" then @adx
qo=o:gosub @put2
@adx
g$="":if i>len(c$) then return
goto @sp1
@put
qo=0
@put2
if np>59 then print "highway: script too long":return
q$(np)=g$:qo(np)=qo:np=np+1:return
'
' ---------------- run the statement list ----------------
' first word of q$(j) -> h$
@word1
h$=q$(j):for x=1 to len(h$)
if mid$(h$,x,1)=" " then h$=left$(h$,x-1):x=999
next:return
'
@exec
if pc>=np then return
if peek(198) then if peek(631)=3 then poke198,0:print "^c":pc=np:fs=0:rc=130:return
o=0:if pc>0 then o=qo(pc-1)
if (o=1 and rc<>0) or (o=2 and rc=0) then pc=pc+1:goto @exec
if o=1 or o=2 then @ex1
j=pc
@bg1
if j<np-1 then if qo(j)=1 or qo(j)=2 then j=j+1:goto @bg1
if qo(j)<>3 then @ex1
g$=q$(pc)
@bg2
if pc>=j then gosub @spawn:pc=pc+1:goto @exec
o$=" && ":if qo(pc)=2 then o$=" {221}{221} "
pc=pc+1:if len(g$)+len(q$(pc))<250 then g$=g$+o$+q$(pc)
goto @bg2
@ex1
j=pc:gosub @word1
if h$="then" then @exthen
if h$="fi" then pc=pc+1:goto @exec
if h$="else" then sm=0:gosub @skip:pc=pc+1:goto @exec
if h$="do" then @exdo
if h$="done" then @exdone
if h$="for" then gosub @exfor:pc=pc+1:goto @exec
c$=q$(pc)
if h$="if" then c$=mid$(c$,4)
if h$="while" then c$=mid$(c$,7)
gosub @pipeline:pc=pc+1:goto @exec
@exthen
if rc<>0 then sm=1:gosub @skip:rc=0
pc=pc+1:goto @exec
@exdo
if pc>0 then if left$(q$(pc-1),6)="while " then if rc<>0 then sm=0:gosub @skip:rc=0
pc=pc+1:goto @exec
@exdone
dp=0:j=pc
@dn1
j=j-1:if j<0 then print "highway: stray done":pc=np:return
gosub @word1:if h$="done" then dp=dp+1
if h$<>"for" and h$<>"while" then @dn1
if dp>0 then dp=dp-1:goto @dn1
pc=j:goto @exec
' move pc to the matching fi/done (or else when sm=1)
@skip
dp=0
@sk1
pc=pc+1:if pc>=np then return
j=pc:gosub @word1
if h$="if" or h$="while" or h$="for" then dp=dp+1
if dp=0 then if h$="fi" or h$="done" or (sm=1 and h$="else") then return
if h$="fi" or h$="done" then dp=dp-1
goto @sk1
@exfor
if fs>0 then if fk(fs)=pc then @fo2
g$=q$(pc):gosub @words
if nw<3 then m$="bad for loop":cm$="highway":pc=np:goto @err
if fs>4 then m$="loops too deep":cm$="highway":pc=np:goto @err
fs=fs+1:fk(fs)=pc:fv$(fs)=w$(1):fl$(fs)=""
if nw>3 then for a=3 to nw-1:fl$(fs)=fl$(fs)+w$(a)+chr$(31):next
@fo2
if fl$(fs)="" then fs=fs-1:sm=0:goto @skip
h$=fl$(fs):for x=1 to len(h$)
if mid$(h$,x,1)=chr$(31) then fl$(fs)=mid$(h$,x+1):h$=left$(h$,x-1):x=999
next
n$=fv$(fs):v$=h$:goto @setv
'
' ---------------- variables ----------------
@setv
for x=0 to nv-1
if vn$(x)=n$ then vv$(x)=v$:x=999
next:if x>999 then return
if nv>19 then print "highway: too many variables":return
vn$(nv)=n$:vv$(nv)=v$:nv=nv+1:return
' n$ -> v$
@getv
v$="":if n$="?" then v$=mid$(str$(rc),2):return
if n$="pwd" then n=cd:gosub @path:v$=p$:return
if n$="home" then v$="/home":return
for x=0 to nv-1
if vn$(x)=n$ then v$=vv$(x):x=999
next:return
'
' ---------------- split a command into words ----------------
' g$ -> w$(0..nw-1), wq() 0 plain 1 quoted 2 redirect operator
@words
nw=0:u$="":hw=0:qf=0:qm=0:i=1
@wd1
if i>len(g$) then goto @wend
k$=mid$(g$,i,1):i=i+1
if qm=1 then if k$<>"'" then u$=u$+k$:goto @wd1
if qm=1 then qm=0:goto @wd1
if k$="'" and qm=0 then qm=1:hw=1:qf=1:goto @wd1
if k$=chr$(34) then qm=2-qm:hw=1:qf=1:goto @wd1
if k$="{92}" and i<=len(g$) then gosub @bslash:goto @wd1
if k$="$" then gosub @expand:goto @wd1
if qm=0 and k$=" " then gosub @wend:goto @wd1
if qm=0 and (k$=">" or k$="<") then @redir
u$=u$+k$:hw=1:goto @wd1
' inside "..." a backslash only escapes $ " and itself
@bslash
j$=mid$(g$,i,1):hw=1:if qm=2 and j$<>"$" and j$<>chr$(34) and j$<>"{92}" then u$=u$+k$:return
u$=u$+j$:i=i+1:qf=1:return
@redir
gosub @wend:if k$=">" and mid$(g$,i,1)=">" then k$=">>":i=i+1
u$=k$:hw=1:qf=2:gosub @wend:goto @wd1
@wend
if u$="" and qf=0 then hw=0
if hw=0 then return
if nw<20 then w$(nw)=u$:wq(nw)=qf:nw=nw+1
u$="":hw=0:qf=0:return
@expand
j$=mid$(g$,i,1)
if mid$(g$,i,2)="((" then i=i+2:goto @arith
if j$="?" then i=i+1:n$="?":goto @xp2
n$=""
@xp1
j$=mid$(g$,i,1):if (j$>="a" and j$<="z") or (j$>="0" and j$<="9") or j$="{164}" then n$=n$+j$:i=i+1:goto @xp1
if n$="" then u$=u$+"$":hw=1:return
@xp2
gosub @getv:u$=u$+v$:if v$<>"" then hw=1
return
' $(( a + b * c )) - no parentheses inside
@arith
h$=""
@am1
if i<=len(g$) then if mid$(g$,i,2)<>"))" then h$=h$+mid$(g$,i,1):i=i+1:goto @am1
i=i+2:am=0:ao$="+":at=0:x=1:ac=1:mo$=""
@am2
if x>len(h$) then am=am+ac*at:u$=u$+mid$(str$(am),1-(am>=0)):hw=1:return
j$=mid$(h$,x,1):x=x+1:if j$=" " or j$="$" then @am2
if j$="+" or j$="-" then am=am+ac*at:at=0:ac=1:mo$="":if j$="-" then ac=-1
if j$="+" or j$="-" then @am2
if j$="*" or j$="/" or j$="%" then mo$=j$:goto @am2
n$=j$
@am3
j$=mid$(h$,x,1):if (j$>="a" and j$<="z") or (j$>="0" and j$<="9") or j$="{164}" then n$=n$+j$:x=x+1:goto @am3
if n$>="a" then sx=x:gosub @getv:n$=v$:x=sx
av=val(n$)
if mo$="" then at=av
if mo$="*" then at=at*av
if av=0 then if mo$="/" or mo$="%" then print "highway: divide by zero":rc=1:goto @am2
if mo$="/" then at=int(at/av)
if mo$="%" then at=at-int(at/av)*av
mo$="":goto @am2
'
' ---------------- pipeline ----------------
@pipeline
ns=0:h$="":qc$="":for i=1 to len(c$)
k$=mid$(c$,i,1):if qc$<>"" then if k$=qc$ then qc$="":k$=""
if k$="" then h$=h$+mid$(c$,i,1)
if k$="" then @pi0
if qc$="" then if k$="'" or k$=chr$(34) then qc$=k$
if qc$="" then if k$="{221}" or k$="{125}" or k$="{124}" then if ns<5 then sg$(ns)=h$:ns=ns+1:h$="":k$=""
h$=h$+k$
@pi0
next:sg$(ns)=h$:si=0:hp=0:ic=0
@pi1
g$=sg$(si):gosub @words:rd$="":ri$="":ap=0:j=0
for i=0 to nw-1
if wq(i)<>2 then w$(j)=w$(i):wq(j)=wq(i):j=j+1:goto @pi2
if w$(i)="<" then ri$=w$(i+1)
if w$(i)<>"<" then rd$=w$(i+1):ap=-(w$(i)=">>")
i=i+1
@pi2
next:nw=j:gosub @glob
om=0:if si<ns or rd$<>"" then om=1
oc=0:pl$=""
if ri$<>"" then gosub @redin
if nw>0 then gosub @dispatch
if pl$<>"" then l$="":gosub @outln
if rd$<>"" then gosub @redout
if oc>120 then oc=120
if si>=ns then om=0:for i=0 to 119:ib$(i)="":ob$(i)="":next:return
for i=0 to 119:ib$(i)=ob$(i):ob$(i)="":next
ic=oc:hp=1:si=si+1:goto @pi1
@redin
p$=ri$:gosub @resolve:ic=0:if nd<1 then cm$="highway":m$=ri$+": no such file":nw=0:goto @err
n=nd:gosub @ropen
@ri1
gosub @rline:if hv then if ic<120 then ib$(ic)=l$:ic=ic+1:goto @ri1
poke53297,0:close2:poke53297,tb:hp=1:return
@redout
p$=rd$:gosub @resolve:cm$="highway"
if nd<0 and pd>=0 then ty=2:gosub @mknode
if nd<1 then m$=rd$+": cannot create":goto @err
if ft(nd)<>2 then m$=rd$+": is a directory":goto @err
n=nd:gosub @wopen
if oc>120 then oc=120
for i=0 to oc-1
if oc>0 then l$=ob$(i):gosub @wline
next:poke53297,0:close3:poke53297,tb:oc=0:return
'
' expand words containing * against the filesystem
@glob
if nw=0 then return
j=0:for i=0 to nw-1:x$(j)=w$(i):gosub @gl1:next
for i=0 to j-1:w$(i)=x$(i):next:nw=j:return
@gl1
if wq(i) then @glkeep
st$=w$(i):sx=0:for x=1 to len(st$)
if mid$(st$,x,1)="*" then sx=x:x=999
next:if sx=0 then @glkeep
a$=left$(st$,sx-1):b$=mid$(st$,sx+1):h$="":k=len(a$)
@gl2
if k>0 then if mid$(a$,k,1)<>"/" then k=k-1:goto @gl2
h$=left$(a$,k):a$=mid$(a$,k+1):p$=h$:gosub @resolve:if h$="" then nd=cd
if nd<0 then @glkeep
m=0:for k=1 to 63
if ft(k)=0 or fp(k)<>nd then @gl3
g$=nm$(k):if len(g$)<len(a$)+len(b$) then @gl3
if left$(g$,len(a$))<>a$ or right$(g$,len(b$))<>b$ then @gl3
if j<19 then x$(j)=h$+g$:j=j+1:m=1
@gl3
next:if m then return
@glkeep
if j<19 then x$(j)=w$(i):j=j+1
return
'
' ---------------- dispatch ----------------
@dispatch
cm$=w$(0):rc=0
for x=2 to len(cm$)
if mid$(cm$,x,1)="=" then n$=left$(cm$,x-1):v$=mid$(cm$,x+1):x=999
next:if x>999 then goto @setv
if cm$="echo" then goto @echo
if cm$="printf" then goto @printf
if cm$="cat" then goto @cat
if cm$="grep" then goto @grep
if cm$="less" then goto @less
if cm$="ls" then goto @ls
if cm$="cd" then goto @cd
if cm$="pwd" then n=cd:gosub @path:l$=p$:goto @outln
if cm$="cp" or cm$="mv" then goto @cpmv
if cm$="rm" then goto @rm
if cm$="mkdir" then goto @mkdir
if cm$="touch" then goto @touch
if cm$="sleep" then goto @sleep
if cm$="ps" or cm$="jobs" then goto @ps
if cm$="kill" then goto @kill
if cm$="killall" then goto @killall
if cm$="gtop" then goto @gtop
if cm$="timealive" then goto @talive
if cm$="oomkiller" or cm$="hog" then g$=cm$:if nw>1 then g$=g$+" "+w$(1)
if cm$="oomkiller" or cm$="hog" then goto @spawn
if cm$="test" or cm$="[" then goto @test
if cm$="true" then return
if cm$="false" then rc=1:return
if cm$="clear" then print "{147}";:return
if cm$="free" then gosub @fmem:l$=str$(f)+" bytes free":goto @outln
if cm$="history" then goto @hist
if cm$="help" then goto @help
if cm$="exit" then goto @quit
if cm$="sh" or cm$="highway" or cm$="source" or cm$="." then p$=w$(1):goto @script
if cm$="mini" or cm$="telnet" or cm$="tinyjs" or cm$="basic" then goto @launch
if left$(cm$,2)="./" or right$(cm$,3)=".sh" then p$=cm$:goto @script
m$="command not found":gosub @err:rc=127:return
'
@help
l$="cat cd clear cp echo false free grep":gosub @outln
l$="gtop help history hog kill killall":gosub @outln
l$="less ls mkdir mv oomkiller printf ps":gosub @outln
l$="pwd rm sh sleep test timealive touch":gosub @outln
l$="apps: basic mini telnet tinyjs":gosub @outln
l$="pipes {221} is shift and -    f1 {   f3 }":goto @outln
@quit
if fd then gosub @svfs
poke53297,0:close15:poke53297,peek(49400):poke808,237:poke49152,0:print "bye. type run to reboot.":end
'
@echo
a=1:nl=1:if w$(1)="-n" and nw>1 then nl=0:a=2
l$="":for i=a to nw-1
if i>a and len(l$)<255 then l$=l$+" "
if i<nw then if len(l$)+len(w$(i))<256 then l$=l$+w$(i)
next:if nl then goto @outln
goto @outraw
'
@printf
if nw<2 then m$="usage: printf format args":goto @err
st$=w$(1):a=2:u$="":i=1
@pf1
if i>len(st$) then l$=u$:goto @outraw
k$=mid$(st$,i,1):i=i+1:j$=mid$(st$,i,1)
if k$="{92}" then i=i+1:gosub @pfesc:goto @pf1
if k$<>"%" then @pf2
i=i+1:if j$="%" then @pf2
k$="":if a<nw then k$=w$(a):a=a+1
if j$="d" then h$=str$(val(k$)):k$=mid$(h$,1-(val(k$)>=0))
if j$="c" then k$=left$(k$,1)
@pf2
if len(u$)+len(k$)<256 then u$=u$+k$
goto @pf1
@pfesc
if j$="n" then l$=u$:u$="":goto @outln
if j$="t" then j$="    "
if len(u$)<250 then u$=u$+j$
return
'
@cat
cn=0:a=1:if nw>1 then if w$(1)="-n" then cn=1:a=2
ln=0:if a>=nw then fi=0:if hp=0 then m$="no input":goto @err
if a>=nw then gosub @inopen:goto @ca2
@ca1
p$=w$(a):gosub @resolve
if nd<1 then m$=w$(a)+": no such file":gosub @err:goto @ca3
if ft(nd)<>2 then m$=w$(a)+": is a directory":gosub @err:goto @ca3
n=nd:fi=1:gosub @inopen
@ca2
gosub @innext:if hv=0 then poke53297,0:close2:poke53297,tb:goto @ca3
if cn then ln=ln+1:l$=mid$(str$(ln),2)+" "+left$(l$,249)
gosub @outln:if peek(198) then if peek(631)=3 then poke198,0:poke53297,0:close2:poke53297,tb:rc=130:return
goto @ca2
@ca3
a=a+1:if a<nw then @ca1
return
'
@less
if nw>1 or hp=0 then m$="needs piped input: cmd {221} less":goto @err
fi=0:gosub @inopen
if om then @le9
@le1
print "{147}";:rw=0
@le2
gosub @innext:if hv=0 then print "{18}(end) press q{146}";:goto @le4
print l$:rw=rw+1+int((len(l$)-1)/40):if len(l$)=0 then rw=rw+1
if rw<23 then @le2
@le3
print "{18}--more-- space/return/q{146}";
@le4
get k$:if k$="" then @le4
print chr$(13);"{145}                             ";chr$(13);"{145}";
if k$="q" or k$=chr$(3) then return
if hv=0 then return
if k$=chr$(13) then rw=22:goto @le2
goto @le1
@le9
gosub @innext:if hv then gosub @outln:goto @le9
return
'
' ---------------- grep ----------------
@grep
ic$="":iv=0:nn=0:co=0:ol=0:qu=0:rr=0:fx=0:a=1
@gr0
if a>=nw then m$="usage: grep [-ivnclqrf] pat [file]":goto @err
if left$(w$(a),1)<>"-" or len(w$(a))<2 then @gr1
for i=2 to len(w$(a)):k$=mid$(w$(a),i,1)
if k$="i" then ic$="y"
if k$="v" then iv=1
if k$="n" then nn=1
if k$="c" then co=1
if k$="l" then ol=1
if k$="q" then qu=1
if k$="r" then rr=1
if k$="f" or k$="F" then fx=1
next:a=a+1:goto @gr0
@gr1
pt$=w$(a):a=a+1:if ic$<>"" then st$=pt$:gosub @fold:pt$=st$
gosub @recomp
nf=0:mt=0:if a>=nw then if rr=0 then @grpipe
if a>=nw then w$(nw)=".":nw=nw+1
@gr2
p$=w$(a):gosub @resolve:if p$="." then nd=cd
if nd<0 then m$=w$(a)+": no such file":gosub @err:goto @gr4
if ft(nd)=2 then if nf<30 then gf(nf)=nd:nf=nf+1
if ft(nd)=2 then @gr4
if rr=0 then m$=w$(a)+": is a directory":gosub @err:goto @gr4
tg=nd:for k=1 to 63
if ft(k)<>2 then @gr3
n=k:gosub @under:if un then if nf<30 then gf(nf)=k:nf=nf+1
@gr3
next
@gr4
a=a+1:if a<nw then @gr2
if nf=0 then return
sf=(nf>1 or rr):gf=0
@gr5
n=gf(gf):gosub @path:fl$=p$:fi=1:gosub @inopen:gosub @grone:poke53297,0:close2:poke53297,tb
gf=gf+1:if gf<nf then @gr5
goto @grend
@grpipe
if hp=0 then m$="no input":goto @err
sf=0:fi=0:fl$="(stdin)":gosub @inopen:gosub @grone
@grend
if rc=0 then if mt=0 then rc=1
return
@grone
ln=0:cc=0
@go1
gosub @innext:if hv=0 then @go9
ln=ln+1:st$=l$:if ic$<>"" then gosub @fold
gosub @rematch:if ok=iv then @go1
mt=1:cc=cc+1:if qu then return
if ol then l$=fl$:goto @outln
if co then @go1
if nn then l$=mid$(str$(ln),2)+":"+left$(l$,244)
if sf then l$=left$(fl$+":"+l$,255)
gosub @outln:goto @go1
@go9
if co then if ol=0 and qu=0 then l$=mid$(str$(cc),2):goto @go10
return
@go10
if sf then l$=fl$+":"+l$
goto @outln
' is node n below directory tg -> un
@under
un=0:y=n
@un1
if y=0 then un=-(tg=0):return
y=fp(y):if y=tg then un=1:return
goto @un1
' lower-case st$
@fold
h$="":for x=1 to len(st$):y=asc(mid$(st$,x,1))
if y>192 and y<219 then y=y-128
h$=h$+chr$(y):next:st$=h$:return
' compile pattern pt$: ak type 1 char 2 any 3 class, aq 0 1 * 2 + 3 ?
@recomp
na=0:bo=0:eo=0:li=1:i=1
if fx then @rc9
if left$(pt$,1)="{94}" then bo=1:i=2:li=0
@rc1
if i>len(pt$) then @rc9
k$=mid$(pt$,i,1):i=i+1
if k$="$" and i>len(pt$) then eo=1:li=0:goto @rc9
if k$="." then ak(na)=2:li=0:goto @rc3
if k$="[" then @rccl
if k$="{92}" and i<=len(pt$) then k$=mid$(pt$,i,1):i=i+1:li=0
ak(na)=1:ac$(na)=k$:goto @rc3
@rccl
li=0:ak(na)=3:an(na)=0:h$="":if mid$(pt$,i,1)="{94}" then an(na)=1:i=i+1
@rc2
k$=mid$(pt$,i,1):i=i+1:if k$="]" or k$="" then ac$(na)=h$:goto @rc3
if mid$(pt$,i,1)="-" and mid$(pt$,i+1,1)<>"]" then @rcrg
h$=h$+k$:goto @rc2
@rcrg
j$=mid$(pt$,i+1,1):i=i+2:for y=asc(k$) to asc(j$+"{255}")
if len(h$)<250 then h$=h$+chr$(y)
next:goto @rc2
@rc3
aq(na)=0:k$=mid$(pt$,i,1)
if k$="*" then aq(na)=1
if k$="+" then aq(na)=2
if k$="?" then aq(na)=3
if aq(na) then i=i+1:li=0
if na<30 then na=na+1
goto @rc1
@rc9
return
' does st$ match -> ok
@rematch
ok=0:if li=0 then @rm1
m=len(pt$):if m=0 then ok=1:return
for x=1 to len(st$)-m+1
if mid$(st$,x,m)=pt$ then ok=1:x=999
next:return
@rm1
s=1
@rm2
i=0:p=s:sd=0
@rm3
if i>=na then if eo=0 or p>len(st$) then ok=1:return
if i>=na then @rmbk
c=0:mn=1:mx=1:if aq(i)=1 then mn=0:mx=255
if aq(i)=2 then mx=255
if aq(i)=3 then mn=0
@rm4
if c>=mx or p+c>len(st$) then @rm5
k$=mid$(st$,p+c,1):if ak(i)=2 then c=c+1:goto @rm4
if ak(i)=1 then if k$=ac$(i) then c=c+1:goto @rm4
if ak(i)=1 then @rm5
h$=ac$(i):u=0:for x=1 to len(h$)
if mid$(h$,x,1)=k$ then u=1:x=999
next:if u<>an(i) then c=c+1:goto @rm4
@rm5
if c<mn then @rmbk
ba(sd)=i:bp(sd)=p:bc(sd)=c:bm(sd)=mn:sd=sd+1:p=p+c:i=i+1:goto @rm3
@rmbk
if sd=0 then @rm6
j=sd-1:if bc(j)<=bm(j) then sd=j:goto @rmbk
bc(j)=bc(j)-1:p=bp(j)+bc(j):i=ba(j)+1:goto @rm3
@rm6
s=s+1:if bo=0 and s<=len(st$) then @rm2
return
'
' ---------------- files and folders ----------------
@ls
lo=0:o1=om:a=1
@ls0
if a<nw then if left$(w$(a),1)="-" then @lso
goto @ls1
@lso
for i=2 to len(w$(a)):k$=mid$(w$(a),i,1)
if k$="l" then lo=1
if k$="1" then o1=1
next:a=a+1:goto @ls0
@ls1
if a>=nw then w$(nw)=".":nw=nw+1
mu=(nw-a>1)
@ls2
p$=w$(a):gosub @resolve:if w$(a)="." then nd=cd
if nd<0 then m$=w$(a)+": no such file":gosub @err:goto @ls8
if ft(nd)=2 then k=nd:cw=0:gosub @lsone:goto @ls7
if mu then l$=w$(a)+":":gosub @outln
dr=nd:m=0:for k=1 to 63
if ft(k)=0 or fp(k)<>dr then @ls4
j=m
@ls3
if j>0 then if nm$(so(j-1))>nm$(k) then so(j)=so(j-1):j=j-1:goto @ls3
so(j)=k:m=m+1
@ls4
next:cw=0:if m=0 then @ls8
for u=0 to m-1:k=so(u):gosub @lsone:next
@ls7
if cw>0 then l$="":gosub @outln
@ls8
a=a+1:if a<nw then @ls2
return
@lsone
h$=nm$(k):if ft(k)=1 then h$=h$+"/"
if lo=0 then @lsshort
k$="-":if ft(k)=1 then k$="d"
j$=mid$(str$(fz(k)),2)
l$=k$+right$("      "+j$,7)+" "+h$:goto @outln
@lsshort
if o1 then l$=h$:goto @outln
if cw+len(h$)>39 then l$="":gosub @outln:cw=0
l$=h$:u$="             ":x=13-len(h$):if x<1 then x=14-(len(h$)-13)
if x<1 then x=1
if cw+len(h$)+x<39 then l$=h$+left$(u$,x)
cw=cw+len(l$):goto @outraw
'
@cd
p$="/home":if nw>1 then p$=w$(1)
u$=p$:gosub @resolve
if nd<0 then m$=u$+": no such directory":goto @err
if ft(nd)<>1 then m$=u$+": not a directory":goto @err
cd=nd:return
'
@opts
rr=0:fr=0:a=1
@op1
if a>=nw then return
if left$(w$(a),1)<>"-" then return
for i=2 to len(w$(a)):k$=mid$(w$(a),i,1)
if k$="r" then rr=1
if k$="f" then fr=1
if k$="p" then fr=1
next:a=a+1:goto @op1
'
@cpmv
gosub @opts
if nw-a<2 then m$="usage: "+cm$+" [-r] source dest":goto @err
ds$=w$(nw-1):mv=(cm$="mv")
if nw-a>2 then p$=ds$:gosub @resolve:if nd<0 then m$=ds$+": not a directory":goto @err
if nw-a>2 then if ft(nd)<>1 then m$=ds$+": not a directory":goto @err
@cp1
p$=w$(a):gosub @resolve:sr=nd
if sr<1 then m$=w$(a)+": cannot copy/move":gosub @err:goto @cp8
if ft(sr)=1 and rr=0 and mv=0 then m$=w$(a)+" is a folder (use -r)":gosub @err:goto @cp8
p$=ds$:gosub @resolve:if nd>=0 then if ft(nd)=1 then tp=nd:tl$=nm$(sr):goto @cp2
if pd<0 or lf$="" then m$=ds$+": bad destination":goto @err
tp=pd:tl$=lf$
@cp2
tg=sr:n=tp:gosub @under:if tp=sr or un then m$="cannot put a folder in itself":gosub @err:goto @cp8
pd=tp:lf$=tl$:gosub @child:if nd<0 then @cp3
if nd=sr then m$="same file":gosub @err:goto @cp8
if ft(nd)=1 or ft(sr)=1 then m$=tl$+": already exists":gosub @err:goto @cp8
n=nd:gosub @delnode
@cp3
if mv then fp(sr)=tp:nm$(sr)=tl$:fd=1:goto @cp8
h=0:t=1:cq(0)=sr:cr(0)=tp
@cp4
s=cq(h):pd=cr(h):lf$=nm$(s):if h=0 then lf$=tl$
h=h+1:ty=ft(s):gosub @mknode:if nd<0 then rc=1:return
if ty=1 then @cp5
if fz(s)=0 then @cp6
n=s:gosub @dn:h$=dn$:n=nd:gosub @dn:poke53297,0:print#15,"c0:"+dn$+"="+h$
gosub @dskerr:poke53297,tb:if e>19 then m$=e$:ft(nd)=0:goto @err
fz(nd)=fz(s):goto @cp6
@cp5
for k=1 to 63
if ft(k)<>0 and fp(k)=s and k<>nd then if t<64 then cq(t)=k:cr(t)=nd:t=t+1
next
@cp6
if h<t then @cp4
@cp8
a=a+1:if a<nw-1 then @cp1
return
'
@rm
gosub @opts
if a>=nw then if fr=0 then m$="usage: rm [-rf] file...":goto @err
if a>=nw then return
@rm7
p$=w$(a):gosub @resolve:tg=nd
if tg<1 then if fr=0 then m$=w$(a)+": no such file":gosub @err
if tg<1 then @rm9
if ft(tg)=1 and rr=0 then m$=w$(a)+" is a folder (use -r)":gosub @err:goto @rm9
n=cd:gosub @under:if cd=tg or un then m$="you are inside it":gosub @err:goto @rm9
m=0:for k=1 to 63
if ft(k) then n=k:gosub @under:if un then so(m)=k:m=m+1
next:so(m)=tg
for u=0 to m:n=so(u):gosub @delnode:next
@rm9
a=a+1:if a<nw then @rm7
return
'
@mkdir
gosub @opts
if a>=nw then m$="usage: mkdir [-p] dir":goto @err
@md1
st$=w$(a):if fr=0 then p$=st$:gosub @md3:goto @md2
for x9=2 to len(st$)
if mid$(st$,x9,1)="/" then p$=left$(st$,x9-1):gosub @md3
next:p$=st$:gosub @md3
@md2
a=a+1:if a<nw then @md1
return
@md3
u$=p$:gosub @resolve
if nd>=0 then if fr=0 or ft(nd)<>1 then m$=u$+": exists":goto @err
if nd>=0 then return
if pd<0 then m$=u$+": no such path":goto @err
ty=1:gosub @mknode:if nd<0 then rc=1
return
'
@touch
for a=1 to nw-1
p$=w$(a):gosub @resolve:if nd<0 and pd>=0 then ty=2:gosub @mknode
next:return
'
' ---------------- tests ----------------
@test
m=nw:if cm$="[" then m=nw-1
ng=0:a=1:if m>1 then if w$(1)="!" then ng=1:a=2
ok=0:if m-a=1 then ok=-(w$(a)<>"")
if m-a<>2 then @te2
k$=w$(a):v$=w$(a+1)
if k$="-z" then ok=-(v$="")
if k$="-n" then ok=-(v$<>"")
p$=v$:gosub @resolve
if k$="-e" then ok=-(nd>=0)
if nd<0 then @te9
if k$="-f" then ok=-(ft(nd)=2)
if k$="-d" then ok=-(ft(nd)=1)
goto @te9
@te2
if m-a<>3 then @te9
a$=w$(a):k$=w$(a+1):b$=w$(a+2):x=val(a$):y=val(b$)
if k$="=" or k$="==" then ok=-(a$=b$)
if k$="!=" then ok=-(a$<>b$)
if k$="-eq" then ok=-(x=y)
if k$="-ne" then ok=-(x<>y)
if k$="-lt" then ok=-(x<y)
if k$="-le" then ok=-(x<=y)
if k$="-gt" then ok=-(x>y)
if k$="-ge" then ok=-(x>=y)
@te9
if ng then ok=1-ok
rc=1-ok:return
'
' ---------------- scripts ----------------
' replace the current statement with the lines of file p$
@script
u$=p$:gosub @resolve
if nd<1 then m$=u$+": no such script":goto @err
if ft(nd)<>2 then m$=u$+": not a file":goto @err
n=nd:r=np-pc-1
for i=r-1 to 0 step -1
if r>0 then q$(60-r+i)=q$(pc+1+i):qo(60-r+i)=qo(pc+1+i)
next:np=pc:gosub @ropen
@sc1
gosub @rline:if hv=0 then @sc2
if np>=60-r then print "highway: script too long":goto @sc2
c$=l$:gosub @split:goto @sc1
@sc2
poke53297,0:close2:poke53297,tb:if np>60-r then np=60-r
for i=0 to r-1
if r>0 then q$(np)=q$(60-r+i):qo(np)=qo(60-r+i):np=np+1
next:pc=pc-1:rc=0:return
'
' ---------------- processes ----------------
' start background job from command line g$
@spawn
j=-1:for x=0 to 7
if jk(x)=0 then j=x:x=999
next:if j<0 then print "highway: too many processes":rc=1:return
jk(j)=4:jw(j)=ti:jc$(j)=g$:jm(j)=32+len(g$):js(j)=ti:id=id+1:jp(j)=id
h$=g$:for x=1 to len(h$)
if mid$(h$,x,1)=" " then h$=left$(h$,x-1):x=999
next:jn$(j)=h$
if h$="oomkiller" then jk(j)=2:th=4000:if len(g$)>10 then th=val(mid$(g$,11))
if h$="hog" then jk(j)=3
if h$<>"sleep" then @sn9
jk(j)=1:jw(j)=ti+60*val(mid$(g$,7)):jc$(j)=""
for x=7 to len(g$)
if mid$(g$,x,1)="&" or mid$(g$,x,1)=";" then jc$(j)=mid$(g$,x+1):x=999
next
if left$(jc$(j),1)="&" then jc$(j)=mid$(jc$(j),2)
@sn9
print "[";mid$(str$(j+1),2);"] ";mid$(str$(id),2):return
' one scheduler round. ip=1 when idle at the prompt
@tick
pr=0:for t9=0 to 7
if jk(t9)=0 or ti<jw(t9) then @tk9
if jk(t9)=2 then jw(t9)=ti+120:gosub @oom:goto @tk9
if jk(t9)=3 then jw(t9)=ti+60:gosub @grow:goto @tk9
if ip=0 then @tk9
c$=jc$(t9):jk(t9)=0:jc$(t9)="":pr=1
print:print "[";mid$(str$(t9+1),2);"] done ";jn$(t9)
if c$<>"" then np=0:pc=0:fs=0:gosub @split:gosub @exec:t9=7
@tk9
next:return
@grow
if hn>60 then return
for x=1 to 2:hg$(hn)=bl$+bl$+bl$+bl$+bl$+bl$:hn=hn+1:next:jm(t9)=hn*240:return
@oom
gosub @fmem:if f>th then return
m=-1:u=0:for x=0 to 7
if jk(x)<>0 and jk(x)<>2 then if jm(x)>u then u=jm(x):m=x
next:if m<0 then return
pr=1:print:print "oomkiller: ";mid$(str$(f),2);" free, killing ";jn$(m);jp(m)
j=m:goto @reap
' kill job slot j
@reap
if jk(j)=3 then for x=0 to 63:hg$(x)="":next:hn=0
jk(j)=0:jc$(j)="":jm(j)=0:return
' pid v -> slot j (-1 none)
@findp
j=-1:for x=0 to 7
if jk(x)<>0 and jp(x)=v then j=x:x=999
next:return
@kill
a=1:if nw>1 then if left$(w$(1),1)="-" then a=2
if a>=nw then m$="usage: kill [-9] pid":goto @err
@ki1
v=val(w$(a)):if left$(w$(a),1)="%" then x=val(mid$(w$(a),2))-1:if x>=0 and x<8 then v=jp(x)
if v=1 then m$="cannot kill highway (use exit)":gosub @err:goto @ki2
gosub @findp:if j<0 then m$=w$(a)+": no such process":gosub @err:goto @ki2
gosub @reap
@ki2
a=a+1:if a<nw then @ki1
return
@killall
if nw<2 then m$="usage: killall name":goto @err
m=0:for u=0 to 7
if jk(u)<>0 and jn$(u)=w$(1) then j=u:gosub @reap:m=m+1
next:if m=0 then m$=w$(1)+": no process found":goto @err
return
' seconds s -> h$ as h:mm:ss
@hms
x=int(s/3600):y=int(s/60)-x*60:z=int(s)-int(s/60)*60
h$=mid$(str$(x),2)+":"+right$("0"+mid$(str$(y),2),2)+":"+right$("0"+mid$(str$(z),2),2)
return
' process line for slot u (-1 = the shell) -> l$
@pline
if u<0 then v=1:k$="run":s=(ti-ts)/60:x=6000:h$="highway":goto @pl1
v=jp(u):k$="sleep":if jk(u)>1 then k$="run"
s=(ti-js(u))/60:x=jm(u):h$=jn$(u)
@pl1
j$=h$:x9=x:gosub @hms
l$=right$("    "+mid$(str$(v),2),4)+" "+left$(k$+"     ",6)+h$
l$=l$+right$("       "+mid$(str$(x9),2),7)+"  "+j$:return
@ps
l$=" pid state   time    mem  name":gosub @outln
for u=-1 to 7
if u<0 then gosub @pline:gosub @outln
if u>=0 then if jk(u) then gosub @pline:gosub @outln
next:return
@talive
if nw<2 then s=ti/60:gosub @hms:l$="system up "+h$:goto @outln
v=val(w$(1)):if v=1 then s=(ti-ts)/60:gosub @hms:l$="highway alive "+h$:goto @outln
gosub @findp:if j<0 then m$=w$(1)+": no such process":goto @err
s=(ti-js(j))/60:gosub @hms:l$=jn$(j)+" alive "+h$:goto @outln
'
@gtop
print "{147}";
@gt1
print "{19}";:s=ti/60:gosub @hms:print "{18} gtop {146}  up ";h$;"   "
gosub @fmem:u=int((38911-f)*20/38911):if u<0 then u=0
if u>20 then u=20
print "mem [";left$("####################",u);left$("                    ",20-u);"]"
print "    ";mid$(str$(f),2);" bytes free    "
print:print "{18} pid state   time    mem  name       {146}"
for u=-1 to 7
if u<0 then gosub @pline:print left$(l$+bl$,39)
if u>=0 then if jk(u) then gosub @pline:print left$(l$+bl$,39)
next
for x=1 to 8:print left$(bl$,39):next
print "{19}":for x=1 to 18:print:next:print "q quit   k kill "
tw=ti+120
@gt2
get k$:if k$="q" or k$=chr$(3) then print:return
if k$="k" then @gtk
gosub @tick:if pr then print "{147}";
if ti<tw then @gt2
goto @gt1
@gtk
input "kill pid";h$:v=val(h$):gosub @findp:if j>=0 then gosub @reap
print "{147}";:goto @gt1
'
@sleep
if nw<2 then m$="usage: sleep seconds":goto @err
wt=ti+60*val(w$(1))
@sl1
get k$:if k$=chr$(3) then rc=130:return
gosub @tick:if ti<wt then @sl1
return
'
@hist
for i=0 to hc-1
if hc>0 then l$=" "+mid$(str$(i+1),2)+"  "+hi$(i):gosub @outln
next:return
'
' ---------------- start another program ----------------
@launch
if om or si>0 then m$="cannot be used in a pipe":goto @err
br=6:pg=0:a=1:u$="":if cm$="telnet" then gosub @tnopt:if rc then return
for i=a to nw-1
if i<nw then if len(u$)+len(w$(i))<240 then u$=u$+w$(i)+chr$(31)
next
if fd then gosub @svfs
gosub @save:poke49155,br:poke49399,pg:if pg then poke49155,0:poke49398,br
sp=49156:s$=u$:gosub @sw
poke53297,0:close15:print "loading ";cm$;"..."
if cm$="mini" then load"mini",8
if cm$="telnet" then load"telnet",8
if cm$="tinyjs" then load"tinyjs",8
load"basic",8
'
' telnet options. userport: br is the kernal control byte. swiftlink (pg is the
' i/o page): br is the 6551 control byte, whose rates run at twice the label
@tnopt
bd$=""
@to1
if a>=nw then @to2
if w$(a)="-s" then pg=222:a=a+1:goto @to1
if w$(a)="-s2" then pg=223:a=a+1:goto @to1
if w$(a)="-b" and a+1<nw then bd$=w$(a+1):a=a+2:goto @to1
@to2
x=0:if bd$="" then bd$="300":if pg then bd$="1200"
if pg=0 then if bd$="300" then x=6
if pg=0 then if bd$="1200" then x=8
if pg=0 then @to3
if bd$="300" then x=21
if bd$="1200" then x=23
if bd$="2400" then x=24
if bd$="4800" then x=26
if bd$="9600" then x=28
if bd$="19200" then x=30
if bd$="38400" then x=31
@to3
if x=0 then m$="unsupported baud rate "+bd$:goto @err
br=x:return
'
' ---------------- session state across program loads ----------------
@wn
s$=str$(v):goto @sw
@rn
gosub @sr:v=val(s$):return
@save
poke49152,77:poke49153,cd:poke49154,0:sp=49408
v=nv:gosub @wn:v=ts:gosub @wn:v=id:gosub @wn:v=th:gosub @wn
for i=0 to nv-1
if nv>0 then s$=vn$(i):gosub @sw:s$=vv$(i):gosub @sw
next
for i=0 to 7:v=jk(i):gosub @wn:if jk(i) then gosub @savej
next
v=hc:gosub @wn
for i=0 to hc-1
if hc>0 then s$=hi$(i):gosub @sw
next
v=fs:gosub @wn
for i=1 to fs
if fs>0 then v=fk(i):gosub @wn:s$=fv$(i):gosub @sw:s$=fl$(i):gosub @sw
next
v=np:gosub @wn:v=pc:gosub @wn
for i=0 to np-1
if np>0 and sp<52700 then s$=q$(i):gosub @sw:v=qo(i):gosub @wn
next:return
@savej
v=jp(i):gosub @wn:v=js(i):gosub @wn:v=jw(i):gosub @wn:v=jm(i):gosub @wn
s$=jn$(i):gosub @sw:s$=jc$(i):goto @sw
@restore
cd=peek(49153):sp=49408
gosub @rn:nv=v:gosub @rn:ts=v:gosub @rn:id=v:gosub @rn:th=v
for i=0 to nv-1
if nv>0 then gosub @sr:vn$(i)=s$:gosub @sr:vv$(i)=s$
next
for i=0 to 7:gosub @rn:jk(i)=v:if v then gosub @restj
next
gosub @rn:hc=v
for i=0 to hc-1
if hc>0 then gosub @sr:hi$(i)=s$
next
gosub @rn:fs=v
for i=1 to fs
if fs>0 then gosub @rn:fk(i)=v:gosub @sr:fv$(i)=s$:gosub @sr:fl$(i)=s$
next
gosub @rn:np=v:gosub @rn:pc=v
for i=0 to np-1
if np>0 then gosub @sr:q$(i)=s$:gosub @rn:qo(i)=v
next:return
@restj
gosub @rn:jp(i)=v:gosub @rn:js(i)=v:gosub @rn:jw(i)=v:gosub @rn:jm(i)=v
gosub @sr:jn$(i)=s$:gosub @sr:jc$(i)=s$:if jk(i)=3 then jm(i)=0
return
'
' ---------------- prompt and line editor ----------------
@prompt
n=cd:gosub @path
print "root@c64:";p$;"$ ";c$;"{18} {146}{157}";:return
@readln
c$="":hx=hc:gosub @prompt
@in1
get k$:if k$<>"" then @in2
sv$=c$:ip=1:gosub @tick:ip=0:c$=sv$:if pr then gosub @prompt
goto @in1
@in2
k=asc(k$)
if k=13 then print " ":return
if k=20 then if c$<>"" then c$=left$(c$,len(c$)-1):print " {157}{157} {157}{18} {146}{157}";
if k=20 then @in1
if k=145 or k=17 then @inh
if k=3 then print " {157}^c":c$="":return
if k=147 then print "{147}";:gosub @prompt:goto @in1
if k=133 then k$="{179}":k=179
if k=134 then k$="{171}":k=171
if k<32 or (k>127 and k<160) then @in1
if len(c$)>=200 then @in1
c$=c$+k$:print k$;:poke212,0:print "{18} {146}{157}";:goto @in1
@inh
if k=145 and hx>0 then hx=hx-1
if k=17 and hx<hc then hx=hx+1
print " {157}";:if c$<>"" then for i=1 to len(c$):print "{157} {157}";:next
c$="":if hx<hc then c$=hi$(hx)
print c$;"{18} {146}{157}";:poke212,0:goto @in1
@addh
if hc>0 then if hi$(hc-1)=c$ then return
if hc=10 then for i=0 to 8:hi$(i)=hi$(i+1):next:hc=9
hi$(hc)=c$:hc=hc+1:return
'
' ---------------- boot ----------------
@main
dim q$(59),qo(59),w$(20),wq(20),x$(19),sg$(5),ib$(120),ob$(120)
dim jk(7),jp(7),js(7),jw(7),jm(7),jc$(7),jn$(7),hg$(63),hi$(9)
dim vn$(19),vv$(19),fk(5),fv$(5),fl$(5),gf(30),so(63),cq(63),cr(63)
dim ak(30),ac$(30),aq(30),an(30),ba(30),bp(30),bc(30),bm(30)
gosub @fsinit:bl$="                                        "
tb=15:if peek(49152)<>77 then poke49400,peek(53297)
poke808,234:poke650,128:poke53280,0:poke53281,0:print "{14}{8}{153}";
poke53297,0:open15,8,15:poke53297,tb:id=1:th=4000:ts=ti
if peek(49152)=77 then @warm
print "{147}comix64 - booting...":gosub @ldfs
p$="/home":cd=0:gosub @resolve:if nd>0 then cd=nd
p$="/etc/profile":gosub @resolve
if nd>0 then c$="sh /etc/profile":np=0:pc=0:gosub @split:gosub @exec
goto @repl
@warm
gosub @ldfs:gosub @restore:poke49152,0:rc=peek(49154)
pc=pc+1:gosub @exec:if fd then gosub @svfs
@repl
gosub @readln:if c$="" then @repl
gosub @addh:np=0:pc=0:fs=0:gosub @split:gosub @exec
if fd then gosub @svfs
goto @repl
