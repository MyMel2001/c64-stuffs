#!/usr/bin/env bash
# comixsh.sh - the comix64 shell ("highway") ported to bash, for the BBS.
#
#   bash comixsh.sh [user]      bbs.sh runs one per caller; also works in a terminal
#
# THE SANDBOX. This is an interpreter: what the caller types is never passed to
# eval, to bash arithmetic or to a real command line. It only knows the commands
# in "dispatch". Paths are worked out by "resolve" inside a made-up tree:
#
#   /       made up, read-only          /etc    comix/etc, read-only
#   /home   comix/home/<user>, the only place the caller can write
#
# Symbolic links are refused, a file may hold MAX_KB, and a home may hold
# MAX_NODES files and folders. Loops stop after MAX_STEPS or MAX_SECONDS.
#
# Rules for changing this file: keep it working on bash 3.2 (macOS), never use
# caller text unquoted or inside (( )), [[ -lt ]] or an array index without
# to_int, and only open files through the RP that "resolve" sets.
#
# File descriptors: 5 = the caller's keys, 6 = the caller's screen.

export LC_ALL=C
set -f                                  # no accidental globbing (see list_names)
umask 077
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

to_int() {                              # like VAL(): leading integer of $1 -> I
  local re='^ *([+-]?)([0-9]+)' d
  I=0
  [[ $1 =~ $re ]] || return 0
  d=${BASH_REMATCH[2]}
  while [[ $d == 0?* ]]; do d=${d#0}; done
  [ "${#d}" -gt 18 ] && d=999999999999999999
  I=$((10#$d))
  [ "${BASH_REMATCH[1]}" = - ] && I=$((-I))
  return 0
}
setting() { to_int "$1"; [ "$I" -gt 0 ] || I=$2; }

ME=${1:-guest}
[[ $ME =~ ^[a-z0-9_]+$ ]] && [ "${#ME}" -le 16 ] || { echo "comixsh: bad user name" >&2; exit 1; }
setting "$COMIX_MAX_FILE_KB" 1024;  MAX_KB=$I;  MAX_BYTES=$((MAX_KB * 1024))
setting "$IDLE_TIMEOUT" 900;        IDLE=$I
setting "$COMIX_ROWS" 24;           ROWS=$I
setting "$COMIX_COLS" 80;           COLS=$I
setting "$BASIC_MAX_STEPS" 2000000; BSTEPS=$I
setting "$BASIC_MAX_OUTPUT" 200000; BOUT=$I
MAX_NODES=63                            # as on the comix64 floppy
MAX_STEPS=20000                         # statements per command line
MAX_SECONDS=60                          # running time per command line
MAX_STMTS=500                           # statements in a script
MAX_STR=2048                            # longest word, variable or script line

HOMES="$DIR/comix/home"
ETC="$DIR/comix/etc"
H="$HOMES/$ME"

# ============================================================ screen and keys
CR=$'\r' ESC=$'\033' US=$'\037' CTRL_C=$'\003' BSL='\'
REV="${ESC}[7m" NOR="${ESC}[0m" EOL="${ESC}[K" COL1="${ESC}[1G"

scr()   { printf '%s' "$1" >&6; }
scrln() { printf '%s\r\n' "$1" >&6; }
cls()   { printf '\033[2J\033[H' >&6; }
err()   { scrln "$CM: $1"; RC=1; }
outln() { printf '%s%s' "$1" "$NL"; }   # a command's output: screen, pipe or file

# stdin to the command's output, for bulk text. On screen, control bytes go.
emit() {  # number-lines? prefix
  if [ "$OM" = 1 ] && [ "$1" != 1 ] && [ -z "$2" ]; then cat; return; fi
  PRE=$2 awk -v num="$1" -v scr="$((1 - OM))" '{
    if (scr) { gsub(/\t/, "    "); gsub(/[[:cntrl:]]/, "") }
    printf "%s%s%s%s\n", ENVIRON["PRE"], (num == 1 ? NR " " : ""), $0, (scr ? "\r" : "") }'
}

quit() { exit "${1:-0}"; }              # 98 hung up, 99 idle
idle_check() { [ $((SECONDS - LASTKEY)) -lt "$IDLE" ] || { scrln ""; scrln "idle too long."; quit 99; }; }

# One key -> K (a character, or UP DOWN LEFT RIGHT HOME END PGUP PGDN DEL).
# Fails after a second without one.
NOREAD=0
getkey() {
  local rc t=$SECONDS a b
  K=""
  IFS= read -r -s -n 1 -d '' -t 1 -u 5 K; rc=$?
  if [ "$rc" -ne 0 ]; then              # timeout, or (at once, repeatedly) hangup
    if [ "$SECONDS" = "$t" ]; then NOREAD=$((NOREAD + 1)); else NOREAD=0; fi
    [ "$NOREAD" -gt 200 ] && quit 98
    return 1
  fi
  NOREAD=0; LASTKEY=$SECONDS
  [ "$K" = "$ESC" ] || return 0
  IFS= read -r -s -n 1 -d '' -t 1 -u 5 a || return 0
  [ "$a" = '[' ] || [ "$a" = O ] || { K=""; return 0; }
  IFS= read -r -s -n 1 -d '' -t 1 -u 5 b
  while [[ $b == *[0-9\;] ]] && [ "${#b}" -lt 8 ]; do
    IFS= read -r -s -n 1 -d '' -t 1 -u 5 a || break
    b=$b$a
  done
  case "$b" in
    A) K=UP ;;   B) K=DOWN ;;   C) K=RIGHT ;;   D) K=LEFT ;;
    H|1~|7~) K=HOME ;;   F|4~|8~) K=END ;;
    3~) K=DEL ;;   5~) K=PGUP ;;   6~) K=PGDN ;;
    *) K="" ;;
  esac
  return 0
}

# Read a line with echo -> LINE. $1 prompt, $2=1 at the shell prompt: history,
# and background jobs run while it waits.
edit_line() {
  local p=$1 main=$2 hx=$HC s
  LINE=""
  scr "$p"
  while :; do
    if ! getkey; then
      idle_check
      if [ "$main" = 1 ]; then
        s=$LINE; IP=1; tick; IP=0; LINE=$s
        [ "$PR" = 1 ] && scr "$p$LINE"
      fi
      continue
    fi
    case "$K" in
      "$CR"|$'\n') scrln ""; return 0 ;;
      $'\b'|$'\177'|$'\024')
        if [ -n "$LINE" ]; then LINE=${LINE%?}; scr $'\b \b'; fi ;;
      "$CTRL_C") scrln "^C"; LINE=""; return 2 ;;
      $'\f') cls; scr "$p$LINE" ;;
      UP|DOWN)
        [ "$main" = 1 ] || continue
        if [ "$K" = UP ]; then [ "$hx" -gt 0 ] && hx=$((hx - 1))
        else [ "$hx" -lt "$HC" ] && hx=$((hx + 1)); fi
        if [ $((${#p} + ${#LINE})) -lt "$COLS" ]; then scr "$COL1$EOL"; else scrln ""; fi
        LINE=""; [ "$hx" -lt "$HC" ] && LINE=${HI[$hx]}
        scr "$p$LINE" ;;
      [[:print:]])
        if [ "${#LINE}" -lt 500 ]; then LINE=$LINE$K; scr "$K"; fi ;;
    esac
  done
}

# After ^C: throw away what was typed up to it.
drain_keys() {
  local n=0
  while [ "$n" -lt 500 ] && getkey; do
    [ "$K" = "$CTRL_C" ] && return
    n=$((n + 1))
  done
}

# True when the running command line has to stop.
stopped() {
  [ "$INTR" = 1 ] && return 0
  if [ $((SECONDS - T0 - WAITED)) -gt "$MAX_SECONDS" ] || [ "$STEPS" -gt "$MAX_STEPS" ]; then
    scrln "highway: ran too long, stopped"; INTR=1; OVER=1; return 0
  fi
  return 1
}

# ============================================================ the file tree
valid_name() {
  [ -n "$1" ] && [ "${#1}" -le 64 ] && [ "$1" != . ] && [ "$1" != .. ] || return 1
  case "$1" in *[[:cntrl:]]*|*/*|*,*|*:*|*\"*|*\**|*"$BSL"*) return 1 ;; esac
  return 0
}

# Made-up path $1 ("" is /) -> RP real path, KIND dir|file|none|bad, WR writable
classify() {
  RP="" KIND=none WR=0
  case "$1" in
    '')       KIND=dir; return ;;
    /etc)     RP=$ETC ;;
    /etc/*)   RP=$ETC/${1#/etc/} ;;
    /home)    RP=$H ;;
    /home/*)  RP=$H/${1#/home/}; WR=1 ;;
    *)        return ;;
  esac
  if   [ -L "$RP" ]; then KIND=bad; RP=""; WR=0
  elif [ -d "$RP" ]; then KIND=dir
  elif [ -f "$RP" ]; then KIND=file
  elif [ -e "$RP" ]; then KIND=bad; RP=""; WR=0
  fi
}

# What the caller typed -> VP (made-up path, "" is /) plus RP, KIND and WR.
# KIND=bad: a parent folder is missing, or the name is not allowed.
resolve() {
  local p=$1 seg
  case "$p" in
    '~')   p=/home ;;
    '~/'*) p=/home/${p#??} ;;
  esac
  if [ "${p:0:1}" = / ]; then VP=""; else VP=$CWD; fi
  classify "$VP"
  p=$p/
  while [ -n "$p" ]; do
    seg=${p%%/*}; p=${p#*/}
    case "$seg" in ''|.) continue ;; esac
    if [ "$KIND" != dir ]; then KIND=bad; RP=""; WR=0; return; fi
    if [ "$seg" = .. ]; then VP=${VP%/*}
    elif valid_name "$seg"; then VP=$VP/$seg
    else KIND=bad; RP=""; WR=0; return; fi
    classify "$VP"
  done
}

list_names() {                          # names in the folder just resolved -> NAMES
  local f
  NAMES=()
  if [ -z "$VP" ]; then NAMES=(etc home); return; fi
  [ -n "$RP" ] || return
  shopt -s nullglob dotglob; set +f
  for f in "$RP"/*; do
    f=${f##*/}
    valid_name "$f" && NAMES+=("$f")
  done
  set -f; shopt -u nullglob dotglob
}

