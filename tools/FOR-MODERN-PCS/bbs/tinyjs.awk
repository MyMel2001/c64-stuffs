# tinyjs.awk - comix64's tinyjs (a small JavaScript subset) in plain awk, for comixsh.sh.
#
# Compiles to stack code, then runs it. Works on BSD awk, gawk and mawk.
#
# Sandboxed: no system(), no pipes, and it never opens a file. It prints one request
# per line for "js_host" in comixsh.sh, which does the work and may answer on stdin:
#   O text   print a line           P text   print without a new line
#   I prompt read a line            -> the line
#   E path   does it exist?         -> 1 or 0
#   R path   read a file            -> "+line" for each line, then "." ("!" = failed)
#   W path   then an escaped line of content: write a file -> 1 or 0
#   X code   finished
#
# ENVIRON: JSMODE file|code|repl, JSARG the file name or code. MAXSTEPS, MAXOUT limit a run.
#
# A value is one string: u undefined, l null, b0 b1, n<number>, s<text>, o<object>,
# f<code address>, B<name>:<value it belongs to> for a built-in function.

BEGIN {
  CONVFMT = "%.17g"
  if (MAXSTEPS == "") MAXSTEPS = 5000000
  if (MAXOUT == "") MAXOUT = 200000
  MAXCODE = 20000; MAXSTR = 16384; MAXOBJ = 2000; MAXPROP = 4000
  MAXVARS = 4000; MAXDEPTH = 200; MAXNEST = 60; MAXMOD = 20
  srand()
  for (i = 32; i < 127; i++) ORD[sprintf("%c", i)] = i
  ORD["\n"] = 10; ORD["\t"] = 9
  n = split("|| && == != === !== < > <= >= + - * / %", t, " ")
  split("1 2 3 3 3 3 4 4 4 4 5 5 6 6 6", u, " ")
  for (i = 1; i <= n; i++) PRIO[t[i]] = u[i]
  n = split("== != <= >= && || ++ -- += -= *= /=", t, " ")
  for (i = 1; i <= n; i++) TWO[t[i]] = 1
  n = split("indexOf substring charAt charCodeAt toUpperCase toLowerCase", t, " ")
  for (i = 1; i <= n; i++) STRM[t[i]] = 1
  n = split("push pop join indexOf", t, " ")
  for (i = 1; i <= n; i++) ARRM[t[i]] = 1
  FP = PC = NM = NOBJ = NPROP = NVARS = FUNCS = ERR = 0      # they are array indexes too
  o = newobj(0); setprop(o, "log", "Blog:"); declare("console", "o" o)
  o = newobj(0); n = split("floor abs random sqrt", t, " ")
  for (i = 1; i <= n; i++) setprop(o, t[i], "B" t[i] ":")
  declare("Math", "o" o)
  o = newobj(0); n = split("readFileSync writeFileSync existsSync", t, " ")
  for (i = 1; i <= n; i++) setprop(o, t[i], "B" t[i] ":")
  declare("$fs", "o" o)
  declare("print", "Blog:"); declare("String", "BString:")
  declare("Number", "BNumber:"); declare("input", "Binput:")

  if (ENVIRON["JSMODE"] == "repl") { repl(); finish(0) }
  if (ENVIRON["JSMODE"] == "code") { NL = 1; SRC[1] = ENVIRON["JSARG"] }
  else source(ENVIRON["JSARG"])
  if (!ERR) { compile(); emit("HALT", 0); modules(0) }
  if (!ERR) run(0)
  finish(ERR)
}

