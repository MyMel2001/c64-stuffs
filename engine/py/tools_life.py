"""Health, kitchen, home, garage and calendar tools."""
import math
from toolgen import Tool, N, I, T, bnum, rnd

TOOLS = []


def add(cat):
    def f(*a, **k):
        t = Tool(*a, **k)
        t.cat = cat
        TOOLS.append(t)
        return t
    return f


health = add('Health')
cook = add('Kitchen')
home = add('Home and car')
cal = add('Time and dates')
LN10 = math.log(10)


def L10(x):
    return math.log(x) / LN10


# ------------------------------------------------------------------ health

health('body-fat', 'Body Fat',
       ['Body fat percentage from tape measures', '(US Navy method, centimetres).'],
       [I('SEX 1=MALE 2=FEMALE', 1, 1, 2), N('HEIGHT CM', 178, 100, 250), N('NECK CM', 38, 20, 80), N('WAIST CM', 90, 40, 200), N('HIP CM (WOMEN)', 100, 40, 200)],
       pre=['I=0:IF A=1 THEN I=495/(1.0324-.19077*LOG(D-C)/LOG(10)+.15456*LOG(B)/LOG(10))-450',
            'IF A=2 THEN I=495/(1.29579-.35004*LOG(D+E-C)/LOG(10)+.221*LOG(B)/LOG(10))-450',
            'J=I*0'],
       outs=[('BODY FAT PERCENT', 'I', lambda s, h, n, w, hp: 495 / (1.0324 - .19077 * L10(w - n) + .15456 * L10(h)) - 450 if s == 1 else 495 / (1.29579 - .35004 * L10(w + hp - n) + .221 * L10(h)) - 450, 'r2')],
       tests=[[2, 165, 32, 74, 98], [1, 185, 40, 100, 100]])
health.__self__ if False else None
TOOLS[-1].pre = TOOLS[-1].pre[:2]

health('ideal-weight', 'Ideal Weight',
       ['Four classic formulas for a healthy', 'weight from height.'],
       [I('SEX 1=MALE 2=FEMALE', 1, 1, 2), N('HEIGHT CM', 175, 120, 230)],
       pre=['I=(B/2.54-60):IF I<0 THEN I=0', 'J=B/2.54-60:IF J<0 THEN J=0'],
       outs=[('DEVINE KG', '(45.5+2.3*I)+(A=1)*4.5', lambda s, h: 45.5 + 2.3 * max(0, h / 2.54 - 60) + (4.5 if s == 1 else 0), 'r1'.replace('r1', 'r2')),
             ('ROBINSON KG', '(49+1.9*I)-(A=2)*3+(A=2)*.0', lambda s, h: 49 + 1.9 * max(0, h / 2.54 - 60) if s == 1 else 49 + 1.7 * max(0, h / 2.54 - 60), 'r2'),
             ('MILLER KG', '56.2+1.41*I', lambda s, h: 56.2 + 1.41 * max(0, h / 2.54 - 60) if s == 1 else 53.1 + 1.36 * max(0, h / 2.54 - 60), 'r2'),
             ('BMI 18.5 TO 25 KG', '18.5*(B/100)^2', lambda s, h: 18.5 * (h / 100) ** 2, 'r2')])
t = TOOLS[-1]
t.pre = ['I=B/2.54-60:IF I<0 THEN I=0', 'D=45.5+2.3*I:R=49+1.9*I:M=56.2+1.41*I', 'IF A=2 THEN D=D-4.5+0:R=49+1.7*I:M=53.1+1.36*I']
t.outs = [('DEVINE KG', 'D', lambda s, h: (50 if s == 1 else 45.5) + 2.3 * max(0, h / 2.54 - 60) if False else (45.5 + (4.5 if s == 1 else 0)) + 2.3 * max(0, h / 2.54 - 60), 'r2'),
          ('ROBINSON KG', 'R', lambda s, h: (49 + 1.9 * max(0, h / 2.54 - 60)) if s == 1 else (49 + 1.7 * max(0, h / 2.54 - 60)), 'r2'),
          ('MILLER KG', 'M', lambda s, h: (56.2 + 1.41 * max(0, h / 2.54 - 60)) if s == 1 else (53.1 + 1.36 * max(0, h / 2.54 - 60)), 'r2'),
          ('BMI 22 KG', '22*(B/100)^2', lambda s, h: 22 * (h / 100) ** 2, 'r2')]
