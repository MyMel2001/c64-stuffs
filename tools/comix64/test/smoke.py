#!/usr/bin/env python3
"""End-to-end check in VICE. Run python3 build.py first."""
import sys, time
import emu

# (command line, text that must appear in its output)
SHELL = [
    ("sh hello.sh", ["hello world", "item c", "1 2 3", "motd ok", "\nmotd"]),
    ("cat fruit.txt | grep -in e", ["1:apple", "3:Cherry"]),
    ("echo hi > n; echo more >> n; cat n | grep -c .", ["\n2\n"]),
    ("mkdir -p /t/a; cp -r /t u; mv u/a u/b; ls u; rm -r /t u", ["b/"]),
    ("if false; then echo no; else echo yes; fi", ["\nyes"]),
    ("echo $((2+3*4)) '$x' | grep -F '$'", ["14 $x"]),
    ("printf '%s-%d\\n' a 5; ls /nope || echo caught", ["a-5", "caught"]),
    ("sleep 500 &", ["[2]"]),
    ("ps", ["oomkiller", "sleep"]),
    ("killall sleep; ps | grep -c sleep", ["\n0"]),
    ("tinyjs hello.js", ["fib(7) = 13", "1,4,9,16 util", "6z object ABC"]),
    ("basic -f demo.bas", ["com 5", "done"]),
    ("telnet -b 9600 host", ["unsupported baud rate 9600"]),
    ("telnet -s -b 7 host", ["unsupported baud rate 7"]),
]

def main():
    failed = 0
    emu.start()
    emu.settle(120)
    for line, wanted in SHELL:
        emu.keys("clear\n")
        emu.settle()
        emu.keys(line + "\n")
        out = emu.settle(200)
        # skip the echoed command: keep what follows the line(s) it was typed on
        body = "\n" + "\n".join(out.split("\n")[(len(line) + 19) // 40 + 1:])
        ok = all(w in body for w in wanted)
        failed += not ok
        print("ok  " if ok else "FAIL", line)
        if not ok:
            print(out)
    emu.stop()
    print("%d of %d failed" % (failed, len(SHELL)))
    sys.exit(1 if failed else 0)

if __name__ == "__main__":
    main()