size_of()     { local n; n=$(wc -c < "$1"); to_int "$n"; }                      # -> I
node_count()  { local n; n=$(find "$1" -print | wc -l); to_int "$n"; }          # $1 and below -> I
under()       { [ "$1" = "$2" ] || [[ $1 == "$2"/* ]]; }

# May a new file or folder be made at the path just resolved? $1 name, $2 how many
can_create() {
  local n=${2:-1}
  if [ "$KIND" = bad ]; then err "$1: bad name or no such folder"; return 1; fi
  if [ "$WR" != 1 ]; then err "$1: read-only (use /home)"; return 1; fi
  node_count "$H"
  if [ $((I - 1 + n)) -gt "$MAX_NODES" ]; then err "filesystem full ($MAX_NODES files and folders)"; return 1; fi
  return 0
}

# Put temp file $1 at path $2 (as typed). $3=1 appends. Always removes $1.
store() {
  local old=0 new
  size_of "$1"; new=$I
  resolve "$2"
  if [ "$KIND" = dir ]; then err "$2: is a directory"
  elif [ "$KIND" = file ] && [ "$WR" != 1 ]; then err "$2: read-only (use /home)"
  elif [ "$KIND" != file ] && ! can_create "$2"; then :
  else
    if [ "$3" = 1 ] && [ "$KIND" = file ]; then size_of "$RP"; old=$I; fi
    if [ $((old + new)) -gt "$MAX_BYTES" ]; then err "$2: too large ($MAX_KB KB max), not saved"
    elif [ "$old" -gt 0 ]; then cat "$1" >> "$RP" || err "$2: cannot write"
    else mv -f "$1" "$RP" && return 0; err "$2: cannot write"; fi
  fi
  rm -f "$1"
  [ "$RC" = 0 ]
}

# ============================================================ variables
setv() {
  local x=0
  while [ "$x" -lt "$NV" ]; do
    if [ "${VN[$x]}" = "$1" ]; then VV[$x]=${2:0:$MAX_STR}; return; fi
    x=$((x + 1))
  done
  if [ "$NV" -ge 50 ]; then scrln "highway: too many variables"; RC=1; return; fi
  VN[$NV]=$1; VV[$NV]=${2:0:$MAX_STR}; NV=$((NV + 1))
}
getv() {                                # -> V
  local x=0
  V=""
  case "$1" in
    '?')       V=$RC; return ;;
    pwd|PWD)   V=${CWD:-/}; return ;;
    home|HOME) V=/home; return ;;
    user|USER) V=$ME; return ;;
  esac
  while [ "$x" -lt "$NV" ]; do
    [ "${VN[$x]}" = "$1" ] && { V=${VV[$x]}; return; }
    x=$((x + 1))
  done
}

# $((a + b * c)), no parentheses inside -> V
arith() {
  local s=$1 i=0 c n sum=0 term=0 sign=1 op="" q
  while [ "$i" -lt "${#s}" ]; do
    c=${s:$i:1}; i=$((i + 1))
    case "$c" in
      ' '|'$') continue ;;
      +|-) sum=$((sum + sign * term)); term=0; op=""; sign=1
           [ "$c" = - ] && sign=-1
           continue ;;
      '*'|/|%) op=$c; continue ;;
    esac
    n=$c
    while [[ ${s:$i:1} == [A-Za-z0-9_] ]]; do n=$n${s:$i:1}; i=$((i + 1)); done
    if [[ $n == [A-Za-z_]* ]]; then getv "$n"; n=$V; fi
    to_int "$n"
    case "$op" in
      '')  term=$I ;;
      '*') term=$((term * I)) ;;
      *)   if [ "$I" = 0 ]; then scrln "highway: divide by zero"; RC=1
           elif [ "$I" = -1 ]; then [ "$op" = / ] && term=$((-term)) || term=0
           else                         # rounds down, like INT()
             q=$((term / I))
             [ $((term % I)) -ne 0 ] && { [ "$term" -lt 0 ] && [ "$I" -gt 0 ] || { [ "$term" -gt 0 ] && [ "$I" -lt 0 ]; }; } && q=$((q - 1))
             if [ "$op" = / ]; then term=$q; else term=$((term - q * I)); fi
           fi ;;
    esac
    op=""
  done
  V=$((sum + sign * term))
}

# ============================================================ parsing
# Text of one line -> statements appended to Q / QO.  QO: 0 ;  1 &&  2 ||  3 &
put_stmt() {
  if [ "$NP" -ge "$MAX_STMTS" ]; then scrln "highway: script too long"; FULL=1; return 1; fi
  Q[$NP]=$1; QO[$NP]=$2; NP=$((NP + 1))
}
add_stmt() {
  local g=$1
  while :; do
    while [ "${g:0:1}" = ' ' ]; do g=${g# }; done
    case "$g" in
      'then '*|'else '*) put_stmt "${g:0:4}" 0 || return; g=${g:5} ;;
      'do '*)            put_stmt do 0 || return; g=${g:3} ;;
      *) break ;;
    esac
  done
  while [ -n "$g" ] && [ "${g:$((${#g} - 1))}" = ' ' ] && [ "${g:$((${#g} - 2)):1}" != "$BSL" ]; do g=${g% }; done
  [ -n "$g" ] && put_stmt "$g" "$2"
}
split() {
  local c=$1 i=0 n=${#1} g="" q="" k j
  while [ "$i" -lt "$n" ]; do
    k=${c:$i:1}; i=$((i + 1)); j=${c:$i:1}
    if [ "$k" = "$BSL" ] && [ "$q" != "'" ]; then g=$g$k$j; i=$((i + 1)); continue; fi
    if [ -n "$q" ]; then g=$g$k; [ "$k" = "$q" ] && q=""; continue; fi
    case "$k" in
      "'"|'"') q=$k; g=$g$k ;;
      '#') case "$g" in ''|*' ') break ;; esac; g=$g$k ;;
      ';') add_stmt "$g" 0; g="" ;;
      '&') if [ "$j" = '&' ]; then i=$((i + 1)); add_stmt "$g" 1; else add_stmt "$g" 3; fi; g="" ;;
      '|') if [ "$j" = '|' ]; then i=$((i + 1)); add_stmt "$g" 2; g=""; else g=$g$k; fi ;;
      *) g=$g$k ;;
    esac
  done
  add_stmt "$g" 0
}

end_word() {
  if [ -n "$U" ] || [ "$QF" != 0 ]; then
    if [ "$NW" -lt 100 ]; then W[$NW]=${U:0:$MAX_STR}; WQ[$NW]=$QF; NW=$((NW + 1)); fi
  fi
  U="" QF=0
}
# A command -> words W[], WQ[]: 0 plain, 1 quoted, 2 redirection
words() {
  local g=$1 i=0 n=${#1} m="" k j h
  W=() WQ=() NW=0 U="" QF=0
  while [ "$i" -lt "$n" ]; do
    k=${g:$i:1}; i=$((i + 1)); j=${g:$i:1}
    if [ "$m" = "'" ]; then
      if [ "$k" = "'" ]; then m=""; else U=$U$k; fi
      continue
    fi
    case "$k" in
      "'") if [ -z "$m" ]; then m=$k; QF=1; else U=$U$k; fi ;;
      '"') if [ -z "$m" ]; then m=$k; else m=""; fi; QF=1 ;;
      "$BSL")
        if [ -n "$m" ] && [ "$j" != '$' ] && [ "$j" != '"' ] && [ "$j" != "$BSL" ]; then U=$U$k
        else U=$U$j; i=$((i + 1)); QF=1; fi ;;
      '$')
        if [ "${g:$i:2}" = '((' ]; then
          i=$((i + 2)); h=""
          while [ "$i" -lt "$n" ] && [ "${g:$i:2}" != '))' ]; do h=$h${g:$i:1}; i=$((i + 1)); done
          i=$((i + 2)); arith "$h"; U=$U$V
        elif [ "$j" = '?' ]; then i=$((i + 1)); getv '?'; U=$U$V
        else
          h=""
          while [[ ${g:$i:1} == [A-Za-z0-9_] ]]; do h=$h${g:$i:1}; i=$((i + 1)); done
          if [ -z "$h" ]; then U=$U'$'; else getv "$h"; U=$U$V; fi
          U=${U:0:$MAX_STR}
        fi ;;
      ' ') if [ -n "$m" ]; then U=$U$k; else end_word; fi ;;
      '>'|'<')
        if [ -n "$m" ]; then U=$U$k
        else
          end_word
          [ "$k$j" = '>>' ] && { k='>>'; i=$((i + 1)); }
          U=$k QF=2; end_word
        fi ;;
      *) U=$U$k ;;
    esac
  done
  end_word
}

star_match() {                          # name $2 against pattern $1, * only
  local r=$1 n=$2 s
  s=${r%%\**}; [[ $n == "$s"* ]] || return 1
  n=${n#"$s"}; r=${r#*\*}
  while [[ $r == *\** ]]; do
    s=${r%%\**}; r=${r#*\*}
    [ -z "$s" ] && continue
    [[ $n == *"$s"* ]] || return 1
    n=${n#*"$s"}
  done
  [[ $n == *"$r" ]]
}
# Expand * in the last part of plain words
glob() {
  local i=0 j=0 w d b f hit
  local -a x
  while [ "$i" -lt "$NW" ]; do
    w=${W[$i]}; hit=0
    if [ "${WQ[$i]}" = 0 ] && [[ $w == *\** ]]; then
      b=${w##*/}; d=${w%"$b"}
      resolve "$d"
      if [ "$KIND" = dir ] && [[ $b == *\** ]]; then
        list_names
        for f in "${NAMES[@]}"; do
          star_match "$b" "$f" && [ "$j" -lt 100 ] && { x[$j]=$d$f; j=$((j + 1)); hit=1; }
        done
      fi
    fi
    [ "$hit" = 0 ] && [ "$j" -lt 100 ] && { x[$j]=$w; j=$((j + 1)); }
    i=$((i + 1))
  done
  W=("${x[@]}") NW=$j
}

# ============================================================ running statements
word1() { H1=${Q[$1]%% *}; }
skip() {                                # to the matching fi/done ($1=1: or else)
  local dp=0
  while :; do
    PC=$((PC + 1)); [ "$PC" -ge "$NP" ] && return
    word1 "$PC"
    case "$H1" in if|while|for) dp=$((dp + 1)) ;; esac
    if [ "$dp" = 0 ]; then
      case "$H1" in fi|done) return ;; else) [ "$1" = 1 ] && return ;; esac
    fi
    case "$H1" in fi|done) dp=$((dp - 1)) ;; esac
  done
}
do_for() {
  local a h
  if [ "$FS" = 0 ] || [ "${FK[$FS]}" != "$PC" ]; then
    words "${Q[$PC]}"; glob
    CM=highway
    if [ "$NW" -lt 3 ] || [ "${W[2]}" != in ] || ! [[ ${W[1]} =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      err "bad for loop"; PC=$NP; return
    fi
    if [ "$FS" -gt 8 ]; then err "loops too deep"; PC=$NP; return; fi
    FS=$((FS + 1)); FK[$FS]=$PC; FV[$FS]=${W[1]}; h=""; a=3
    while [ "$a" -lt "$NW" ]; do h=$h${W[$a]}$US; a=$((a + 1)); done
    FL[$FS]=$h
  fi
  h=${FL[$FS]}
  if [ -z "$h" ]; then FS=$((FS - 1)); skip 0; return; fi
  FL[$FS]=${h#*"$US"}
  setv "${FV[$FS]}" "${h%%"$US"*}"
}
run_stmts() {
  local o j g dp
  while [ "$PC" -lt "$NP" ]; do
    STEPS=$((STEPS + 1))
    if stopped; then PC=$NP; FS=0; RC=130; return; fi
    o=0; [ "$PC" -gt 0 ] && o=${QO[$((PC - 1))]}
    if { [ "$o" = 1 ] && [ "$RC" != 0 ]; } || { [ "$o" = 2 ] && [ "$RC" = 0 ]; }; then PC=$((PC + 1)); continue; fi
    if [ "$o" != 1 ] && [ "$o" != 2 ]; then      # is this && || chain a background job?
      j=$PC
      while [ "$j" -lt $((NP - 1)) ] && { [ "${QO[$j]}" = 1 ] || [ "${QO[$j]}" = 2 ]; }; do j=$((j + 1)); done
      if [ "${QO[$j]}" = 3 ]; then
        g=${Q[$PC]}
        while [ "$PC" -lt "$j" ]; do
          if [ "${QO[$PC]}" = 2 ]; then g="$g || "; else g="$g && "; fi
          PC=$((PC + 1)); g=$g${Q[$PC]}
        done
        spawn "$g"; PC=$((PC + 1)); continue
      fi
    fi
    word1 "$PC"
    case "$H1" in
      then) if [ "$RC" != 0 ]; then skip 1; RC=0; fi ;;
      fi)   ;;
      else) skip 0 ;;
      do)   if [ "$PC" -gt 0 ] && [[ ${Q[$((PC - 1))]} == 'while '* ]] && [ "$RC" != 0 ]; then skip 0; RC=0; fi ;;
      done)
        dp=0 j=$PC
        while :; do
          j=$((j - 1))
          if [ "$j" -lt 0 ]; then scrln "highway: stray done"; PC=$NP; return; fi
          word1 "$j"
          case "$H1" in
            done) dp=$((dp + 1)) ;;
            for|while) [ "$dp" = 0 ] && break; dp=$((dp - 1)) ;;
          esac
        done
        PC=$j; continue ;;
      for)  do_for ;;
      if)   pipeline "${Q[$PC]:3}" ;;
      while) pipeline "${Q[$PC]:6}" ;;
      *)    pipeline "${Q[$PC]}" ;;
    esac
    PC=$((PC + 1))
  done
}
run_line() {
  NP=0 PC=0 FS=0 INTR=0 OVER=0 FULL=0 STEPS=0 T0=$SECONDS WAITED=0
  split "$1"
  run_stmts
  if [ "$INTR" = 1 ] && [ "$OVER" = 0 ]; then
    scrln "^C"
    [ "$SEEN_C" = 1 ] || drain_keys
  fi
  INTR=0 SEEN_C=0
}