t.pre = ['I=B/2.54-60:IF I<0 THEN I=0', 'D=45.5+2.3*I:IF A=1 THEN D=50+2.3*I', 'R=49+1.9*I:M=56.2+1.41*I', 'IF A=2 THEN R=49+1.7*I:M=53.1+1.36*I']
t.outs[0] = ('DEVINE KG', 'D', lambda s, h: (50 if s == 1 else 45.5) + 2.3 * max(0, h / 2.54 - 60), 'r2')
t.tests = [[2, 160], [1, 190], [2, 140], [1, 150]]

health('macro-split', 'Macro Split',
       ['Grams of carbs, protein and fat for a', 'calorie goal and a percentage split.'],
       [N('CALORIES', 2200, 0), N('CARB PERCENT', 45, 0, 100), N('PROTEIN PERCENT', 30, 0, 100), N('FAT PERCENT', 25, 0, 100)],
       guard=[('B+C+D<>100', 'THE PERCENTAGES MUST ADD UP TO 100')],
       outs=[('CARBS G', 'A*B/100/4', lambda c, b, p, f: c * b / 100 / 4, 'r2'),
             ('PROTEIN G', 'A*C/100/4', lambda c, b, p, f: c * p / 100 / 4, 'r2'),
             ('FAT G', 'A*D/100/9', lambda c, b, p, f: c * f / 100 / 9, 'r2')],
       tests=[[1800, 50, 20, 30], [3000, 40, 40, 20]])

health('calorie-deficit', 'Calorie Deficit',
       ['The daily deficit needed to lose weight', 'by a date, and whether that is sensible.'],
       [N('NOW KG', 85, 20, 400), N('GOAL KG', 78, 20, 400), N('WEEKS', 14, 1, 200)],
       pre=['I=(A-B)*7700/(C*7):J=(A-B)/C'],
       outs=[('DEFICIT PER DAY', 'I', lambda a, b, w: (a - b) * 7700 / (w * 7), 'r2'),
             ('KG PER WEEK', 'J', lambda a, b, w: (a - b) / w, 'r2'),
             ('PERCENT BODY WEIGHT WEEK', '100*J/A', lambda a, b, w: 100 * (a - b) / w / a, 'r2')],
       notes=['About 0.5 to 1 percent of body weight a week is usually seen as steady and safe.'],
       tests=[[70, 65, 10], [120, 100, 30], [60, 60, 5]])

health('blood-alcohol', 'Blood Alcohol',
       ['A rough estimate of blood alcohol from', 'the drinks (Widmark). Never drive after', 'drinking.'],
       [N('STANDARD DRINKS', 3, 0), N('BODY KG', 75, 30, 250), I('SEX 1=MALE 2=FEMALE', 1, 1, 2), N('HOURS SINCE FIRST', 2, 0)],
       pre=['I=.68:IF C=2 THEN I=.55', 'J=(A*10)/(B*1000*I)*100*1.0-D*.015:IF J<0 THEN J=0'],
       outs=[('ESTIMATE PERCENT', 'J', lambda a, b, c, h: max(0, a * 10 / (b * 1000 * (.68 if c == 1 else .55)) * 100 - h * .015), 'r4'),
             ('HOURS TO ZERO', 'J/.015', lambda a, b, c, h: max(0, a * 10 / (b * 1000 * (.68 if c == 1 else .55)) * 100 - h * .015) / .015, 'r2')],
       notes=['One standard drink is 10 g of alcohol. This is only an estimate and no safe limit to drive.'],
       tests=[[1, 60, 2, 0], [6, 90, 1, 3], [0, 70, 1, 1]])
TOOLS[-1].tests = [[1, 60, 2, 0], [6, 90, 1, 3], [0, 70, 1, 1]]

health('caffeine', 'Caffeine Left',
       ['How much caffeine is still in you after', 'some hours (half life about 5 hours).'],
       [N('MG DRUNK', 200, 0), N('HOURS AGO', 6, 0), N('HALF LIFE HOURS', 5, 1)],
       pre=['I=A*.5^(B/C)'],
       outs=[('MG LEFT', 'I', lambda a, h, l: a * .5 ** (h / l), 'r2'),
             ('PERCENT LEFT', '100*.5^(B/C)', lambda a, h, l: 100 * .5 ** (h / l), 'r2'),
             ('HOURS UNTIL UNDER 25MG', 'IF I>25 THEN 1', None, 'r2')],
       notes=['A cup of coffee has about 95 mg, tea 47 mg, an espresso 63 mg.'],
       tests=[[300, 0, 5], [100, 10, 6]])
