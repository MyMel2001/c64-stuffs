' mini - a small nano-like editor
goto @main
' show text row for line i (screen rows 1-22)
@drow
r=i-tp+1:if r<1 or r>22 then return
h$="":if i<nl then h$=ln$(i)
x=0:if i=cl then x=hs
h$=mid$(h$,x+1,39):poke214,r:poke211,0:sys58640
print h$;:poke212,0:print left$(bl$,39-len(h$));:return
@all
for i=tp to tp+21:gosub @drow:next:return
@status
poke214,23:poke211,0:sys58640:print "{18}";left$(ms$+bl$,39);"{146}";:ms$="":return
@title
h$=" mini  "+fl$:if md then h$=h$+" *"
poke214,0:poke211,0:sys58640:print "{18}";left$(h$+bl$,39);"{146}";
poke214,24:poke211,0:sys58640:print "^o save ^x exit ^k cut ^u paste ^w find";:return
' keep the cursor visible, redraw what changed
@view
if cl<tp then tp=cl:rf=1
if cl>tp+21 then tp=cl-21:rf=1
x=0:if cx>38 then x=cx-38
if x<>hs then hs=x:i=cl:gosub @drow
if rf then gosub @all:rf=0
sc=1024+40*(cl-tp+1)+cx-hs:poke sc,peek(sc) or 128:return
@hide
poke sc,peek(sc) and 127:return
' insert empty line at index k
@insl
if nl>=mx then ms$="buffer full":return
if nl>k then for j=nl to k+1 step -1:ln$(j)=ln$(j-1):next
ln$(k)="":nl=nl+1:return
@dell
if nl<=1 then ln$(0)="":return
if k<nl-1 then for j=k to nl-2:ln$(j)=ln$(j+1):next
ln$(nl-1)="":nl=nl-1:return
'
@key
get k$:if k$="" then @key
gosub @hide:k=asc(k$):a$=ln$(cl):om=cl
if ms$<>"" then gosub @status
if k=24 then @quit
if k=15 then gosub @save:goto @after
if k=11 then @cut
if k=21 then @paste
if k=23 then @find
if k=13 then @enter
if k=20 then @bksp
if k=145 then cl=cl-1:goto @moved
if k=17 then cl=cl+1:goto @moved
if k=157 then cx=cx-1:if cx<0 and cl>0 then cl=cl-1:cx=len(ln$(cl))
if k=29 then cx=cx+1:if cx>len(a$) and cl<nl-1 then cl=cl+1:cx=0
if k=157 or k=29 then @moved
if k=19 or k=1 then cx=0:goto @moved
if k=5 then cx=len(a$):goto @moved
if k=135 then cl=cl-20:goto @moved
if k=136 then cl=cl+20:goto @moved
if k=133 then k$="{179}":k=179
if k=134 then k$="{171}":k=171
if k<32 or (k>127 and k<160) then @after
if len(a$)>=250 then ms$="line full":goto @after
ln$(cl)=left$(a$,cx)+k$+mid$(a$,cx+1):cx=cx+1:md=1:i=cl:gosub @drow:goto @after
@moved
if cl<0 then cl=0
if cl>nl-1 then cl=nl-1
if cx<0 then cx=0
if cx>len(ln$(cl)) then cx=len(ln$(cl))
if om<>cl and hs>0 then hs=0:i=om:gosub @drow
goto @after
@enter
k=cl+1:gosub @insl:if ms$<>"" then @after
ln$(cl)=left$(a$,cx):ln$(cl+1)=mid$(a$,cx+1):cl=cl+1:cx=0:md=1:hs=0:rf=1:goto @after
@bksp
if cx>0 then ln$(cl)=left$(a$,cx-1)+mid$(a$,cx+1):cx=cx-1:md=1:i=cl:gosub @drow:goto @after
if cl=0 then @after
if len(a$)+len(ln$(cl-1))>250 then @after
k=cl:cl=cl-1:cx=len(ln$(cl)):ln$(cl)=ln$(cl)+a$:gosub @dell:md=1:rf=1:goto @after
@cut
cu$=a$:k=cl:gosub @dell:md=1:rf=1:cx=0:goto @moved
@paste
k=cl:gosub @insl:if ms$<>"" then @after
ln$(cl)=cu$:cl=cl+1:md=1:rf=1:cx=0:goto @moved
@find
pm$="search: ":gosub @ask:if an$="" then an$=fs$
fs$=an$:if fs$="" then @after
j=cl:x=cx+2
for n=0 to nl
a$=ln$(j):m=len(fs$)
@fd1
if x+m-1<=len(a$) then if mid$(a$,x,m)<>fs$ then x=x+1:goto @fd1
if x+m-1<=len(a$) then cl=j:cx=x-1:n=999:goto @fd2
j=j+1:x=1:if j>=nl then j=0
@fd2
next:if n<999 then ms$="not found"
goto @moved
@after
gosub @title:if ms$<>"" then gosub @status
gosub @view:goto @key
' read a line on the status row -> an$
@ask
an$=""
@as1
ms$=pm$+an$+"_":gosub @status
@as2
get k$:if k$="" then @as2
k=asc(k$):if k=13 then gosub @status:return
if k=3 then an$="":gosub @status:return
if k=20 and an$<>"" then an$=left$(an$,len(an$)-1):goto @as1
if k>=32 and k<>34 and (k<128 or k>=160) and len(an$)<30 then an$=an$+k$
goto @as1
'
@save
pm$="save as ["+fl$+"]: ":gosub @ask:if an$="" then an$=fl$
if an$="" then ms$="not saved":return
p$=an$:gosub @resolve
if nd<0 and pd>=0 then ty=2:gosub @mknode
if nd<1 then ms$="cannot create "+an$:rf=1:print "{147}";:gosub @title:return
if ft(nd)<>2 then ms$="that is a folder":return
fl$=an$:ms$="writing...":gosub @status
n=nd:ap=0:gosub @wopen
if nl>1 or ln$(0)<>"" then for q=0 to nl-1:l$=ln$(q):gosub @wline:next
poke53297,0:close3:poke53297,tb:gosub @svfs:md=0:ms$="wrote "+mid$(str$(nl),2)+" lines":return
'
@quit
if md=0 then @bye
ms$="save changes? y/n (^c cancels)":gosub @status
@qu1
get k$:if k$="" then @qu1
qa$=k$:if qa$="y" then gosub @save:if md then @after
if qa$="n" or qa$="y" then @bye
ms$="":gosub @status:goto @after
@bye
print "{147}";:goto @appexit
'
@main
gosub @appinit:mx=250:dim ln$(250)
bl$="                                       "
gosub @arg:fl$=a$:nl=0:print "{147}{14}loading file..."
if fl$="" then @empty
p$=fl$:gosub @resolve:if nd<1 then ms$="new file":goto @empty
if ft(nd)<>2 then ms$="that is a folder":fl$="":goto @empty
n=nd:gosub @ropen
@rd1
gosub @rline:if hv then if nl<mx then ln$(nl)=l$:nl=nl+1:goto @rd1
if hv then ms$="file truncated":fl$=""
poke53297,0:close2:poke53297,tb
@empty
if nl=0 then nl=1
print "{147}";:cl=0:cx=0:tp=0:hs=0:rf=1:gosub @title:gosub @status
gosub @view:goto @key