pipeline() {
  local c=$1 i=0 n=${#1} q="" h="" k
  SEG=() NSEG=0
  while [ "$i" -lt "$n" ]; do
    k=${c:$i:1}; i=$((i + 1))
    if [ "$k" = "$BSL" ] && [ "$q" != "'" ]; then h=$h$k${c:$i:1}; i=$((i + 1)); continue; fi
    if [ -n "$q" ]; then [ "$k" = "$q" ] && q=""
    elif [ "$k" = "'" ] || [ "$k" = '"' ]; then q=$k
    elif [ "$k" = '|' ]; then
      if [ "$NSEG" -ge 5 ]; then scrln "highway: too many pipes"; RC=1; return; fi
      SEG[$NSEG]=$h; NSEG=$((NSEG + 1)); h=""; continue
    fi
    h=$h$k
  done
  SEG[$NSEG]=$h; NSEG=$((NSEG + 1))
  if [ "$NSEG" = 1 ]; then stage 0; else chain 0; RC=$?; fi
}
chain() {                               # each stage of a pipe is a subshell
  if [ "$1" -ge $((NSEG - 1)) ]; then stage "$1"; return "$RC"; fi
  ( stage "$1" ) | chain $(($1 + 1))
}
stage() {
  local i=0 j=0 rd="" ri="" ap=0 re=0 tmp="$HOMES/.tmp.$ME.$$.$1"
  words "${SEG[$1]}"
  while [ "$i" -lt "$NW" ]; do          # take the redirections out
    if [ "${WQ[$i]}" = 2 ]; then
      re=1
      if [ "${W[$i]}" = '<' ]; then ri=${W[$((i + 1))]}
      else rd=${W[$((i + 1))]}; ap=0; [ "${W[$i]}" = '>>' ] && ap=1; fi
      if [ $((i + 1)) -ge "$NW" ] || [ "${WQ[$((i + 1))]}" = 2 ] || [ -z "${W[$((i + 1))]}" ]; then
        CM=highway; err "redirect needs a file name"; return
      fi
      i=$((i + 2)); continue
    fi
    W[$j]=${W[$i]}; WQ[$j]=${WQ[$i]}; j=$((j + 1)); i=$((i + 1))
  done
  NW=$j
  while [ "$j" -lt "$i" ]; do unset "W[$j]"; j=$((j + 1)); done
  glob
  HP=0; [ "$1" -gt 0 ] && HP=1
  OM=0 NL=$'\r\n'
  if [ -n "$rd" ] || [ "$1" -lt $((NSEG - 1)) ]; then OM=1 NL=$'\n'; fi
  if [ -n "$ri" ]; then
    resolve "$ri"; CM=highway
    [ "$KIND" = file ] || { err "$ri: no such file"; return; }
    ri=$RP HP=1
  fi
  [ "$NW" = 0 ] && [ "$re" = 0 ] && return
  if [ -n "$rd" ]; then
    # The kernel's file size limit (ulimit -f) bounds the temp file meanwhile.
    if [ -n "$ri" ]; then dispatch < "$ri" > "$tmp" 2>/dev/null; else dispatch > "$tmp" 2>/dev/null; fi
    CM=highway; i=$RC RC=0
    if [ "$INTR" = 1 ]; then rm -f "$tmp"; elif store "$tmp" "$rd" "$ap"; then RC=$i; fi
  elif [ -n "$ri" ]; then dispatch < "$ri"
  else dispatch; fi
}

dispatch() {
  RC=0
  [ "$NW" = 0 ] && return
  CM=${W[0]}
  if [[ $CM =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; then setv "${CM%%=*}" "${CM#*=}"; return; fi
  case "$CM" in
    echo)      c_echo ;;
    printf)    c_printf ;;
    cat)       c_cat ;;
    grep)      c_grep ;;
    less)      c_less ;;
    ls)        c_ls ;;
    cd)        c_cd ;;
    pwd)       outln "${CWD:-/}" ;;
    cp|mv)     c_cpmv ;;
    rm)        c_rm ;;
    mkdir)     c_mkdir ;;
    touch)     c_touch ;;
    sleep)     c_sleep ;;
    ps|jobs)   c_ps ;;
    kill)      c_kill ;;
    killall)   c_killall ;;
    gtop)      app_ok && c_gtop ;;
    timealive) c_timealive ;;
    oomkiller|hog) spawn "$CM${W[1]:+ ${W[1]}}" ;;
    test|'[')  c_test ;;
    true)      ;;
    false)     RC=1 ;;
    clear)     cls ;;
    free)      fmem; outln " $F bytes free" ;;
    history)   c_history ;;
    help)      c_help ;;
    exit)      if [ "$OM$NSEG" = 01 ]; then scrln "bye."; quit 0; fi ;;
    sh|highway|source|.) script "${W[1]}" ;;
    mini)      app_ok && c_mini ;;
    basic)     app_ok && c_basic ;;
    tinyjs|minijs) app_ok && c_tinyjs ;;
    telnet)    err "not available on the BBS" ;;
    ./*|*.sh)  script "$CM" ;;
    *)         err "command not found"; RC=127 ;;
  esac
}
app_ok() {
  [ "$OM$NSEG" = 01 ] && [ "$HP" = 0 ] && return 0
  err "cannot be used in a pipe"; return 1
}

# Replace the current statement with the lines of a script
script() {
  local l i=$((PC + 1)) r=0 n=0
  local -a tq to
  if [ "$NSEG" != 1 ]; then err "scripts cannot be used in a pipe"; return; fi
  if [ -z "$1" ]; then err "usage: sh file"; return; fi
  resolve "$1"
  [ "$KIND" = file ] || { err "$1: no such script"; return; }
  while [ "$i" -lt "$NP" ]; do tq[$r]=${Q[$i]}; to[$r]=${QO[$i]}; r=$((r + 1)); i=$((i + 1)); done
  NP=$PC FULL=0
  while IFS= read -r -n $((MAX_STR + 1)) l || [ -n "$l" ]; do
    n=$((n + 1))
    if [ "${#l}" -gt "$MAX_STR" ]; then err "line $n is too long"; NP=$PC; break; fi
    l=${l%"$CR"}
    split "${l//[[:cntrl:]]/ }"
    { [ "$FULL" = 1 ] || stopped; } && break
  done < "$RP"
  i=0
  while [ "$i" -lt "$r" ]; do put_stmt "${tq[$i]}" "${to[$i]}" || break; i=$((i + 1)); done
  PC=$((PC - 1))
}

# ============================================================ commands
c_help() {
  outln "cat cd clear cp echo false free grep"
  outln "gtop help history hog kill killall"
  outln "less ls mkdir mv oomkiller printf ps"
  outln "pwd rm sh sleep test timealive touch"
  outln "apps: basic mini tinyjs"
  outln "your files: /home, $MAX_KB KB per file"
  outln "^C stops a command, exit leaves"
}
c_echo() {
  local a=1 s="" nl=$NL
  [ "${W[1]}" = -n ] && [ "$NW" -gt 1 ] && { a=2; nl=""; }
  while [ "$a" -lt "$NW" ]; do s="$s${W[$a]}"; a=$((a + 1)); [ "$a" -lt "$NW" ] && s="$s "; done
  printf '%s%s' "$s" "$nl"
}
c_printf() {
  local s=${W[1]} a=2 i=0 u="" k j
  [ "$NW" -ge 2 ] || { err "usage: printf format args"; return; }
  while [ "$i" -lt "${#s}" ]; do
    k=${s:$i:1}; i=$((i + 1)); j=${s:$i:1}
    if [ "$k" = "$BSL" ]; then
      i=$((i + 1))
      case "$j" in n) u=$u$NL ;; t) u="$u    " ;; *) u=$u$j ;; esac
    elif [ "$k" = % ]; then
      i=$((i + 1))
      if [ "$j" = % ]; then u=$u%; continue; fi
      k=""; [ "$a" -lt "$NW" ] && { k=${W[$a]}; a=$((a + 1)); }
      case "$j" in d) to_int "$k"; k=$I ;; c) k=${k:0:1} ;; esac
      u=$u$k
    else u=$u$k; fi
  done
  printf '%s' "$u"
}
c_cat() {
  local a=1 cn=0 e=0
  local -a r
  [ "${W[1]}" = -n ] && { cn=1; a=2; }
  if [ "$a" -ge "$NW" ]; then
    [ "$HP" = 1 ] || { err "no input"; return; }
    emit "$cn"; return
  fi
  while [ "$a" -lt "$NW" ]; do
    resolve "${W[$a]}"
    case "$KIND" in
      file) r+=("$RP") ;;
      dir)  err "${W[$a]}: is a directory" ;;
      *)    err "${W[$a]}: no such file" ;;
    esac
    a=$((a + 1))
  done
  [ "${#r[@]}" -gt 0 ] && cat "${r[@]}" </dev/null | emit "$cn"
}

c_less() {
  local l="" rw=0 more=1
  if [ "$NW" -gt 1 ]; then
    resolve "${W[1]}"
    [ "$KIND" = file ] || { err "${W[1]}: no such file"; return; }
    if [ "$OM" = 1 ]; then cat < "$RP"; else less_page < "$RP"; fi
  elif [ "$HP" = 0 ]; then err "usage: less file, or cmd | less"
  elif [ "$OM" = 1 ]; then cat
  else less_page; fi
}
less_page() {
  local l rw=0 t=$SECONDS
  cls
  while :; do
    if ! IFS= read -r l && [ -z "$l" ]; then scr "${REV}(end) press q$NOR"; l=end
    else
      [[ $l == *[[:cntrl:]]* ]] && l=${l//[[:cntrl:]]/ }
      scrln "$l"; rw=$((rw + 1 + (${#l} > 0 ? (${#l} - 1) / COLS : 0)))
      [ "$rw" -lt $((ROWS - 1)) ] && continue
      scr "${REV}--more-- space/return/q$NOR"; l=""
    fi
    while :; do
      if ! getkey; then idle_check; [ "$INTR" = 1 ] && K=q || continue; fi
      [ -n "$K" ] && break
    done
    scr "$COL1$EOL"
    [ "$K" = "$CTRL_C" ] && SEEN_C=1
    if [ "$l" = end ] || [ "$K" = q ] || [ "$K" = "$CTRL_C" ]; then break; fi
    if [ "$K" = "$CR" ] || [ "$K" = DOWN ]; then rw=$((ROWS - 2)); else cls; rw=0; fi
  done
  WAITED=$((WAITED + SECONDS - t))
}

# comix64 patterns (. * + ? [ ] ^ $) -> a safe extended regex in RE.
# Everything else is a plain character, so no groups, counts or back references.
regex() {
  local p=$1 i=0 n=${#1} k j a b neg set hy br cc x
  RE=""
  if [ "${p:0:1}" = '^' ]; then RE='^'; i=1; fi
  while [ "$i" -lt "$n" ]; do
    k=${p:$i:1}; i=$((i + 1))
    if [ "$k" = '$' ] && [ "$i" -ge "$n" ]; then RE=$RE'$'; return 0; fi
    if [ "$k" = . ]; then a=.
    elif [ "$k" = '[' ]; then
      neg="" set="" hy="" br="" cc=""
      [ "${p:$i:1}" = '^' ] && { neg='^'; i=$((i + 1)); }
      while [ "$i" -lt "$n" ]; do
        k=${p:$i:1}; i=$((i + 1))
        [ "$k" = ']' ] && break
        if [ "${p:$i:1}" = - ] && [ -n "${p:$((i + 1)):1}" ] && [ "${p:$((i + 1)):1}" != ']' ]; then
          j=${p:$((i + 1)):1}; i=$((i + 2))
          printf -v a %d "'$k"; printf -v b %d "'$j"
          while [ "$a" -le "$b" ]; do
            printf -v x '%03o' "$a"; printf -v x "$BSL$x"; class_char "$x"; a=$((a + 1))
          done
        else class_char "$k"; fi
      done
      [ -n "$br$set$cc$hy" ] || return 1
      # "]" goes first, "^" never first, "[" and "-" last
      if [ -z "$neg$br$set$hy" ] && [ "$cc" = '^' ]; then a='\^'
      elif [ -z "$br$set" ] && [ -z "$neg" ] && [ "${cc:0:1}" = '^' ]; then a="[$hy${cc:1}^]"; [ "$hy${cc:1}" = '-[' ] && a='[[^-]'
      else a="[$neg$br$set$cc$hy]"; fi
    else
      [ "$k" = "$BSL" ] && [ "$i" -lt "$n" ] && { k=${p:$i:1}; i=$((i + 1)); }
      case "$k" in [A-Za-z0-9\ ]) a=$k ;; '^'|"$BSL") a=$BSL$k ;; *) a="[$k]" ;; esac
    fi
    case "${p:$i:1}" in '*'|+|'?') a=$a${p:$i:1}; i=$((i + 1)) ;; esac
    RE=$RE$a
  done
}
class_char() {
  case "$1" in
    ']') br=']' ;;
    -)   hy=- ;;
    '^') [[ $cc == *'^'* ]] || cc="^$cc" ;;
    '[') [[ $cc == *'['* ]] || cc="$cc[" ;;
    *)   [[ $set == *"$1"* ]] || set=$set$1 ;;
  esac
}
walk() {                                # every file below made-up folder $1 -> GF, GP
  local d=$1 f
  local -a names
  VP=$d; classify "$d"; list_names; names=("${NAMES[@]}")
  for f in "${names[@]}"; do
    classify "$d/$f"
    case "$KIND" in
      file) GF+=("$RP"); GP+=("$d/$f") ;;
      dir)  walk "$d/$f" ;;
    esac
  done
}
c_grep() {
  local a=1 i f="" ol=0 qu=0 rr=0 fx=0 sf=0 e hit=0 pat
  local -a opt GF GP
  opt=(-a)
  while [ "$a" -lt "$NW" ] && [[ ${W[$a]} == -?* ]]; do
    f=${W[$a]} i=1
    while [ "$i" -lt "${#f}" ]; do
      case "${f:$i:1}" in
        i|v|n|c) opt+=("-${f:$i:1}") ;;
        l) ol=1 ;;  q) qu=1 ;;  r) rr=1 ;;  F|f) fx=1 ;;
      esac
      i=$((i + 1))
    done
    a=$((a + 1))
  done
  [ "$a" -lt "$NW" ] || { err "usage: grep [-ivnclqrF] pat [file]"; return; }
  pat=${W[$a]}; a=$((a + 1))
  if [ "$fx" = 1 ]; then opt+=(-F)
  else regex "$pat" || { err "bad pattern"; return; }; pat=$RE; opt+=(-E); fi
  if [ "$a" -ge "$NW" ] && [ "$rr" = 0 ]; then
    [ "$HP" = 1 ] || { err "no input"; return; }
    if [ "$qu" = 1 ]; then grep "${opt[@]}" -- "$pat" > /dev/null; e=$?
    elif [ "$ol" = 1 ]; then grep "${opt[@]}" -- "$pat" > /dev/null; e=$?; [ "$e" = 0 ] && outln "(stdin)"
    else grep "${opt[@]}" -- "$pat" | emit 0; e=${PIPESTATUS[0]}; fi
    [ "$e" = 0 ] || RC=1
    return
  fi
  [ "$a" -ge "$NW" ] && { W[$NW]=.; NW=$((NW + 1)); }
  while [ "$a" -lt "$NW" ]; do
    resolve "${W[$a]}"
    case "$KIND" in
      file) GF+=("$RP"); GP+=("$VP") ;;
      dir)  if [ "$rr" = 1 ]; then walk "$VP"; else err "${W[$a]}: is a directory"; fi ;;
      *)    err "${W[$a]}: no such file" ;;
    esac
    a=$((a + 1))
  done
  { [ "${#GF[@]}" -gt 1 ] || [ "$rr" = 1 ]; } && sf=1
  i=0
  while [ "$i" -lt "${#GF[@]}" ] && ! stopped; do
    f=""; [ "$sf" = 1 ] && f="${GP[$i]}:"
    if [ "$qu$ol" != 00 ]; then
      grep "${opt[@]}" -- "$pat" < "${GF[$i]}" > /dev/null; e=$?
      [ "$e" = 0 ] && [ "$qu" = 0 ] && outln "${GP[$i]}"
    else
      grep "${opt[@]}" -- "$pat" < "${GF[$i]}" | emit 0 "$f"; e=${PIPESTATUS[0]}
    fi
    [ "$e" = 0 ] && hit=1
    i=$((i + 1))
  done
  [ "$hit" = 1 ] || RC=1
}

ls_one() {                              # name; uses KIND and RP
  local h=$1 x
  [ "$KIND" = dir ] && h=$h/
  if [ "$LO" = 1 ]; then
    I=0; [ "$KIND" = file ] && size_of "$RP"
    x=-; [ "$KIND" = dir ] && x=d
    printf -v x '%s%8d ' "$x" "$I"; outln "$x$h"
  elif [ "$O1" = 1 ]; then outln "$h"
  else
    if [ $((CW + ${#h})) -ge "$COLS" ] && [ "$CW" -gt 0 ]; then outln ""; CW=0; fi
    x=$((13 - ${#h} % 13)); CW=$((CW + ${#h} + x))
    if [ "$CW" -ge "$COLS" ]; then printf '%s' "$h"; else printf '%s%*s' "$h" "$x" ""; fi
  fi
}
c_ls() {
  local a=1 mu=0 f d LO=0 O1=$OM CW=0
  while [ "$a" -lt "$NW" ] && [[ ${W[$a]} == -* ]]; do
    [[ ${W[$a]} == *l* ]] && LO=1
    [[ ${W[$a]} == *1* ]] && O1=1
    a=$((a + 1))
  done
  [ "$a" -ge "$NW" ] && { W[$NW]=.; NW=$((NW + 1)); }
  [ $((NW - a)) -gt 1 ] && mu=1
  while [ "$a" -lt "$NW" ]; do
    resolve "${W[$a]}"; CW=0
    case "$KIND" in
      file) ls_one "${VP##*/}" ;;
      dir)
        [ "$mu" = 1 ] && outln "${W[$a]}:"
        d=$VP; list_names
        for f in "${NAMES[@]}"; do
          classify "$d/$f"
          case "$KIND" in file|dir) ls_one "$f" ;; esac
        done ;;
      *) err "${W[$a]}: no such file" ;;
    esac
    [ "$CW" -gt 0 ] && outln ""
    a=$((a + 1))
  done
}
c_cd() {
  local p=${W[1]:-/home}
  resolve "$p"
  case "$KIND" in
    dir)  CWD=$VP ;;
    file) err "$p: not a directory" ;;
    *)    err "$p: no such directory" ;;
  esac
}
opts() {                                # -r -f -p -> RR FR, first operand -> A
  RR=0 FR=0 A=1
  while [ "$A" -lt "$NW" ] && [[ ${W[$A]} == -* ]]; do
    [[ ${W[$A]} == *[rR]* ]] && RR=1
    [[ ${W[$A]} == *[fp]* ]] && FR=1
    A=$((A + 1))
  done
}
c_cpmv() {
  local ds sv sr sk sn n tmp="$HOMES/.tmp.$ME.$$.c"
  opts
  [ $((NW - A)) -ge 2 ] || { err "usage: $CM [-r] source dest"; return; }
  ds=${W[$((NW - 1))]}
  if [ $((NW - A)) -gt 2 ]; then
    resolve "$ds"; [ "$KIND" = dir ] || { err "$ds: not a directory"; return; }
  fi
  while [ "$A" -lt $((NW - 1)) ]; do
    n=${W[$A]}; A=$((A + 1))
    resolve "$n"; sv=$VP sr=$RP sk=$KIND sn=${VP##*/}
    if [ "$sk" != file ] && [ "$sk" != dir ] || [ -z "$sr" ]; then err "$n: cannot copy/move"; continue; fi
    if [ "$CM" = mv ] && [ "$WR" != 1 ]; then err "$n: read-only (use /home)"; continue; fi
    if [ "$sk" = dir ] && [ "$RR" = 0 ] && [ "$CM" = cp ]; then err "$n is a folder (use -r)"; continue; fi
    resolve "$ds"
    if [ "$KIND" = dir ]; then VP=$VP/$sn; classify "$VP"; fi
    if [ "$sk" = dir ] && under "$VP" "$sv"; then err "cannot put a folder in itself"; continue; fi
    if [ "$VP" = "$sv" ]; then err "same file"; continue; fi
    if [ "$KIND" = dir ] || { [ "$KIND" = file ] && [ "$sk" = dir ]; }; then err "${VP##*/}: already exists"; continue; fi
    if [ "$KIND" = file ]; then
      [ "$WR" = 1 ] || { err "$ds: read-only (use /home)"; continue; }
    else
      I=1; [ "$CM" = cp ] && node_count "$sr"
      [ "$CM" = mv ] && I=0
      can_create "$ds" "$I" || continue
    fi
    if [ "$CM" = mv ]; then
      under "$CWD" "$sv" && { err "you are inside it"; continue; }
      mv -f "$sr" "$RP" || err "$n: cannot move"
    elif [ "$sk" = dir ]; then cp -R "$sr" "$RP" && chmod -R u+rwX "$RP" || err "$n: cannot copy"
    else
      size_of "$sr"
      if [ "$I" -gt "$MAX_BYTES" ]; then err "$n: too large ($MAX_KB KB max)"; continue; fi
      cat "$sr" > "$tmp" && mv -f "$tmp" "$RP" || { rm -f "$tmp"; err "$n: cannot copy"; }
    fi
  done
}
c_rm() {
  local n
  opts
  [ "$A" -lt "$NW" ] || { [ "$FR" = 1 ] || err "usage: rm [-rf] file..."; return; }
  while [ "$A" -lt "$NW" ]; do
    n=${W[$A]}; A=$((A + 1))
    resolve "$n"
    case "$KIND" in file|dir) ;; *) [ "$FR" = 1 ] || err "$n: no such file"; continue ;; esac
    if [ "$WR" != 1 ]; then err "$n: read-only"; continue; fi
    if [ "$KIND" = dir ] && [ "$RR" = 0 ]; then err "$n is a folder (use -r)"; continue; fi
    if under "$CWD" "$VP"; then err "you are inside it"; continue; fi
    # WR=1 means RP is strictly inside this user's home
    rm -rf "$RP" || err "$n: cannot remove"
  done
}
make_dir() {
  resolve "$1"
  if [ "$KIND" = dir ] && [ "$FR" = 1 ]; then return; fi
  case "$KIND" in dir|file) err "$1: exists"; return ;; esac
  can_create "$1" && { mkdir "$RP" || err "$1: cannot create"; }
}
c_mkdir() {
  local n p
  opts
  [ "$A" -lt "$NW" ] || { err "usage: mkdir [-p] dir"; return; }
  while [ "$A" -lt "$NW" ]; do
    n=${W[$A]}; A=$((A + 1))
    if [ "$FR" = 1 ]; then
      p=""
      while [[ $n == */* ]]; do
        p=$p${n%%/*}/; n=${n#*/}
        make_dir "$p"; [ "$RC" = 0 ] || return
      done
      n=$p$n
    fi
    make_dir "$n"
  done
}
c_touch() {
  local a=1
  while [ "$a" -lt "$NW" ]; do
    resolve "${W[$a]}"
    case "$KIND" in
      file|dir) ;;
      *) can_create "${W[$a]}" && { : > "$RP" || err "${W[$a]}: cannot create"; } ;;
    esac
    a=$((a + 1))
  done
}
c_test() {
  local m=$NW a=1 ok=1 ng=0 x y k v
  [ "$CM" = '[' ] && m=$((NW - 1))
  [ "$m" -gt 1 ] && [ "${W[1]}" = '!' ] && { ng=1; a=2; }
  case $((m - a)) in
    1) [ -n "${W[$a]}" ] && ok=0 ;;
    2) k=${W[$a]} v=${W[$((a + 1))]}
       case "$k" in
         -z) [ -z "$v" ] && ok=0 ;;
         -n) [ -n "$v" ] && ok=0 ;;
         -e|-f|-d)
           resolve "$v"
           case "$k$KIND" in -efile|-edir|-ffile|-ddir) ok=0 ;; esac ;;
       esac ;;
    3) k=${W[$((a + 1))]} v=${W[$((a + 2))]}
       to_int "${W[$a]}"; x=$I; to_int "$v"; y=$I
       case "$k" in
         =|==) [ "${W[$a]}" = "$v" ] && ok=0 ;;
         !=)   [ "${W[$a]}" != "$v" ] && ok=0 ;;
         -eq)  [ "$x" -eq "$y" ] && ok=0 ;;   -ne) [ "$x" -ne "$y" ] && ok=0 ;;
         -lt)  [ "$x" -lt "$y" ] && ok=0 ;;   -le) [ "$x" -le "$y" ] && ok=0 ;;
         -gt)  [ "$x" -gt "$y" ] && ok=0 ;;   -ge) [ "$x" -ge "$y" ] && ok=0 ;;
       esac ;;
  esac
  [ "$ng" = 1 ] && ok=$((1 - ok))
  RC=$ok
}
c_history() {
  local i=0
  while [ "$i" -lt "$HC" ]; do outln " $((i + 1))  ${HI[$i]}"; i=$((i + 1)); done
}

