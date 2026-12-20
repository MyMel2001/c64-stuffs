10 print "squares"
20 for i=1 to 4
30 print i;" ";i*i
40 next i
50 a$="com"+"ix":print left$(a$,3);len(a$)
60 gosub 100
70 if i>4 then print "done"
80 end
100 dim q(5):q(2)=7:print q(2)^2
110 return