t = TOOLS[-1]
t.pre = ['I=A*.5^(B/C):J=0:IF A>25 THEN J=C*LOG(A/25)/LOG(2)-B:IF J<0 THEN J=0']
t.outs[2] = ('HOURS TO UNDER 25 MG', 'J', lambda a, h, l: max(0, l * math.log2(a / 25) - h) if a > 25 else 0, 'r2')

health('race-predictor', 'Race Predictor',
       ['Predicts a race time from another one', '(Riegel formula, exponent 1.06).'],
       [N('KNOWN KM', 10, 0.1), N('KNOWN MINUTES', 50, 1), N('TARGET KM', 21.0975, 0.1)],
       pre=['I=B*(C/A)^1.06:J=INT(I/60):K=I-J*60'],
       outs=[('PREDICTED MINUTES', 'I', lambda a, b, c: b * (c / a) ** 1.06, 'r2'),
             ('HOURS', 'J', lambda a, b, c: math.floor(b * (c / a) ** 1.06 / 60), 'raw'),
             ('MINUTES', 'K', lambda a, b, c: b * (c / a) ** 1.06 - 60 * math.floor(b * (c / a) ** 1.06 / 60), 'r2'),
             ('PACE MIN PER KM', 'I/C', lambda a, b, c: b * (c / a) ** 1.06 / c, 'r2')],
       tests=[[5, 25, 42.195], [42.195, 240, 10]])

health('cooper-test', 'Cooper Test',
       ['Fitness from the distance run in twelve', 'minutes: the VO2 max estimate.'],
       [N('METRES IN 12 MIN', 2400, 0)],
       pre=['I=(A-504.9)/44.73'],
       outs=[('VO2 MAX', 'I', lambda d: (d - 504.9) / 44.73, 'r2'),
             ('KM PER HOUR', 'A*5/1000', lambda d: d * 5 / 1000, 'r2'),
             ('PACE MIN PER KM', '12/(A/1000)', lambda d: 12 / (d / 1000), 'r2')],
       guard=[('A<=0', 'RUN A DISTANCE FIRST')],
       tests=[[1800], [3200], [2750]])

health('steps-to-km', 'Steps To Km',
       ['Distance and calories from a step count.'],
       [I('STEPS', 10000, 0, 200000), N('HEIGHT CM', 172, 100, 230), N('WEIGHT KG', 70, 30, 250)],
       pre=['I=B*.415/100:J=A*I/1000'],
       outs=[('STRIDE M', 'I', lambda s, h, w: h * .415 / 100, 'r2'),
             ('KILOMETRES', 'J', lambda s, h, w: s * h * .415 / 100 / 1000, 'r2'),
             ('MILES', 'J/1.609344', lambda s, h, w: s * h * .415 / 100 / 1000 / 1.609344, 'r2'),
             ('CALORIES', '.57*C*J/1', lambda s, h, w: .57 * w * s * h * .415 / 100 / 1000, 'raw')])
t = TOOLS[-1]
t.outs[3] = ('CALORIES', 'INT(.57*C*J)', lambda s, h, w: math.floor(.57 * w * s * h * .415 / 100 / 1000), 'raw')
t.tests = [[5000, 160, 60], [15000, 190, 95]]

# ------------------------------------------------------------------ kitchen

cook('kitchen-measures', 'Kitchen Measures',
     ['Adds up cups, tablespoons and teaspoons', 'into millilitres and fluid ounces.'],
     [N('CUPS (US)', 1.5, 0), N('TABLESPOONS', 2, 0), N('TEASPOONS', 1, 0)],
     pre=['I=A*236.588+B*14.7868+C*4.92892'],
     outs=[('MILLILITRES', 'I', lambda a, b, c: a * 236.588 + b * 14.7868 + c * 4.92892, 'r1'.replace('r1', 'r2')),
           ('FLUID OUNCES', 'I/29.5735', lambda a, b, c: (a * 236.588 + b * 14.7868 + c * 4.92892) / 29.5735, 'r2'),
           ('METRIC CUPS (250)', 'I/250', lambda a, b, c: (a * 236.588 + b * 14.7868 + c * 4.92892) / 250, 'r2'),
           ('TOTAL TABLESPOONS', 'I/14.7868', lambda a, b, c: (a * 236.588 + b * 14.7868 + c * 4.92892) / 14.7868, 'r2')],
     tests=[[0, 0, 3], [4, 0, 0], [0.25, 3, 2]])