# ============================================================ processes
# As on comix64 these are pretend, cooperative jobs, not processes of the host.
# JK: 0 free, 1 sleep, 2 oomkiller, 3 hog, 4 other. They move on while the shell
# waits. Memory is made up too, so that oomkiller has something to do.
fmem() {                                # -> F
  local x=0
  F=16000
  while [ "$x" -lt 8 ]; do F=$((F - JM[x])); x=$((x + 1)); done
  [ "$F" -lt 0 ] && F=0
  return 0
}
spawn() {
  local g=$1 j=0 h=${1%% *} r
  while [ "$j" -lt 8 ] && [ "${JK[$j]}" != 0 ]; do j=$((j + 1)); done
  if [ "$j" = 8 ]; then scrln "highway: too many processes"; RC=1; return; fi
  JK[$j]=4 JW[$j]=$SECONDS JS[$j]=$SECONDS JC[$j]=$g JM[$j]=$((32 + ${#g}))
  ID=$((ID + 1)); JP[$j]=$ID JN[$j]=$h
  case "$h" in
    oomkiller) JK[$j]=2; TH=4000; [[ $g == *' '* ]] && { to_int "${g#* }"; TH=$I; } ;;
    hog)       JK[$j]=3 ;;
    sleep)
      JK[$j]=1; to_int "${g#sleep}"; [ "$I" -gt 86400 ] && I=86400
      JW[$j]=$((SECONDS + I)); r=""
      case "$g" in *'&&'*) r=${g#*&&} ;; esac
      JC[$j]=$r ;;
  esac
  scrln "[$((j + 1))] $ID"
}
reap() { JK[$1]=0 JC[$1]="" JM[$1]=0; }
tick() {                                # IP=1: idle at the prompt. PR=1: printed
  local t c m u x
  PR=0; t=0
  while [ "$t" -lt 8 ]; do
    if [ "${JK[$t]}" != 0 ] && [ "$SECONDS" -ge "${JW[$t]}" ]; then
      case "${JK[$t]}" in
        2) JW[$t]=$((SECONDS + 2)); fmem
           if [ "$F" -le "$TH" ]; then
             m=-1 u=0 x=0
             while [ "$x" -lt 8 ]; do
               [ "${JK[$x]}" != 0 ] && [ "${JK[$x]}" != 2 ] && [ "${JM[$x]}" -gt "$u" ] && { u=${JM[$x]}; m=$x; }
               x=$((x + 1))
             done
             if [ "$m" -ge 0 ]; then
               PR=1; scrln ""; scrln "oomkiller: $F free, killing ${JN[$m]} ${JP[$m]}"; reap "$m"
             fi
           fi ;;
        3) JW[$t]=$((SECONDS + 1)); [ "${JM[$t]}" -lt 14880 ] && JM[$t]=$((JM[t] + 480)) ;;
        *) if [ "$IP" = 1 ]; then
             c=${JC[$t]}; reap "$t"; PR=1
             scrln ""; scrln "[$((t + 1))] done ${JN[$t]}"
             [ -n "$c" ] && { run_line "$c"; return; }
           fi ;;
      esac
    fi
    t=$((t + 1))
  done
}
hms() { printf -v HMS '%d:%02d:%02d' $(($1 / 3600)) $(($1 / 60 % 60)) $(($1 % 60)); }
pline() {                               # job slot, or -1 for the shell -> L
  local k=run
  if [ "$1" -lt 0 ]; then hms "$SECONDS"; printf -v L '%4d %-6s%s%7d  %s' 1 run "$HMS" 6000 highway; return; fi
  [ "${JK[$1]}" = 1 ] && k=sleep
  hms $((SECONDS - JS[$1])); printf -v L '%4d %-6s%s%7d  %s' "${JP[$1]}" "$k" "$HMS" "${JM[$1]}" "${JN[$1]:0:12}"
}
PSHEAD=" pid state   time    mem  name"
c_ps() {
  local u=0
  outln "$PSHEAD"; pline -1; outln "$L"
  while [ "$u" -lt 8 ]; do [ "${JK[$u]}" != 0 ] && { pline "$u"; outln "$L"; }; u=$((u + 1)); done
}
findp() {                               # pid -> J, or fails
  J=0
  while [ "$J" -lt 8 ]; do [ "${JK[$J]}" != 0 ] && [ "${JP[$J]}" = "$1" ] && return 0; J=$((J + 1)); done
  return 1
}
c_kill() {
  local a=1 v
  [[ ${W[1]} == -* ]] && a=2
  [ "$a" -lt "$NW" ] || { err "usage: kill [-9] pid"; return; }
  while [ "$a" -lt "$NW" ]; do
    to_int "${W[$a]}"; v=$I
    if [[ ${W[$a]} == %* ]]; then
      to_int "${W[$a]#%}"; v=-1
      [ "$I" -ge 1 ] && [ "$I" -le 8 ] && v=${JP[$((I - 1))]}
    fi
    if [ "$v" = 1 ]; then err "cannot kill highway (use exit)"
    elif findp "$v"; then reap "$J"
    else err "${W[$a]}: no such process"; fi
    a=$((a + 1))
  done
}
c_killall() {
  local u=0 m=0
  [ "$NW" -gt 1 ] || { err "usage: killall name"; return; }
  while [ "$u" -lt 8 ]; do
    [ "${JK[$u]}" != 0 ] && [ "${JN[$u]}" = "${W[1]}" ] && { reap "$u"; m=1; }
    u=$((u + 1))
  done
  [ "$m" = 1 ] || err "${W[1]}: no process found"
}
c_timealive() {
  if [ "$NW" -lt 2 ]; then hms "$SECONDS"; outln "system up $HMS"; return; fi
  to_int "${W[1]}"
  if [ "$I" = 1 ]; then hms "$SECONDS"; outln "highway alive $HMS"
  elif findp "$I"; then hms $((SECONDS - JS[J])); outln "${JN[$J]} alive $HMS"
  else err "${W[1]}: no such process"; fi
}
c_sleep() {
  local end t=$SECONDS
  [ "$NW" -gt 1 ] || { err "usage: sleep seconds"; return; }
  to_int "${W[1]}"
  # No more than the idle timeout per command line, so nobody holds a line forever
  [ $((I + WAITED)) -gt "$IDLE" ] && I=$((IDLE - WAITED))
  end=$((SECONDS + I))
  while [ "$SECONDS" -lt "$end" ] && [ "$INTR" = 0 ]; do
    if getkey; then [ "$K" = "$CTRL_C" ] && { INTR=1; SEEN_C=1; RC=130; }
    else IP=0; tick; fi
  done
  WAITED=$((WAITED + SECONDS - t))
}
c_gtop() {
  local u bar t=$SECONDS next
  cls
  while :; do
    hms "$SECONDS"; fmem; next=$((SECONDS + 2))
    u=$(((16000 - F) * 20 / 16000)); printf -v bar '%*s' "$u" ""; bar=${bar// /#}
    scr "${ESC}[H"
    scrln "$REV gtop $NOR  up $HMS$EOL"
    printf 'mem [%-20s]\033[K\r\n    %d bytes free\033[K\r\n\033[K\r\n' "$bar" "$F" >&6
    scrln "$REV$PSHEAD       $NOR$EOL"
    pline -1; scrln "$L$EOL"
    u=0
    while [ "$u" -lt 8 ]; do [ "${JK[$u]}" != 0 ] && { pline "$u"; scrln "$L$EOL"; }; u=$((u + 1)); done
    scr "$EOL"; scrln ""; scr "q quit   k kill $EOL"
    [ "$PR" = 1 ] && PR=0
    while [ "$SECONDS" -lt "$next" ]; do
      if getkey; then
        case "$K" in
          q|"$CTRL_C") INTR=0; WAITED=$((WAITED + SECONDS - t)); cls; return ;;
          k) scrln ""; edit_line "kill pid? " 0; to_int "$LINE"; findp "$I" && reap "$J"
             cls; break ;;
        esac
      else
        idle_check; IP=0; tick; [ "$PR" = 1 ] && { cls; break; }
      fi
    done
  done
}

