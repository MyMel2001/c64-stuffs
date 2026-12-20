' telnet - for a hayes-compatible (wifi) modem on the user port, with ymodem
' usage: telnet [-s|-s2] [-b baud] [host [port]]     f7 opens the menu
' -s / -s2: swiftlink cartridge at $de00 / $df00, instead of the user port
' opening device 2 does a clr, so it has to happen before anything else
if peek(49155) then open4,2,0,chr$(peek(49155))
goto @main
'
' translate and send s$
@send
if s$<>"" then for x=1 to len(s$):co=rv(asc(mid$(s$,x,1))):gosub @put:next
return
' raw byte -> c (-1 after tm jiffies)
@gb
dl=ti+tm
@gb1
gosub @rx:if em=0 then return
if ti<dl then @gb1
c=-1:return
' byte of a transfer: telnet doubles 255
@gx
gosub @gb:if c<>255 or tn=0 then return
goto @gb
@px
co=c:gosub @put:if c=255 and tn then gosub @put
return
' ---- the two ports ----
' next byte -> c, em<>0 when there is none
@rx
if sw then @rxs
get#4,a$:em=peek(663) and 8:c=asc(a$+nu$):return
@rxs
t=peek(ta):if t=peek(he) then poke cr,9:em=8:c=0:return
c=peek(bf+t):poke ta,(t+1) and 255:em=0:return
' send byte co
@put
if sw then @puts
print#4,chr$(co);:return
@puts
poke cr,9
@pu1
if (peek(sx) and 16)=0 then @pu1
poke dr,co:return
' swiftlink setup. the 6551 holds only one byte and basic cannot keep up, so a
' small nmi routine stores what arrives in a ring buffer at $cf00 and drops
' rts when it is nearly full. it never turns the receive interrupt off: the
' c64 ultimate raises no interrupt for a byte that arrives while it is off.
@slinit
pg=peek(49399):dr=pg*256:sx=dr+1:cr=dr+2
restore:for i=828 to 891:read x:if x=222 then x=pg
poke i,x:next
poke sx,0:poke he,0:poke ta,0:x=peek(dr)
poke 792,60:poke 793,3:poke dr+3,peek(49398):poke cr,9:return
data 72,138,72,152,72,173,1,222,41,136,208,8,104,168,104,170,104,76,71,254
data 41,8,240,34,173,0,222,174,167,2,157,0,207,232,236,168,2,240,3,142
data 167,2,173,167,2,56,237,168,2,201,200,144,5,169,1,141,2,222,104,168
data 104,170,104,64
@flush
if o$<>"" then print o$;:poke212,0:o$=""
return
'
' ---------------- terminal ----------------
@term
gosub @rx:if em then @idle
if es then @esc
if c=255 then @iac
if c>=32 and c<127 then o$=o$+chr$(tr(c)):if len(o$)<24 then @term
if c>=32 and c<127 then gosub @flush:goto @keys
gosub @flush
if c=10 then print
if c=8 then print "{157}";
if c=9 then print "    ";
if c=27 then es=1
goto @term
@idle
gosub @flush
@keys
get k$:if k$="" then @term
k=asc(k$)
if k=136 then @menu
if k=17 then s$="b":goto @arrow
if k=145 then s$="a":goto @arrow
if k=29 then s$="c":goto @arrow
if k=157 then s$="d":goto @arrow
if k=13 then co=13:gosub @put:co=10:gosub @put:goto @term
if k=20 then co=8:gosub @put:goto @term
if k=133 then k=179
if k=134 then k=171
co=rv(k):gosub @put:goto @term
@arrow
co=27:gosub @put:co=91:gosub @put:co=rv(asc(s$))-32:gosub @put:goto @term
' swallow ansi sequences; act on clear screen and home
@esc
if es=1 then es=0:if c=91 then es=2:ea$=""
if es<>2 or c=91 then @term
if c<64 then ea$=ea$+chr$(c):goto @term
es=0:if c=74 and ea$="2" then print "{147}";
if c=72 and ea$="" then print "{19}";
goto @term
' negotiate: refuse every option
@iac
tm=120:gosub @gb:v=c:tn=1
if v=255 then @term
if v=250 then @subn
if v<251 or v>254 then @term
gosub @gb:op=c
if v=253 then co=255:gosub @put:co=252:gosub @put:co=op:gosub @put
if v=251 then co=255:gosub @put:co=254:gosub @put:co=op:gosub @put
goto @term
@subn
gosub @gb:if c>=0 and c<>240 then @subn
goto @term
'
@menu
print:print "{18} r recv  b recv-binary  s send  q quit {146}"
@mn1
get k$:if k$="" then @mn1
if k$="q" then @quit
if k$="r" then tx=1:gosub @recv:goto @term
if k$="b" then tx=0:gosub @recv:goto @term
if k$="s" then gosub @sendf
goto @term
'
' ---------------- ymodem ----------------
@crcinit
if ci then return
print "building crc table..."
for i=0 to 255:h=i:l=0
for j=1 to 8
x=h and 128:h=((h*2) and 255) or int(l/128):l=(l*2) and 255
if x then h=(h or 16)-(h and 16):l=(l or 33)-(l and 33)
next
th(i)=h:tl(i)=l:next:ci=1:return
' crc of b(a..a+n-1) -> ch cl
@crc
ch=0:cl=0:for i=a to a+n-1
x=(ch or b(i))-(ch and b(i)):ch=(cl or th(x))-(cl and th(x)):cl=tl(x)
next:return
'
' receive one packet: ty 1 data, 4 eot, 24 cancel, -1 bad
@getpk
tm=600:gosub @gx:ty=-1:if c<0 then return
if c=4 or c=24 then ty=c:return
if c<>1 and c<>2 then @junk
n=128:if c=2 then n=1024
' block, complement, data, crc hi, crc lo. this loop has to keep up with the
' line, so: one deadline per block, few constants, hot variables declared first
dl=ti+600+(n+4)*4:m=n+3
if sw then @pks
for i=0 to m
@pk1
get#4,a$:if a$="" then if (peek(pk) and e8) then if ti<dl then @pk1
if a$=ff$ then if tn then gosub @dbl
b(i)=asc(a$+nu$):next:if ti>=dl then return
goto @pkchk
@pks
for i=0 to m
@pks1
t=peek(ta):if t=peek(he) then poke cr,9:if ti<dl then @pks1
if t=peek(he) then return
a=peek(bf+t):poke ta,(t+1) and 255:if a=255 then if tn then gosub @dbls
b(i)=a:next
@pkchk
a=2:gosub @crc:if ch<>b(n+2) or cl<>b(n+3) then return
if b(0)+b(1)<>255 then return
bn=b(0):ty=1:return
' second half of a doubled 255
@dbl
get#4,a$:if a$="" then if (peek(pk) and e8) then if ti<dl then @dbl
a$=ff$:return
@dbls
t=peek(ta):if t=peek(he) then poke cr,9:if ti<dl then @dbls
if t<>peek(he) then poke ta,(t+1) and 255
a=255:return
' discard until the line is quiet
@junk
tm=60
@jk1
gosub @gb:if c>=0 then @jk1
return
'
@recv
gosub @crcinit
@rv0
er=0
@rv1
c=67:gosub @px:print "waiting for sender...":gosub @getpk
if ty=24 then @abort
if ty<>1 or bn<>0 then er=er+1:if er<10 then @rv1
if ty<>1 or bn<>0 then @abort
if b(2)=0 then c=6:gosub @px:print "transfer complete":return
nm$="":i=2
@rv2
if b(i)<>0 and i<n+2 then c=b(i):gosub @namec:i=i+1:goto @rv2
sz$="":i=i+1
@rv3
if b(i)>=48 and b(i)<=57 then sz$=sz$+chr$(b(i)):i=i+1:goto @rv3
sz=val(sz$):if sz$="" then sz=-1
p$=nm$:gosub @resolve
if nd<0 and pd>=0 then ty=2:gosub @mknode
if nd<1 then print "cannot create ";nm$:goto @abort
if ft(nd)<>2 then print "is a folder: ";nm$:goto @abort
wn=nd:n=nd:ap=0:gosub @wopen:gt=0:ex=1:er=0:eo=0
print "receiving ";nm$;sz:c=6:gosub @px:c=67:gosub @px
@rv4
gosub @getpk
if ty=4 then if eo=0 then eo=1:c=21:gosub @px:goto @rv4
if ty=4 then @rvend
if ty=24 then poke53297,0:close3:poke53297,tb:goto @abort
if ty<>1 then er=er+1:c=21:gosub @px:if er<10 then @rv4
if ty<>1 then poke53297,0:close3:poke53297,tb:goto @abort
if bn=((ex-1) and 255) then c=6:gosub @px:goto @rv4
if bn<>(ex and 255) then poke53297,0:close3:poke53297,tb:goto @abort
gosub @store:ex=ex+1:er=0:print ".";:c=6:gosub @px:goto @rv4
@rvend
poke53297,0:close3:poke53297,tb:c=6:gosub @px:print:print "saved";fz(wn);"bytes"
if sz>=0 then if gt<sz then print "warning: file is incomplete"
gosub @svfs:goto @rv0
' keep only the last path part of the name, converted to petscii
@namec
if c=47 then nm$="":return
if c=44 or c=58 or c=34 or c=42 then c=46
if len(nm$)<30 then nm$=nm$+chr$(tr(c))
return
' write the data of the current packet
@store
m=n:if sz>=0 then if gt+m>sz then m=sz-gt
gt=gt+m:if m<=0 then return
h$="":for i=2 to m+1:c=b(i):if tx=0 then h$=h$+chr$(c):goto @so1
if c=13 then @so2
if c=10 then h$=h$+chr$(13):goto @so1
h$=h$+chr$(tr(c))
@so1
if len(h$)>=40 then poke53297,0:print#3,h$;:poke53297,tb:fz(wn)=fz(wn)+len(h$):h$=""
@so2
next:if h$<>"" then poke53297,0:print#3,h$;:poke53297,tb:fz(wn)=fz(wn)+len(h$)
return
'
@abort
co=24:gosub @put:gosub @put:gosub @put
print:print "transfer aborted":goto @junk
'
' send a file as ymodem with 128 byte blocks
@sendf
input "file";nm$:if nm$="" then return
input "text mode (y/n)";h$:tx=-(h$<>"n")
p$=nm$:gosub @resolve:if nd<1 then print "no such file":return
if ft(nd)<>2 then print "not a file":return
f9=nd:gosub @crcinit:sz=fz(f9):bn=0
print "start the receiver (rb)...":gosub @wc:if ty then @abort
for i=2 to 129:b(i)=0:next:i=2
for x=1 to len(nm$(f9)):b(i)=rv(asc(mid$(nm$(f9),x,1))):i=i+1:next
i=i+1:h$=mid$(str$(sz),2)
for x=1 to len(h$):b(i)=asc(mid$(h$,x,1)):i=i+1:next
gosub @putpk:if ty then @abort
gosub @wc:if ty then @abort
n=f9:gosub @ropen:rm=sz
@sf1
if rm<=0 then @sf4
poke53297,0
for i=2 to 129
if rm<=0 then b(i)=26:goto @sf3
get#2,a$:rm=rm-1
b(i)=asc(a$+chr$(0)):if tx then b(i)=rv(b(i)):if b(i)=13 then b(i)=10
@sf3
next:poke53297,tb
bn=(bn+1) and 255:gosub @putpk:if ty then poke53297,0:close2:poke53297,tb:goto @abort
print ".";:goto @sf1
@sf4
poke53297,0:close2:poke53297,tb:tm=600
for q=1 to 5
c=4:gosub @px:gosub @gx:if c=6 then q=9
next
gosub @wc:if ty then @abort
for i=2 to 129:b(i)=0:next:bn=0:gosub @putpk:if ty then @abort
print:print "sent ";nm$:return
' wait for the receiver to ask with c
@wc
ty=0:tm=3600
@wc1
gosub @gx:if c=67 then return
if c<0 or c=24 then ty=1:return
goto @wc1
' send b(2..129) as block bn, wait for ack
@putpk
a=2:n=128:gosub @crc:er=0
@pp1
c=1:gosub @px:c=bn:gosub @px:c=255-bn:gosub @px
for i=2 to 129:c=b(i):gosub @px:next
c=ch:gosub @px:c=cl:gosub @px
tm=600
@pp2
gosub @gx:if c=6 then ty=0:return
if c=67 then @pp2
if c<>24 and er<5 then er=er+1:goto @pp1
ty=1:return
'
@quit
print "hanging up...":for i=1 to 70:next
if fd then gosub @svfs
' give the nmi vector back before the next program loads over our variables
if sw then poke cr,2:poke 792,71:poke 793,254
' closing the modem does a clr, so only constants after this
poke49154,0:poke53297,0:close15:close4:load"highway",8
'
@main
i=0:a$="":pk=663:e8=8:dl=0:ff$=chr$(255):nu$=chr$(0):tn=0:m=0
t=0:he=679:ta=680:bf=52992:cr=0:a=0:sw=-(peek(49155)=0)
' turbo stays off for the user port: the kernal's rs-232 is untested with it
tb=15:if sw=0 then tb=0
dim b(1029):gosub @fsinit:dim tr(255),rv(255),th(255),tl(255)
poke808,234:poke650,128:poke53297,0:open15,8,15:poke53297,tb:print "{14}{147}telnet - please wait..."
' character tables ascii<->petscii
for i=0 to 255:tr(i)=i:rv(i)=i:next
for i=65 to 90:tr(i)=i+128:rv(i+128)=i:tr(i+32)=i:rv(i)=i+32:next
tr(123)=179:rv(179)=123:tr(124)=221:rv(221)=124:tr(125)=171:rv(171)=125
tr(95)=164:rv(164)=95:tr(126)=168:rv(168)=126:tr(96)=39:rv(20)=8
gosub @ldfs:cd=peek(49153):sp=49156:gosub @sr:ar$=s$
gosub @arg:ho$=a$
gosub @arg:po$=a$:if po$="" then po$="23"
if sw then gosub @slinit
print "f7 = menu (transfers, quit)"
if ho$="" then print "no host: talking to the modem":goto @term
print "dialing ";ho$;":";po$:s$="atdt"+ho$+":"+po$:gosub @send:co=13:gosub @put
goto @term