GAS = [(135, '1/4'), (150, '1/2'), (165, '1'), (180, '2'), (190, '3'), (205, '4'), (220, '5'), (230, '6'), (245, '7'), (260, '8'), (9999, '9')]


def _gas(c):
    for lim, g in GAS:
        if c < lim:
            return g
    return '9'


cook('oven-temp', 'Oven Temperature',
     ['Celsius, Fahrenheit, fan oven and the', 'nearest gas mark.'],
     [N('CELSIUS', 180, 0, 300)],
     init=['DIM G$(10),L(10):FOR I=0 TO 10:READ L(I),G$(I):NEXT I:RETURN',
           'DATA 135,1/4,150,1/2,165,1,180,2,190,3,205,4,220,5,230,6,245,7,260,8,9999,9'],
     calc=['PRINT "FAHRENHEIT: ";FNR(A*9/5+32)',
           'PRINT "FAN OVEN C: ";FNR(A-20)',
           'PRINT "FAN OVEN F: ";FNR((A-20)*9/5+32)',
           'FOR I=0 TO 10:IF A<L(I) THEN PRINT "GAS MARK: ";G$(I):RETURN',
           'NEXT I',
           'RETURN'],
     expect=lambda c: ['FAHRENHEIT: %s' % bnum(rnd(c * 9 / 5 + 32, 2)), 'FAN OVEN C: %s' % bnum(rnd(c - 20, 2)),
                       'FAN OVEN F: %s' % bnum(rnd((c - 20) * 9 / 5 + 32, 2)), 'GAS MARK: %s' % _gas(c)],
     tests=[[100], [150], [200], [250], [275]])

cook('roast-timer', 'Roast Timer',
     ['When to put the roast in so dinner is', 'ready on time, with a rest at the end.'],
     [N('WEIGHT KG', 2.4, 0.1), N('MINUTES PER KG', 50, 1), I('EXTRA MINUTES', 20, 0), I('REST MINUTES', 30, 0), I('DINNER HOUR (0-23)', 18, 0, 23), I('DINNER MINUTE', 30, 0, 59)],
     calc=['I=INT(A*B+C+.5):J=I+D',
           'PRINT "COOKING MINUTES: ";I',
           'PRINT "PLUS REST: ";J',
           'K=E*60+F-J:IF K<0 THEN K=K+1440',
           'PRINT "OVEN IN AT: ";MID$(STR$(100+INT(K/60)),3);":";MID$(STR$(100+K-INT(K/60)*60),3)',
           'K=E*60+F-D:IF K<0 THEN K=K+1440',
           'PRINT "OVEN OUT AT: ";MID$(STR$(100+INT(K/60)),3);":";MID$(STR$(100+K-INT(K/60)*60),3)',
           'RETURN'],
     expect=lambda w, pk, ex, rs, h, mn: (lambda i, j: ['COOKING MINUTES: %d' % i, 'PLUS REST: %d' % j,
                                                         'OVEN IN AT: %02d:%02d' % divmod((h * 60 + mn - j) % 1440, 60),
                                                         'OVEN OUT AT: %02d:%02d' % divmod((h * 60 + mn - rs) % 1440, 60)])(
         math.floor(w * pk + ex + .5), math.floor(w * pk + ex + .5) + rs),
     tests=[[1.5, 40, 10, 20, 12, 0], [5, 45, 30, 45, 2, 15]])

cook('baker-percent', 'Baker Percentages',
     ['Water, salt and yeast for a bread dough', 'from the flour weight.'],
     [N('FLOUR G', 500, 1), N('HYDRATION PERCENT', 70, 40, 120), N('SALT PERCENT', 2, 0, 10), N('YEAST PERCENT', 0.5, 0, 10)],
     outs=[('WATER G', 'A*B/100', lambda f, h, s, y: f * h / 100, 'r2'),
           ('SALT G', 'A*C/100', lambda f, h, s, y: f * s / 100, 'r2'),
           ('YEAST G', 'A*D/100', lambda f, h, s, y: f * y / 100, 'r2'),
           ('DOUGH G', 'A*(1+(B+C+D)/100)', lambda f, h, s, y: f * (1 + (h + s + y) / 100), 'r2')],
     tests=[[1000, 65, 1.8, 1], [350, 80, 2.2, 0.2]])

cook('coffee-ratio', 'Coffee Ratio',
     ['Coffee grounds for the water you use at', 'a chosen brew ratio.'],
     [N('WATER ML', 500, 1), N('WATER PER 1 G COFFEE', 16, 5, 30)],
     pre=['I=A/B'],
     outs=[('COFFEE G', 'I', lambda w, r: w / r, 'r2'),
           ('TABLESPOONS', 'I/5', lambda w, r: w / r / 5, 'r2'),
           ('STRENGTH PERCENT', '100/(B+1)', lambda w, r: 100 / (r + 1), 'r2')],
     tests=[[250, 15], [1000, 17.5]])