# ============================================================ basic
# Runs the BBS's own sandboxed interpreter, basic.awk, which opens no files but
# the program it is given.
feed() {
  while edit_line "" 0; do
    if [ "$1" = prompt ]; then
      case "$LINE" in [Bb][Yy][Ee]|[Qq][Uu][Ii][Tt]|[Ee][Xx][Ii][Tt]|[Bb][Aa][Cc][Kk]) break ;; esac
    fi
    printf '%s\n' "$LINE"
  done
}
c_basic() {
  local t=$SECONDS mode=prompt f=""
  [ -f "$DIR/basic.awk" ] || { err "basic.awk is missing"; return; }
  if [ "$NW" -gt 1 ]; then
    f=${W[1]}; [ "$f" = -f ] && f=${W[2]}
    resolve "$f"
    [ -n "$f" ] && [ "$KIND" = file ] || { err "$f: no such file"; return; }
    f=$RP mode=door
  else scrln "bye leaves. to keep a program, write it with mini and run basic -f file"; fi
  feed "$mode" | awk -v MODE="$mode" -v PROGFILE="$f" -v MAXSTEPS="$BSTEPS" -v MAXOUT="$BOUT" -f "$DIR/basic.awk" >&6
  scrln ""
  LASTKEY=$SECONDS WAITED=$((WAITED + SECONDS - t))
}