# ---------------------------------------------------------------- talking to the host
function finish(code) { printf "X%d\n", code; fflush(); exit }
function ask(msg,   r) {
  printf "%s\n", msg; fflush()
  if ((getline r) <= 0) exit
  return r
}
function show(kind, s) {
  OUTBYTES += length(s) + 1
  if (OUTBYTES > MAXOUT) { fail("output limit exceeded"); return }
  gsub(/\t/, "    ", s); gsub(/[[:cntrl:]]/, "", s)
  printf "%s%s\n", kind, s; fflush()
}
function show_lines(s, last,   n, i, p) {     # last: O ends with a new line, P does not
  n = split(s, p, "\n")
  for (i = 1; i < n && !ERR; i++) show("O", p[i])
  if (!ERR) show(last, n ? p[n] : "")
}
function clean(s) { gsub(/[[:cntrl:]]/, "?", s); return s }
function fail(m) {
  if (ERR) return
  ERR = 1; TT = 0; TK = ""
  m = clean(m)
  printf "O\nOerror: %s\nOline %d\n", substr(m, 1, 200), (RUNNING ? CL[IP] : LI)
  fflush()
}
# Reads file f into IN[1..n]; -1 if it cannot be read, -2 if longer than max bytes
function fetch(f, max,   r, n, b) {
  n = 0; b = 0
  r = ask("R" clean(f))
  while (substr(r, 1, 1) == "+") {
    b += length(r)
    if (b <= max) IN[++n] = substr(r, 2)
    if ((getline r) <= 0) exit
  }
  return r == "!" ? -1 : (b > max ? -2 : n)
}
function source(f,   i) {
  NL = fetch(f, 65536)
  if (NL < 0) { LI = 0; fail((NL == -1 ? "no such file: " : "program too big: ") f); NL = 0; return }
  for (i = 1; i <= NL; i++) SRC[i] = IN[i]
}

# ---------------------------------------------------------------- lexer
# Next token -> TK, TT: 0 end, 1 number, 2 string, 3 name, 4 symbol
function nx(   s, k, c, q) {
  if (ERR) { TT = 0; TK = ""; return }
  for (;;) {
    if (LI > NL) { TT = 0; TK = ""; return }
    s = SRC[LI]
    if (CI > length(s)) { LI++; CI = 1; continue }
    k = substr(s, CI, 1); c = substr(s, CI, 2)
    if (INCOMMENT) { if (c == "*/") { INCOMMENT = 0; CI += 2 } else CI++; continue }
    if (k == " " || k == "\t" || k == "\r") { CI++; continue }
    if (c == "//") { LI++; CI = 1; continue }
    if (c == "/*") { INCOMMENT = 1; CI += 2; continue }
    break
  }
  TK = ""
  if (k ~ /[0-9]/) {
    TT = 1
    while ((k = substr(s, CI, 1)) ~ /[0-9.]/ && k != "") { TK = TK k; CI++ }
    return
  }
  if (k ~ /[A-Za-z_$]/) {
    TT = 3
    while ((k = substr(s, CI, 1)) ~ /[A-Za-z0-9_$]/ && k != "") { TK = TK k; CI++ }
    return
  }
  if (k == "\"" || k == "'") {
    TT = 2; q = k; CI++
    for (;;) {
      if (CI > length(s)) { fail("unterminated string"); return }
      k = substr(s, CI++, 1)
      if (k == q) return
      if (k == "\\") {
        k = substr(s, CI++, 1)
        if (k == "n") k = "\n"
        else if (k == "t") k = "\t"
      }
      TK = TK k
    }
  }
  TT = 4; TK = k; CI++
  if (c in TWO) { TK = c; CI++ }
  if ((TK == "==" || TK == "!=") && substr(s, CI, 1) == "=") { TK = TK "="; CI++ }
}
function sym(s) { return TT == 4 && TK == s }
function expect(s) {
  if (!sym(s)) { fail("expected " s " got " (TT ? TK : "the end")); return }
  nx()
}
function semi() { if (sym(";")) nx() }

# ---------------------------------------------------------------- compiler
function emit(o, a) {
  if (PC >= MAXCODE) { fail("program too big"); return }
  CO[PC] = o; CA[PC] = a; CL[PC] = LI; PC++
}
function deeper() { if (++NEST > MAXNEST) fail("too deeply nested") }

function compile() {
  LI = 1; CI = 1; INCOMMENT = 0; LD = 0; BN = 0; NEST = 0
  nx()
  while (TT && !ERR) stmt()
}