cook('pizza-dough', 'Pizza Dough',
     ['Flour, water, salt and yeast for a batch', 'of pizza balls.'],
     [I('PIZZAS', 4, 1, 50), N('BALL G', 250, 50, 600), N('HYDRATION PERCENT', 62, 50, 90), N('SALT PERCENT', 2.8, 0, 6), N('YEAST PERCENT', 0.2, 0, 3)],
     pre=['I=A*B/(1+(C+D+E)/100)'],
     outs=[('FLOUR G', 'I', lambda n, b, h, s, y: n * b / (1 + (h + s + y) / 100), 'r2'),
           ('WATER G', 'I*C/100', lambda n, b, h, s, y: n * b / (1 + (h + s + y) / 100) * h / 100, 'r2'),
           ('SALT G', 'I*D/100', lambda n, b, h, s, y: n * b / (1 + (h + s + y) / 100) * s / 100, 'r2'),
           ('YEAST G', 'I*E/100', lambda n, b, h, s, y: n * b / (1 + (h + s + y) / 100) * y / 100, 'r2')],
     tests=[[1, 200, 60, 3, 0.1], [12, 280, 70, 2.5, 0.3]])

cook('pan-scaler', 'Pan Scaler',
     ['How much to scale a recipe when you', 'change the baking pan.'],
     [I('OLD SHAPE 1=ROUND 2=SQUARE', 1, 1, 2), N('OLD SIZE CM', 23, 5, 100), I('NEW SHAPE 1=ROUND 2=SQUARE', 2, 1, 2), N('NEW SIZE CM', 20, 5, 100)],
     pre=['I=B*B:IF A=1 THEN I=3.14159265*B*B/4', 'J=D*D:IF C=1 THEN J=3.14159265*D*D/4'],
     outs=[('OLD AREA CM2', 'I', lambda a, b, c, d: PI4(b) if a == 1 else b * b, 'r2'),
           ('NEW AREA CM2', 'J', lambda a, b, c, d: PI4(d) if c == 1 else d * d, 'r2'),
           ('SCALE RECIPE BY', 'J/I', lambda a, b, c, d: (PI4(d) if c == 1 else d * d) / (PI4(b) if a == 1 else b * b), 'r4')],
     tests=[[1, 20, 1, 26], [2, 30, 2, 20]])


def PI4(x):
    return math.pi * x * x / 4


cook('brine-calc', 'Brine Calculator',
     ['Salt for a brine of a chosen strength,', 'by weight of the water.'],
     [N('WATER LITRES', 2, 0.01), N('SALT PERCENT', 6, 0.1, 26)],
     pre=['I=A*1000*B/100'],
     outs=[('SALT G', 'I', lambda w, s: w * 1000 * s / 100, 'r2'),
           ('TABLESPOONS TABLE SALT', 'I/17', lambda w, s: w * 1000 * s / 100 / 17, 'r2'),
           ('TOTAL WEIGHT G', 'A*1000+I', lambda w, s: w * 1000 + w * 1000 * s / 100, 'r2')],
     tests=[[1, 3.5], [5, 10]])

cook('nutrition-serving', 'Nutrition Serving',
     ['Calories and macros of a serving from', 'the label values per 100 g.'],
     [N('SERVING G', 45, 0), N('KCAL PER 100G', 389, 0), N('PROTEIN PER 100G', 17.2, 0), N('CARBS PER 100G', 66.3, 0), N('FAT PER 100G', 6.9, 0)],
     pre=['I=A/100'],
     outs=[('KCAL', 'I*B', lambda s, k, p, c, f: s / 100 * k, 'r2'),
           ('PROTEIN G', 'I*C', lambda s, k, p, c, f: s / 100 * p, 'r2'),
           ('CARBS G', 'I*D', lambda s, k, p, c, f: s / 100 * c, 'r2'),
           ('FAT G', 'I*E', lambda s, k, p, c, f: s / 100 * f, 'r2')],
     notes=['The defaults are rolled oats.'],
     tests=[[100, 52, 0.3, 14, 0.2], [30, 884, 0, 0, 100]])