# ============================================================ tinyjs
# tinyjs.awk opens no files: it sends requests here, and js_host serves them under
# the same path and size rules as every other command. The answers go back by a fifo.
js_host() {
  local m c tmp="$HOMES/.tmp.$ME.$$.w"
  while IFS= read -r m; do
    c=${m:1}
    case "$m" in
      O*) scrln "$c" ;;
      P*) scr "$c" ;;
      I*) edit_line "$c" 0; printf '%s\n' "$LINE" ;;
      E*) resolve "$c"; case "$KIND" in file|dir) echo 1 ;; *) echo 0 ;; esac ;;
      R*) resolve "$c"
          if [ -n "$c" ] && [ "$KIND" = file ]; then
            awk '{ gsub(/\t/, "    "); gsub(/[[:cntrl:]]/, ""); print "+" $0 }' < "$RP"; echo .
          else echo '!'; fi ;;
      W*) IFS= read -r m || return 1
          printf '%b' "$m" > "$tmp"; RC=0         # its only escapes are \\ and \n
          if [ -n "$c" ] && store "$tmp" "$c" 0; then echo 1; else rm -f "$tmp"; echo 0; fi ;;
      X*) to_int "$c"; return "$I" ;;
    esac
  done
  return 1
}
c_tinyjs() {
  local t=$SECONDS mode=repl arg="" fifo="$HOMES/.tmp.$ME.$$.f"
  [ -f "$DIR/tinyjs.awk" ] || { err "tinyjs.awk is missing"; return; }
  if [ "${W[1]}" = -e ]; then mode=code arg=${W[2]}
  elif [ "$NW" -gt 1 ]; then
    mode=file arg=${W[1]}; resolve "$arg"
    [ -n "$arg" ] && [ "$KIND" = file ] || { err "$arg: no such file"; return; }
  fi
  rm -f "$fifo"; mkfifo "$fifo" || { err "cannot start"; return; }
  JSMODE=$mode JSARG=$arg awk -v MAXSTEPS="$((BSTEPS * 2))" -v MAXOUT="$BOUT" -f "$DIR/tinyjs.awk" < "$fifo" |
    js_host > "$fifo"
  RC=$?
  rm -f "$fifo"
  LASTKEY=$SECONDS WAITED=$((WAITED + SECONDS - t))
}