# The code just emitted reads a variable or a property: turn it into a target.
# Returns the variable's name, or "" for a property (object and key stay stacked).
function target(m,   o, a) {
  o = PC ? CO[PC - 1] : ""
  if (o != "GET" && o != "PROP") { fail(m); return "" }
  a = CA[PC - 1]; PC--
  return o == "GET" ? a : ""
}
function reread(v) { if (v != "") emit("GET", v); else { emit("DUP2", 0); emit("PROP", 0) } }
function assign(v) { if (v != "") emit("SET", v); else emit("SETPROP", 0) }

function expr(   op, v) {
  if (ERR) return
  deeper()
  binary(1)
  if (TT == 4 && (TK == "=" || TK == "+=" || TK == "-=" || TK == "*=" || TK == "/=")) {
    op = TK; v = target("bad assignment")
    if (op != "=") reread(v)
    nx(); expr()
    if (op != "=") emit(substr(op, 1, 1), 0)
    assign(v)
  }
  NEST--
}
function binary(min,   op, p, at) {
  unary()
  while (!ERR && TT == 4 && (TK in PRIO) && PRIO[TK] >= min) {
    op = TK; p = PRIO[op]; at = PC
    if (op == "&&" || op == "||") emit(op, 0)
    nx(); binary(p + 1)
    if (op == "&&" || op == "||") CA[at] = PC
    else emit(op, 0)
  }
}
function unary(   op, v) {
  if (ERR) return
  if ((TT == 4 && (TK == "!" || TK == "-")) || (TT == 3 && TK == "typeof")) {
    op = TK; deeper(); nx(); unary(); NEST--
    emit(op == "-" ? "NEG" : op, 0)
    return
  }
  if (TT == 4 && (TK == "++" || TK == "--")) {
    op = substr(TK, 1, 1)
    nx(); postfix(); v = target("bad ++")
    reread(v); emit("CONST", "n1"); emit(op, 0); assign(v)
    return
  }
  postfix()
}
function postfix(   n, op, v) {
  primary()
  while (!ERR && TT == 4) {
    if (TK == "(") {
      nx(); n = 0
      while (!ERR && !sym(")")) { expr(); n++; if (sym(",")) nx(); else break }
      expect(")"); emit("CALL", n)
    }
    else if (TK == "[") { nx(); expr(); expect("]"); emit("PROP", 0) }
    else if (TK == ".") {
      nx(); if (TT != 3) { fail("name expected"); return }
      emit("CONST", "s" TK); emit("PROP", 0); nx()
    }
    else if (TK == "++" || TK == "--") {
      op = substr(TK, 1, 1); nx(); v = target("bad ++")
      reread(v); emit("NUM", 0)
      if (v != "") { emit("DUP", 0); emit("CONST", "n1"); emit(op, 0); emit("SET", v); emit("POP", 0) }
      else {                                # new value minus the step is the old one
        emit("CONST", "n1"); emit(op, 0); emit("SETPROP", 0)
        emit("CONST", "n1"); emit(op == "+" ? "-" : "+", 0)
      }
    }
    else return
  }
}
function primary(   n) {
  if (ERR) return
  if (TT == 1) { emit("CONST", "n" (TK + 0)); nx(); return }
  if (TT == 2) { emit("CONST", "s" TK); nx(); return }
  if (TT == 3) {
    if      (TK == "undefined") emit("CONST", "u")
    else if (TK == "null")      emit("CONST", "l")
    else if (TK == "true")      emit("CONST", "b1")
    else if (TK == "false")     emit("CONST", "b0")
    else if (TK == "function")  { nx(); body(); return }
    else if (TK == "require")   { requires(); return }
    else emit("GET", TK)
    nx(); return
  }
  if (sym("(")) { nx(); expr(); expect(")"); return }
  if (sym("[")) {
    nx(); n = 0
    while (!ERR && !sym("]")) { expr(); n++; if (sym(",")) nx(); else break }
    expect("]"); emit("ARRAY", n); return
  }
  if (sym("{")) {
    nx(); n = 0
    while (!ERR && !sym("}")) {
      if (TT < 1 || TT > 3) { fail("bad object key"); return }
      emit("CONST", "s" TK); nx(); expect(":"); expr(); n++
      if (sym(",")) nx(); else break
    }
    expect("}"); emit("OBJECT", n); return
  }
  fail("unexpected " (TT ? TK : "end"))
}
function requires(   f, i) {
  nx(); expect("(")
  if (TT != 2) { fail("require needs a string"); return }
  f = TK; nx(); expect(")")
  if (f == "fs") { emit("GET", "$fs"); return }
  sub(/^\.\//, "", f)
  if (f !~ /\.js$/) f = f ".js"
  for (i = 0; i < NM; i++) if (MN[i] == f) break
  if (i == NM) {
    if (NM >= MAXMOD) { fail("too many modules"); return }
    MN[NM++] = f
  }
  emit("REQUIRE", i)
}
# A function. The current token is "(". Layout: JMP past, ENTER n, PARAM..., code
function body(   jump, entry, n, ld) {
  deeper()
  jump = PC; emit("JMP", 0)
  entry = PC; emit("ENTER", 0); n = 0
  expect("(")
  while (!ERR && TT == 3) { emit("PARAM", TK); n++; nx(); if (sym(",")) nx(); else break }
  CA[entry] = n
  expect(")")
  if (!ERR && !sym("{")) fail("expected {")
  ld = LD; LD = 0; stmt(); LD = ld
  emit("CONST", "u"); emit("RETURN", 0)
  CA[jump] = PC; FUNCS++
  emit("CONST", "f" entry)
  NEST--
}

function stmt() { if (!ERR && TT) { deeper(); stmt1(); NEST-- } }
function stmt1(   v, j, k, top, incr) {
  if (sym("{")) {
    nx()
    while (!ERR && TT && !sym("}")) stmt()
    expect("}"); return
  }
  if (sym(";")) { nx(); return }
  if (TT == 3) {
    if (TK == "var" || TK == "let" || TK == "const") {
      do {
        nx(); if (TT != 3) { fail("name expected"); return }
        v = TK; nx()
        if (sym("=")) { nx(); expr() } else emit("CONST", "u")
        emit("VAR", v)
      } while (!ERR && sym(","))
      semi(); return
    }
    if (TK == "function") {
      nx(); if (TT != 3) { fail("name expected"); return }
      v = TK; nx(); body(); emit("VAR", v); return
    }
    if (TK == "if") {
      nx(); expect("("); expr(); expect(")")
      j = PC; emit("JZ", 0); stmt()
      if (TT == 3 && TK == "else") {
        k = PC; emit("JMP", 0); CA[j] = PC
        nx(); stmt(); CA[k] = PC
      }
      else CA[j] = PC
      return
    }
    if (TK == "while") {
      nx(); expect("("); top = PC; expr(); expect(")")
      j = PC; emit("JZ", 0)
      LD++; stmt(); emit("JMP", top); CA[j] = PC; loop_end(top); return
    }
    if (TK == "for") {
      nx(); expect("(")
      if (TT == 3 && (TK == "var" || TK == "let" || TK == "const")) stmt()
      else { if (!sym(";")) { expr(); emit("POP", 0) }; expect(";") }
      top = PC
      if (sym(";")) emit("CONST", "b1"); else expr()
      expect(";")
      j = PC; emit("JZ", 0); k = PC; emit("JMP", 0); incr = PC
      if (!sym(")")) { expr(); emit("POP", 0) }
      expect(")"); emit("JMP", top); CA[k] = PC
      LD++; stmt(); emit("JMP", incr); CA[j] = PC; loop_end(incr); return
    }
    if (TK == "return") {
      nx()
      if (!TT || sym(";") || sym("}")) emit("CONST", "u"); else expr()
      emit("RETURN", 0); semi(); return
    }
    if (TK == "break" || TK == "continue") {
      if (LD == 0) { fail("bad " TK); return }
      BD[BN] = LD; BX[BN] = PC; BY[BN] = (TK == "continue"); BN++
      emit("JMP", 0); nx(); semi(); return
    }
  }
  expr(); emit(REPL && LD == 0 && NEST == 1 ? "SHOW" : "POP", 0); semi()
}
function loop_end(again) {                    # patch the loop's breaks and continues
  while (BN > 0 && BD[BN - 1] == LD) { BN--; CA[BX[BN]] = BY[BN] ? again : PC }
  LD--
}
function modules(from,   i) {                 # NM grows while modules require others
  for (i = from; i < NM && !ERR; i++) {
    source(MN[i]); if (ERR) return
    MP[i] = PC; compile()
    emit("CONST", "u"); emit("RETURN", 0)
  }
}

# ---------------------------------------------------------------- values
function newobj(isarray) {
  if (NOBJ >= MAXOBJ) { fail("too many objects"); return 0 }
  NOBJ++; AA[NOBJ] = isarray; AL[NOBJ] = 0
  return NOBJ
}
function setprop(o, k, v) {
  if (!((o, k) in HV) && ++NPROP > MAXPROP) { fail("out of object memory"); return }
  HV[o, k] = v
}
function getprop(o, k) { return (o, k) in HV ? HV[o, k] : "u" }
function declare(name, v) {                   # in the current frame
  if (!((FP, name) in VARS)) {
    if (NVARS >= MAXVARS) { fail("too many variables"); return }
    NVARS++; VNAME[FP, ++VCOUNT[FP]] = name
  }
  VARS[FP, name] = v
}
function leave(   i) {                        # forget the current frame's variables
  for (i = 1; i <= VCOUNT[FP]; i++) { delete VARS[FP, VNAME[FP, i]]; NVARS-- }
  VCOUNT[FP] = 0; FP--
}
function truth(v,   t) {
  t = substr(v, 1, 1)
  if (t == "u" || t == "l") return 0
  if (t == "b" || t == "n") return substr(v, 2) + 0 != 0
  if (t == "s") return v != "s"
  return 1
}
function numstr(n,   s) {
  if (n == int(n) && n < 1e15 && n > -1e15) return sprintf("%d", n)
  return sprintf("%.15g", n)
}
function mknum(n) {
  if (n > 1e300 || n < -1e300) { fail("number too big"); return "n0" }
  return "n" n
}
function num(v,   t) {
  t = substr(v, 1, 1)
  return t == "n" || t == "b" || t == "s" ? val(substr(v, 2)) : 0
}
function val(s) {                             # leading number, like VAL()
  if (match(s, /^[ \n]*[-+]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][-+]?[0-9][0-9]?)?/)) return substr(s, 1, RLENGTH) + 0
  return 0
}
function str(v,   t) {
  t = substr(v, 1, 1); v = substr(v, 2)
  if (t == "s") return v
  if (t == "n") return numstr(v + 0)
  if (t == "u") return "undefined"
  if (t == "l") return "null"
  if (t == "b") return v + 0 ? "true" : "false"
  if (t == "o") return AA[v] ? join(v, ",") : "[object]"
  return "function"
}
function mkstr(s) {
  if (length(s) > MAXSTR) { fail("string too long"); return "s" }
  return "s" s
}
function join(o, sep,   i, s, v) {
  s = ""; STEPS += AL[o]
  for (i = 0; i < AL[o] && !ERR; i++) {
    v = getprop(o, i ""); if (i) s = s sep
    if (substr(v, 1, 1) == "o") s = s "[obj]"
    else if (v != "u" && v != "l") s = s str(v)
    if (length(s) > MAXSTR) fail("string too long")
  }
  return s
}
function loose(a, b,   t, u) {                # a == b
  if (a == b) return 1
  t = substr(a, 1, 1); u = substr(b, 1, 1)
  if (t == u) return t == "n" ? num(a) == num(b) : 0
  if (index("ul", t) && index("ul", u)) return 1
  return index("snb", t) && index("snb", u) ? num(a) == num(b) : 0
}