cook('brew-abv', 'Brew ABV',
     ['Alcohol by volume from the gravity before', 'and after fermenting.'],
     [N('ORIGINAL GRAVITY', 1.055, 0.99, 1.2), N('FINAL GRAVITY', 1.012, 0.97, 1.2)],
     pre=['I=(A-B)*131.25'],
     outs=[('ABV PERCENT', 'I', lambda o, f: (o - f) * 131.25, 'r2'),
           ('ATTENUATION PERCENT', '100*(A-B)/(A-1)', lambda o, f: 100 * (o - f) / (o - 1), 'r2'),
           ('CALORIES PER 330 ML', '3.3*(6.9*(I/.79)+4*(.1808*A*0+(B-1)*1000*.25+.0))', None, 'r2')],
     tests=[[1.040, 1.008], [1.085, 1.020]])
t = TOOLS[-1]
t.outs = t.outs[:2] + [('POINTS', '(A-1)*1000', lambda o, f: (o - 1) * 1000, 'r2')]
t.guard = [('A<=1', 'THE ORIGINAL GRAVITY IS TOO LOW')]

# ------------------------------------------------------------------ home and car

PI = math.pi

home('tire-compare', 'Tyre Compare',
     ['Diameter of two tyre sizes (like 205/55', 'R16) and what the speedometer says.'],
     [I('WIDTH MM 1', 205, 100, 400), I('ASPECT 1', 55, 20, 90), I('RIM INCH 1', 16, 10, 28), I('WIDTH MM 2', 225, 100, 400), I('ASPECT 2', 50, 20, 90), I('RIM INCH 2', 17, 10, 28)],
     pre=['I=C*25.4+2*A*B/100:J=F*25.4+2*D*E/100'],
     outs=[('DIAMETER 1 MM', 'I', lambda a, b, c, d, e, f: c * 25.4 + 2 * a * b / 100, 'r1'.replace('r1', 'r2')),
           ('DIAMETER 2 MM', 'J', lambda a, b, c, d, e, f: f * 25.4 + 2 * d * e / 100, 'r2'),
           ('CIRCUMFERENCE 2 MM', '3.14159265*J', lambda a, b, c, d, e, f: PI * (f * 25.4 + 2 * d * e / 100), 'r2'),
           ('DIFFERENCE PERCENT', '100*(J/I-1)', lambda a, b, c, d, e, f: 100 * ((f * 25.4 + 2 * d * e / 100) / (c * 25.4 + 2 * a * b / 100) - 1), 'r2'),
           ('REAL SPEED AT 100', '100*J/I', lambda a, b, c, d, e, f: 100 * (f * 25.4 + 2 * d * e / 100) / (c * 25.4 + 2 * a * b / 100), 'r2')],
     tests=[[195, 65, 15, 205, 55, 16], [255, 35, 19, 245, 40, 18]])

home('bike-gears', 'Bike Gears',
     ['Gear inches, development and speed for', 'a chainring and sprocket.'],
     [I('CHAINRING TEETH', 50, 10, 80), I('SPROCKET TEETH', 17, 5, 60), N('WHEEL DIAMETER MM', 680, 300, 800), N('CADENCE RPM', 90, 1, 200)],
     pre=['I=A/B:J=I*C/25.4:K=I*3.14159265*C/1000'],
     outs=[('GEAR RATIO', 'I', lambda a, b, c, d: a / b, 'r2'),
           ('GEAR INCHES', 'J', lambda a, b, c, d: a / b * c / 25.4, 'r2'),
           ('METRES PER PEDAL TURN', 'K', lambda a, b, c, d: a / b * PI * c / 1000, 'r2'),
           ('KM PER HOUR', 'K*D*.06', lambda a, b, c, d: a / b * PI * c / 1000 * d * .06, 'r2')],
     tests=[[34, 28, 680, 70], [52, 11, 700, 100]])

home('brick-count', 'Brick Count',
     ['Bricks and mortar for a wall, with waste.'],
     [N('WALL LENGTH M', 6, 0.1), N('WALL HEIGHT M', 2.4, 0.1), N('BRICK LENGTH MM', 215, 20), N('BRICK HEIGHT MM', 65, 20), N('MORTAR JOINT MM', 10, 0, 30), N('WASTE PERCENT', 5, 0, 50)],
     pre=['I=(C+E)/1000:J=(D+E)/1000:K=A*B/(I*J)'],
     outs=[('BRICKS PER M2', '1/(I*J)', lambda l, h, bl, bh, j, w: 1 / ((bl + j) / 1000 * (bh + j) / 1000), 'r2'),
           ('BRICKS', 'INT(K+.99)', lambda l, h, bl, bh, j, w: math.ceil(l * h / ((bl + j) / 1000 * (bh + j) / 1000) - 0.01), 'raw'),
           ('WITH WASTE', 'INT(K*(1+F/100)+.99)', lambda l, h, bl, bh, j, w: math.ceil(l * h / ((bl + j) / 1000 * (bh + j) / 1000) * (1 + w / 100) - 0.01), 'raw'),
           ('WALL AREA M2', 'A*B', lambda l, h, bl, bh, j, w: l * h, 'r2')],
     tests=[[3, 1, 215, 65, 10, 10], [10, 2, 190, 90, 12, 0]])