# ============================================================ mini, the editor
m_row() {                               # draw text line $1
  local r=$(($1 - TP)) h=""
  [ "$r" -ge 0 ] && [ "$r" -lt "$TR" ] || return
  [ "$1" -lt "$NL_" ] && h=${LN[$1]}
  if [ "$1" = "$CL" ]; then h=${h:$HS:$MW}; else h=${h:0:$MW}; fi
  [[ $h == *[[:cntrl:]]* ]] && h=${h//[[:cntrl:]]/ }
  printf '\033[%d;1H%s\033[K' $((r + 2)) "$h" >&6
}
m_all()    { local i=$TP; while [ "$i" -lt $((TP + TR)) ]; do m_row "$i"; i=$((i + 1)); done; }
m_bar()    { local s; printf -v s '%-*s' "$MW" "${2:0:$MW}"; printf '\033[%d;1H%s%s%s' "$1" "$REV" "$s" "$NOR" >&6; }
m_status() { m_bar $((ROWS - 1)) "$MS"; MS=""; MSON=$1; }
m_title()  { m_bar 1 " mini  $FN$([ "$MD" = 1 ] && echo ' *')"; }
m_view() {                              # keep the cursor visible
  local x=0
  [ "$CL" -lt "$TP" ] && { TP=$CL; RF=1; }
  [ "$CL" -ge $((TP + TR)) ] && { TP=$((CL - TR + 1)); RF=1; }
  [ "$CX" -ge "$MW" ] && x=$((CX - MW + 1))
  if [ "$x" != "$HS" ]; then HS=$x; m_row "$CL"; fi
  [ "$RF" = 1 ] && { m_all; RF=0; }
  printf '\033[%d;%dH' $((CL - TP + 2)) $((CX - HS + 1)) >&6
}
m_ask() {                               # question on the status row -> AN
  AN=""
  while :; do
    MS="$1${AN}_"; m_status 1
    until getkey; do idle_check; done
    case "$K" in
      "$CR"|$'\n') m_status 0; return ;;
      "$CTRL_C") AN=""; m_status 0; return ;;
      $'\b'|$'\177'|$'\024') AN=${AN%?} ;;
      [[:print:]]) [ "${#AN}" -lt 64 ] && AN=$AN$K ;;
    esac
  done
}
m_save() {
  local tmp="$HOMES/.tmp.$ME.$$.m" p
  m_ask "save as [$FN]: "; [ -z "$AN" ] && AN=$FN
  if [ -z "$AN" ]; then MS="not saved"; return 1; fi
  resolve "$AN"
  if [ "$KIND" = dir ]; then MS="that is a folder"; return 1; fi
  if [ "$KIND" = bad ]; then MS="bad name or no such folder"; return 1; fi
  if [ "$WR" != 1 ]; then MS="read-only, save in /home"; return 1; fi
  if [ "$KIND" = none ]; then
    node_count "$H"
    if [ "$I" -gt "$MAX_NODES" ]; then MS="filesystem full"; return 1; fi
  fi
  p=$RP
  if [ "$NL_" = 1 ] && [ -z "${LN[0]}" ]; then : > "$tmp"; else printf '%s\n' "${LN[@]}" > "$tmp"; fi
  size_of "$tmp"
  if [ "$I" -gt "$MAX_BYTES" ]; then rm -f "$tmp"; MS="too large: $MAX_KB KB max"; return 1; fi
  if [ "$I" -lt "$SZ" ] && [ "$SZ" -gt 1 ] || ! mv -f "$tmp" "$p"; then rm -f "$tmp"; MS="cannot write"; return 1; fi
  FN=$AN MD=0 MS="wrote $NL_ lines"
}
m_fits() { [ $((SZ + $1)) -le "$MAX_BYTES" ] && return 0; MS="file full: $MAX_KB KB max"; return 1; }
m_ins() {                               # new line $2 before line $1
  if [ "$NL_" -ge 50000 ]; then MS="too many lines"; return 1; fi
  LN=("${LN[@]:0:$1}" "$2" "${LN[@]:$1}"); NL_=$((NL_ + 1))
}
m_del() {                               # remove line $1
  if [ "$NL_" -le 1 ]; then LN=(""); return; fi
  LN=("${LN[@]:0:$1}" "${LN[@]:$(($1 + 1))}"); NL_=$((NL_ - 1))
}
c_mini() {
  local FN=${W[1]} MW=$((COLS - 1)) TR=$((ROWS - 3)) TP=0 CL=0 CX=0 HS=0 MD=0 RF=1 MS="" MSON=0
  local NL_=0 SZ=0 CUT="" FS_="" AN a om j n t=$SECONDS l
  local -a LN
  if [ -n "$FN" ]; then
    resolve "$FN"
    case "$KIND" in
      file)
        while IFS= read -r l || [ -n "$l" ]; do
          LN[$NL_]=$l; NL_=$((NL_ + 1)); SZ=$((SZ + ${#l} + 1))
          [ "$NL_" -gt 50000 ] && { err "$FN: too many lines (50000 max)"; return; }
        done < "$RP" ;;
      dir)  err "$FN: is a directory"; return ;;
      none) MS="new file" ;;
      *)    err "$FN: bad name or no such folder"; return ;;
    esac
  fi
  [ "$NL_" = 0 ] && { LN=(""); NL_=1; SZ=1; }
  [ "$PETSCII" = 1 ] && printf '\033[?9001h' >&6
  cls
  printf '\033[%d;1H%s' "$ROWS" "^O save ^X exit ^K cut ^U paste ^W find" >&6
  while :; do
    m_title
    if [ -n "$MS" ]; then m_status 1; elif [ "$MSON" != 0 ]; then m_status 0; fi
    m_view
    until getkey; do idle_check; done
    a=${LN[$CL]} om=$CL
    case "$K" in
      $'\030')                          # ^X
        [ "$MD" = 0 ] && break
        MS="save changes? y/n (^C cancels)"; m_status 1
        until getkey; do idle_check; done
        case "$K" in y|Y) m_save && break ;; n|N) break ;; esac ;;
      $'\017') m_save ;;                # ^O
      $'\013')                          # ^K
        CUT=$a; [ "$NL_" -gt 1 ] && SZ=$((SZ - ${#a} - 1)) || SZ=1
        m_del "$CL"; MD=1 RF=1 CX=0 ;;
      $'\025')                          # ^U
        m_fits $((${#CUT} + 1)) && m_ins "$CL" "$CUT" && { SZ=$((SZ + ${#CUT} + 1)); CL=$((CL + 1)); MD=1 RF=1 CX=0; } ;;
      $'\027')                          # ^W
        m_ask "search: "; [ -z "$AN" ] && AN=$FS_; FS_=$AN
        if [ -n "$AN" ]; then
          j=$CL n=0 l=$((CX + 1))
          while [ "$n" -le "$NL_" ]; do
            a=${LN[$j]:$l}
            if [[ $a == *"$AN"* ]]; then a=${a%%"$AN"*}; CL=$j CX=$((l + ${#a})); break; fi
            j=$((j + 1)); [ "$j" -ge "$NL_" ] && j=0
            l=0 n=$((n + 1))
          done
          [ "$n" -gt "$NL_" ] && MS="not found"
        fi ;;
      "$CR"|$'\n')
        if m_fits 1 && m_ins $((CL + 1)) "${a:$CX}"; then
          LN[$CL]=${a:0:$CX}; SZ=$((SZ + 1)) CL=$((CL + 1)) CX=0 HS=0 MD=1 RF=1
        fi ;;
      $'\b'|$'\177'|$'\024'|DEL)
        if [ "$K" = DEL ]; then         # delete = step right, then backspace
          if [ "$CX" -lt "${#a}" ]; then CX=$((CX + 1))
          elif [ "$CL" -lt $((NL_ - 1)) ]; then CL=$((CL + 1)) CX=0; a=${LN[$CL]}
          else continue; fi
        fi
        if [ "$CX" -gt 0 ]; then
          LN[$CL]=${a:0:$((CX - 1))}${a:$CX}; CX=$((CX - 1)) SZ=$((SZ - 1)) MD=1; m_row "$CL"
        elif [ "$CL" -gt 0 ]; then
          j=$CL CL=$((CL - 1)); CX=${#LN[$CL]}; LN[$CL]=${LN[$CL]}$a
          m_del "$j"; SZ=$((SZ - 1)) MD=1 RF=1
        fi ;;
      UP)    CL=$((CL - 1)) ;;
      DOWN)  CL=$((CL + 1)) ;;
      LEFT)  CX=$((CX - 1)); if [ "$CX" -lt 0 ] && [ "$CL" -gt 0 ]; then CL=$((CL - 1)); CX=${#LN[$CL]}; fi ;;
      RIGHT) CX=$((CX + 1)); if [ "$CX" -gt "${#a}" ] && [ "$CL" -lt $((NL_ - 1)) ]; then CL=$((CL + 1)) CX=0; fi ;;
      HOME|$'\001') CX=0 ;;
      END|$'\005')  CX=${#a} ;;
      PGUP)  CL=$((CL - TR + 1)) ;;
      PGDN)  CL=$((CL + TR - 1)) ;;
      [[:print:]])
        m_fits 1 && { LN[$CL]=${a:0:$CX}$K${a:$CX}; CX=$((CX + 1)) SZ=$((SZ + 1)) MD=1; m_row "$CL"; } ;;
    esac
    [ "$CL" -lt 0 ] && CL=0
    [ "$CL" -ge "$NL_" ] && CL=$((NL_ - 1))
    [ "$CX" -lt 0 ] && CX=0
    [ "$CX" -gt "${#LN[$CL]}" ] && CX=${#LN[$CL]}
    if [ "$om" != "$CL" ] && [ "$HS" -gt 0 ]; then HS=0; m_row "$om"; fi
  done
  [ "$PETSCII" = 1 ] && printf '\033[?9001l' >&6
  cls
  INTR=0 SEEN_C=0 WAITED=$((WAITED + SECONDS - t))
}