# ---------------------------------------------------------------- the machine
function push(v) {
  if (SP >= 1000) { fail("stack overflow"); return }
  ST[SP++] = v
}
function run(at) {
  IP = at; SP = 0; STEPS = 0; OUTBYTES = 0; RUNNING = 1
  while (!ERR && CO[IP] != "HALT") {
    if (++STEPS > MAXSTEPS) { fail("ran too long, stopped"); break }
    step(CO[IP], CA[IP])
    if (!ERR) IP++
  }
  while (FP > 0) leave()
  RUNNING = 0
}
function step(o, a,   x, y, t, i, n) {        # jumps set IP to one less than the target
  if (o == "CONST") { push(a); return }
  if (o == "GET") {
    if ((FP, a) in VARS) push(VARS[FP, a])
    else if ((0, a) in VARS) push(VARS[0, a])
    else fail(a " is not defined")
    return
  }
  if (o == "SET") {
    if ((FP, a) in VARS) VARS[FP, a] = ST[SP - 1]
    else if (((0, a) in VARS) || FP == 0) { i = FP; FP = 0; declare(a, ST[SP - 1]); FP = i }
    else fail(a " is not defined")
    return
  }
  if (o == "POP")   { SP--; return }
  if (o == "JMP")   { IP = a - 1; return }
  if (o == "JZ")    { if (!truth(ST[--SP])) IP = a - 1; return }
  if (o == "&&")    { if (truth(ST[SP - 1])) SP--; else IP = a - 1; return }
  if (o == "||")    { if (truth(ST[SP - 1])) IP = a - 1; else SP--; return }
  if (o == "VAR")   { declare(a, ST[--SP]); return }
  if (o == "!")     { ST[SP - 1] = "b" (1 - truth(ST[SP - 1])); return }
  if (o == "NEG")   { ST[SP - 1] = "n" (0 - num(ST[SP - 1])); return }
  if (o == "NUM")   { ST[SP - 1] = "n" num(ST[SP - 1]); return }
  if (o == "DUP")   { push(ST[SP - 1]); return }
  if (o == "DUP2")  { push(ST[SP - 2]); push(ST[SP - 2]); return }
  if (o == "PROP")  { SP -= 2; push(member(ST[SP], ST[SP + 1])); return }
  if (o == "SETPROP") {
    SP -= 3; x = ST[SP]; y = ST[SP + 1]
    if (substr(x, 1, 1) != "o") { fail("cannot set property"); return }
    x = substr(x, 2); n = str(y)
    if (AA[x] && n ~ /^[0-9]+$/ && n + 0 >= AL[x]) {
      if (n + 0 >= MAXPROP) { fail("array too long"); return }
      AL[x] = n + 1
    }
    setprop(x, n, ST[SP + 2]); push(ST[SP + 2]); return
  }
  if (o == "CALL")   { call(a); return }
  if (o == "RETURN") {
    if (FP == 0) { fail("return outside a function"); return }
    x = ST[--SP]; n = RM[FP]; IP = RETIP[FP]; leave()
    if (n != "") { x = getprop(MOBJ[n], "exports"); MV[n] = x; MF[n] = 2 }
    push(x); return
  }
  if (o == "ARRAY") {
    x = newobj(1); if (ERR) return
    SP -= a; AL[x] = a
    for (i = 0; i < a; i++) setprop(x, i "", ST[SP + i])
    push("o" x); return
  }
  if (o == "OBJECT") {
    x = newobj(0); if (ERR) return
    SP -= 2 * a
    for (i = 0; i < a; i++) setprop(x, substr(ST[SP + 2 * i], 2), ST[SP + 2 * i + 1])
    push("o" x); return
  }
  if (o == "typeof") {
    t = substr(ST[SP - 1], 1, 1)
    ST[SP - 1] = "s" (t == "u" ? "undefined" : t == "b" ? "boolean" : t == "n" ? "number" : \
                      t == "s" ? "string" : t == "f" || t == "B" ? "function" : "object")
    return
  }
  if (o == "SHOW") { x = ST[--SP]; if (x != "u") show_lines(str(x), "O"); return }
  if (o == "REQUIRE") {
    if (MF[a] == 2) { push(MV[a]); return }
    if (MF[a] == 1) { fail("cyclic require"); return }
    MF[a] = 1; x = newobj(0); y = newobj(0); if (ERR) return
    setprop(x, "exports", "o" y); MOBJ[a] = x
    enter(); RM[FP] = a; declare("module", "o" x); declare("exports", "o" y)
    IP = MP[a] - 1; return
  }
  # what is left takes two values
  y = ST[--SP]; x = ST[SP - 1]; t = substr(x, 1, 1) substr(y, 1, 1)
  if (o == "+") {
    if (t ~ /^[ulbn][ulbn]$/) x = mknum(num(x) + num(y)); else x = mkstr(str(x) str(y))
  }
  else if (o == "-")   x = mknum(num(x) - num(y))
  else if (o == "*")   x = mknum(num(x) * num(y))
  else if (o == "/" || o == "%") {
    n = num(y); if (n == 0) { fail("divide by zero"); return }
    if (o == "/" && (n < 1e-9 && n > -1e-9)) { fail("number too big"); return }
    x = o == "/" ? mknum(num(x) / n) : "n" (num(x) % n)
  }
  else if (o == "===") x = "b" (t == "nn" ? num(x) == num(y) : (x "") == (y ""))
  else if (o == "!==") x = "b" (t == "nn" ? num(x) != num(y) : (x "") != (y ""))
  else if (o == "==")  x = "b" loose(x, y)
  else if (o == "!=")  x = "b" (1 - loose(x, y))
  else if (t == "ss") {
    x = o == "<" ? (x "") < (y "") : o == ">" ? (x "") > (y "") : o == "<=" ? (x "") <= (y "") : (x "") >= (y "")
    x = "b" x
  }
  else {
    x = num(x); y = num(y)
    x = "b" (o == "<" ? x < y : o == ">" ? x > y : o == "<=" ? x <= y : x >= y)
  }
  ST[SP - 1] = x
}
function enter() {
  if (FP >= MAXDEPTH) { fail("recursion too deep"); return }
  FP++; RETIP[FP] = IP; RM[FP] = ""; VCOUNT[FP] = 0
}
function call(n,   f, at, np, i) {
  f = ST[SP - n - 1]
  if (substr(f, 1, 1) == "B") { builtin(substr(f, 2), n); return }
  if (substr(f, 1, 1) != "f") { fail("not a function"); return }
  at = substr(f, 2) + 0; np = CA[at]
  enter(); if (ERR) return
  for (i = 1; i <= np; i++) declare(CA[at + i], i <= n ? ST[SP - n - 1 + i] : "u")
  SP -= n + 1; IP = at + np
}
function member(x, k,   t) {
  t = substr(x, 1, 1)
  if (t == "s") {
    x = substr(x, 2); k = str(k)
    if (k == "length") return "n" length(x)
    if (k ~ /^[0-9]+$/) return k + 0 < length(x) ? "s" substr(x, k + 1, 1) : "u"
    return k in STRM ? "B" k ":s" x : "u"
  }
  k = str(k)
  if (t == "o") {
    if (AA[substr(x, 2)]) {
      if (k == "length") return "n" AL[substr(x, 2)]
      if (k in ARRM) return "B" k ":" x
    }
    return getprop(substr(x, 2), k)
  }
  if (x == "BString:" && k == "fromCharCode") return "BfromCharCode:"
  fail("cannot read " k " of non-object")
  return "u"
}
function builtin(f, n,   b, me, s, x, y, i, v) {
  i = index(f, ":"); me = substr(f, i + 1); f = substr(f, 1, i - 1)
  b = SP - n
  x = n > 0 ? ST[b] : "u"; y = n > 1 ? ST[b + 1] : "u"
  s = substr(me, 2); v = "u"
  if (f == "log") {
    s = ""
    for (i = 0; i < n; i++) { s = s (i ? " " : "") str(ST[b + i]); if (length(s) > MAXSTR) { fail("string too long"); break } }
    show_lines(s, "O")
  }
  else if (f == "floor")  { x = num(x); i = int(x); v = "n" (i > x ? i - 1 : i) }
  else if (f == "abs")    { x = num(x); v = "n" (x < 0 ? -x : x) }
  else if (f == "random") v = "n" rand()
  else if (f == "sqrt")   { x = num(x); v = "n" sqrt(x < 0 ? -x : x) }
  else if (f == "String") v = n ? mkstr(str(x)) : "s"
  else if (f == "Number") v = mknum(num(x))
  else if (f == "input")  { show_input = clean(n ? str(x) : ""); v = "s" clean(ask("I" show_input)) }
  else if (f == "fromCharCode") { x = int(num(x)); v = "s" (x == 10 || (x >= 32 && x < 127) ? sprintf("%c", x) : "?") }
  else if (f == "charAt")     v = "s" (num(x) >= 0 ? substr(s, int(num(x)) + 1, 1) : "")
  else if (f == "charCodeAt") v = "n" (ORD[num(x) >= 0 ? substr(s, int(num(x)) + 1, 1) : ""] + 0)
  else if (f == "toUpperCase") v = "s" toupper(s)
  else if (f == "toLowerCase") v = "s" tolower(s)
  else if (f == "substring") {
    x = int(num(x)); if (x < 0) x = 0
    y = n > 1 ? int(num(y)) : length(s); if (y < 0) y = 0
    if (y < x) { i = x; x = y; y = i }
    v = "s" substr(s, x + 1, y - x)
  }
  else if (f == "indexOf") {
    if (substr(me, 1, 1) == "s") { x = str(x); v = "n" (x == "" ? 0 : index(s, x) - 1) }
    else {
      v = "n-1"; STEPS += AL[s]
      for (i = 0; i < AL[s]; i++) if ((getprop(s, i "") "") == (x "")) { v = "n" i; break }
    }
  }
  else if (f == "push") {
    for (i = 0; i < n && !ERR; i++) { setprop(s, AL[s] "", ST[b + i]); AL[s]++ }
    v = "n" AL[s]
  }
  else if (f == "pop") {
    if (AL[s] > 0) {
      AL[s]--; v = getprop(s, AL[s] "")
      if ((s, AL[s] "") in HV) { delete HV[s, AL[s] ""]; NPROP-- }
    }
  }
  else if (f == "join") v = mkstr(join(s, n ? str(x) : ","))
  else if (f == "existsSync") v = "b" (ask("E" clean(str(x))) == "1")
  else if (f == "readFileSync") {
    y = fetch(str(x), MAXSTR)
    if (y < 0) fail((y == -1 ? "no such file: " : "file too long: ") str(x))
    s = ""; for (i = 1; i <= y; i++) s = s IN[i] "\n"
    v = "s" s
  }
  else if (f == "writeFileSync") {
    s = str(y); if (n < 2) s = ""
    if (s != "" && s !~ /\n$/) s = s "\n"
    i = split(s, WL, "\n")                    # escape for one line: \ and new line
    s = ""; for (y = 1; y <= i; y++) { gsub(/\\/, "&&", WL[y]); s = s (y > 1 ? "\\n" : "") clean(WL[y]) }
    printf "W%s\n", clean(str(x))
    if (ask(s) != "1") fail("cannot write " str(x))
  }
  if (ERR) return
  SP = b - 1; push(v)
}

# ---------------------------------------------------------------- the prompt
function repl(   s, p0, n0, f0) {
  REPL = 1
  show("O", "tinyjs - .exit to leave")
  for (;;) {
    s = ask("I> ")
    if (s ~ /^ *(\.exit|exit|quit|bye) *$/) return
    if (s ~ /^ *$/) continue
    ERR = 0; NL = 1; SRC[1] = s; p0 = PC; n0 = NM; f0 = FUNCS
    compile(); emit("HALT", 0); REPL = 0; modules(n0); REPL = 1
    if (!ERR) run(p0)
    if (ERR && NM > n0) NM = n0
    if (FUNCS == f0 && NM == n0) PC = p0      # keep only code that defined something
  }
}