home('roof-pitch', 'Roof Pitch',
     ['Angle, rafter length and surface area', 'factor of a roof from rise and run.'],
     [N('RISE', 4, 0), N('RUN', 12, 0.01), N('SPAN M', 8, 0.1), N('LENGTH M', 10, 0.1)],
     pre=['I=ATN(A/B)*180/3.14159265:J=SQR(A*A+B*B)/B'],
     outs=[('ANGLE', 'I', lambda r, u, s, l: math.degrees(math.atan(r / u)), 'r2'),
           ('PITCH', 'A/B*12', lambda r, u, s, l: r / u * 12, 'r2'),
           ('AREA FACTOR', 'J', lambda r, u, s, l: math.sqrt(r * r + u * u) / u, 'r4'),
           ('RAFTER M', 'C/2*J', lambda r, u, s, l: s / 2 * math.sqrt(r * r + u * u) / u, 'r2'),
           ('ROOF AREA M2', 'C*D*J', lambda r, u, s, l: s * l * math.sqrt(r * r + u * u) / u, 'r2')],
     notes=['Pitch is the rise in 12 units of run. Area is both sides of a gable roof.'],
     tests=[[6, 12, 6, 6], [12, 12, 10, 12], [0, 12, 4, 4]])

home('btu-room', 'Air Conditioner Size',
     ['Cooling power for a room from its size,', 'sun and the people in it.'],
     [N('FLOOR AREA M2', 25, 1), N('CEILING HEIGHT M', 2.5, 2), I('PEOPLE', 2, 0, 50), I('SUNNY 1=NO 2=YES', 1, 1, 2)],
     pre=['I=A*B*140+C*600:IF D=2 THEN I=I*1.1'],
     outs=[('WATTS', 'I', lambda a, h, p, s: (a * h * 140 + p * 600) * (1.1 if s == 2 else 1), 'int'),
           ('BTU PER HOUR', 'I*3.412', lambda a, h, p, s: (a * h * 140 + p * 600) * (1.1 if s == 2 else 1) * 3.412, 'int'),
           ('KILOWATTS', 'I/1000', lambda a, h, p, s: (a * h * 140 + p * 600) * (1.1 if s == 2 else 1) / 1000, 'r2')],
     tests=[[12, 2.4, 1, 2], [60, 3, 10, 1]])

home('deck-boards', 'Deck Boards',
     ['Boards and screws for a deck.'],
     [N('DECK LENGTH M', 4.8, 0.1), N('DECK WIDTH M', 3.6, 0.1), N('BOARD WIDTH MM', 140, 20), N('GAP MM', 5, 0, 20), N('BOARD LENGTH M', 2.4, 0.5), N('WASTE PERCENT', 10, 0, 50)],
     pre=['I=INT(B*1000/(C+D)+.99):J=INT(A/E+.99):K=INT(I*J*(1+F/100)+.99)'],
     outs=[('ROWS OF BOARDS', 'I', lambda l, w, bw, g, bl, wa: math.ceil(w * 1000 / (bw + g) - 0.01), 'raw'),
           ('BOARDS PER ROW', 'J', lambda l, w, bw, g, bl, wa: math.ceil(l / bl - 0.01), 'raw'),
           ('BOARDS WITH WASTE', 'K', lambda l, w, bw, g, bl, wa: math.ceil(math.ceil(w * 1000 / (bw + g) - 0.01) * math.ceil(l / bl - 0.01) * (1 + wa / 100) - 0.01), 'raw'),
           ('SCREWS', 'K*2*INT(E/.4+1)*0+I*J*INT(A/E*0+E/.4+1)*2', None, 'raw')],
     tests=[[3, 2, 120, 4, 3, 0], [6, 4.2, 90, 6, 2.4, 15]])