# ============================================================ boot
seed() { [ -e "$1" ] || cat > "$1"; }
setup() {
  local f p
  mkdir -p "$ETC" "$HOMES" || { echo "comixsh: cannot create $DIR/comix" >&2; exit 1; }
  seed "$ETC/motd" <<'EOF'
Welcome to comix64!
Type help for commands.
EOF
  seed "$ETC/profile" <<'EOF'
cat /etc/motd
oomkiller
EOF
  if [ -L "$H" ]; then echo "comixsh: $H is a symbolic link" >&2; exit 1; fi
  if [ ! -d "$H" ]; then
    mkdir "$H" || exit 1
    seed "$H/fruit.txt" <<'EOF'
apple
banana
Cherry
date
elderberry
EOF
    seed "$H/hello.sh" <<'EOF'
# highway demo
name=world
echo "hello $name"
for f in a b c; do echo item $f; done
i=0
while [ $i -lt 3 ]; do i=$((i+1)); printf "%d " $i; done
echo
if [ -f /etc/motd ]; then echo motd ok; else echo no motd; fi
ls /etc | grep -i MOT
EOF
    seed "$H/demo.bas" <<'EOF'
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
EOF
    seed "$H/hello.js" <<'EOF'
var u = require("util");
function fib(n) { if (n < 2) return n; return fib(n-1) + fib(n-2); }
console.log("fib(7) =", fib(7));
var a = [1, 2, 3];
a.push(4);
for (var i = 0; i < a.length; i++) { a[i] = u.square(a[i]); }
console.log(a.join(","), u.name);
var o = {x: 1}; o.x += 5; o["y"] = "z";
console.log(o.x + o.y, typeof o, "abc".toUpperCase());
EOF
    seed "$H/util.js" <<'EOF'
exports.square = function(n) { return n * n; };
exports.name = "util";
EOF
  fi
  set +f; shopt -s nullglob              # temp files of sessions that were cut off
  for f in "$HOMES/.tmp.$ME."*; do
    p=${f#"$HOMES/.tmp.$ME."}; to_int "${p%%.*}"
    [ "$I" -gt 1 ] && ! kill -0 "$I" 2>/dev/null && rm -f "$f"
  done
  shopt -u nullglob; set -f
}
cleanup() {
  set +f; rm -f "$HOMES/.tmp.$ME.$$."*
  [ -n "$TTY" ] && stty "$TTY" <&5
}

setup
exec 5<&0 6>&1 </dev/null
TTY=""
if [ -t 5 ]; then                       # started by hand in a terminal
  TTY=$(stty -g <&5)
  f=$(stty size <&5); to_int "${f% *}"; [ "$I" -gt 5 ] && ROWS=$I
  to_int "${f#* }"; [ "$I" -gt 20 ] && COLS=$I
  stty -echo -icanon -icrnl -ixon -iexten min 1 time 0 <&5
fi
trap cleanup EXIT
trap 'INTR=1' USR1 INT                  # xfer.pl sends USR1 when the caller types ^C
# Second line of defence behind the check in "store": the kernel will not let any
# file grow past the limit. (8 KB more, so that "store" can tell it was too big.)
trap '' XFSZ
ulimit -f $((MAX_KB + 8))
ulimit -c 0

CWD=/home RC=0 NV=0 HC=0 ID=1 TH=4000 IP=0 PR=0 NSEG=1 OM=0 HP=0 NL=$'\r\n'
INTR=0 SEEN_C=0 OVER=0 STEPS=0 T0=0 WAITED=0 LASTKEY=0 NP=0 PC=0 FS=0 FULL=0
JK=(0 0 0 0 0 0 0 0) JM=(0 0 0 0 0 0 0 0) JP=(0 0 0 0 0 0 0 0)
SECONDS=0
cls
run_line "sh /etc/profile"
while :; do
  edit_line "$ME@c64:${CWD:-/}\$ " 1
  [ -n "$LINE" ] || continue
  if [ "$HC" = 0 ] || [ "${HI[$((HC - 1))]}" != "$LINE" ]; then
    if [ "$HC" -ge 50 ]; then HI=("${HI[@]:1}"); HC=49; fi
    HI[$HC]=$LINE; HC=$((HC + 1))
  fi
  run_line "$LINE"
done