t = TOOLS[-1]
t.outs[3] = ('SCREWS', 'I*J*(INT(E*2.5+.01)+1)*2', lambda l, w, bw, g, bl, wa: math.ceil(w * 1000 / (bw + g) - 0.01) * math.ceil(l / bl - 0.01) * (math.floor(bl * 2.5 + .01) + 1) * 2, 'raw')

home('fence-posts', 'Fence Posts',
     ['Posts, panels and rails for a straight', 'fence.'],
     [N('FENCE LENGTH M', 30, 1), N('POST SPACING M', 1.8, 0.3), I('RAILS PER PANEL', 3, 1, 6)],
     pre=['I=INT(A/B+.99):J=I+1'],
     outs=[('PANELS', 'I', lambda l, s, r: math.ceil(l / s - 0.01), 'raw'),
           ('POSTS', 'J', lambda l, s, r: math.ceil(l / s - 0.01) + 1, 'raw'),
           ('RAILS', 'I*C', lambda l, s, r: math.ceil(l / s - 0.01) * r, 'raw'),
           ('GAP LEFT OVER M', 'I*B-A', lambda l, s, r: math.ceil(l / s - 0.01) * s - l, 'r2')],
     tests=[[9, 3, 2], [47.5, 2.4, 4]])

home('engine-size', 'Engine Size',
     ['Displacement and compression ratio of', 'an engine from bore and stroke.'],
     [N('BORE MM', 86, 10), N('STROKE MM', 86, 10), I('CYLINDERS', 4, 1, 16), N('CHAMBER CC (EACH)', 45, 1)],
     pre=['I=3.14159265/4*(A/10)^2*(B/10):J=I*C'],
     outs=[('CC PER CYLINDER', 'I', lambda b, s, n, c: PI / 4 * (b / 10) ** 2 * (s / 10), 'r2'),
           ('TOTAL CC', 'J', lambda b, s, n, c: PI / 4 * (b / 10) ** 2 * (s / 10) * n, 'r2'),
           ('LITRES', 'J/1000', lambda b, s, n, c: PI / 4 * (b / 10) ** 2 * (s / 10) * n / 1000, 'r2'),
           ('CUBIC INCHES', 'J/16.387064', lambda b, s, n, c: PI / 4 * (b / 10) ** 2 * (s / 10) * n / 16.387064, 'r2'),
           ('COMPRESSION RATIO', '(I+D)/D', lambda b, s, n, c: (PI / 4 * (b / 10) ** 2 * (s / 10) + c) / c, 'r2')],
     tests=[[67, 66, 3, 38], [102, 90, 8, 60]])

home('torque-power', 'Torque And Power',
     ['Engine power from torque and revs, in', 'kilowatts and horsepower.'],
     [N('TORQUE NM', 320, 0), N('RPM', 4000, 1)],
     pre=['I=A*B*2*3.14159265/60000'],
     outs=[('KILOWATTS', 'I', lambda t, r: t * r * 2 * PI / 60000, 'r2'),
           ('HORSEPOWER', 'I*1.34102', lambda t, r: t * r * 2 * PI / 60000 * 1.34102, 'r2'),
           ('METRIC PS', 'I*1.35962', lambda t, r: t * r * 2 * PI / 60000 * 1.35962, 'r2'),
           ('TORQUE LB FT', 'A*.737562', lambda t, r: t * .737562, 'r2')],
     tests=[[100, 6000], [600, 1800], [12, 15000]])

home('stopping-distance', 'Stopping Distance',
     ['Reaction and braking distance for a', 'speed, with a road grip factor.'],
     [N('SPEED KM/H', 100, 1), N('REACTION SECONDS', 1.5, 0), N('GRIP (DRY .7 WET .4 ICE .1)', 0.7, 0.05, 1.2)],
     pre=['I=A/3.6:J=I*B:K=I*I/(2*C*9.80665)'],
     outs=[('REACTION M', 'J', lambda v, r, g: v / 3.6 * r, 'r2'),
           ('BRAKING M', 'K', lambda v, r, g: (v / 3.6) ** 2 / (2 * g * 9.80665), 'r2'),
           ('TOTAL M', 'J+K', lambda v, r, g: v / 3.6 * r + (v / 3.6) ** 2 / (2 * g * 9.80665), 'r2'),
           ('CAR LENGTHS (4.5M)', '(J+K)/4.5', lambda v, r, g: (v / 3.6 * r + (v / 3.6) ** 2 / (2 * g * 9.80665)) / 4.5, 'r2')],
     tests=[[50, 1, 0.4], [130, 2, 0.1], [30, 0.75, 0.8]])

