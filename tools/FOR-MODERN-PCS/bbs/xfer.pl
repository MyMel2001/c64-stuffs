#!/usr/bin/env perl
# xfer.pl - telnet-aware line input and XMODEM / YMODEM file transfer for bbs.sh.
# Talks to the caller on stdin/stdout. Uses core Perl only.
#
#   xfer.pl line TIMEOUT SKIP_LF PENDING ECHO   prints <skip_lf><saw_telnet><pending:3><text>
#   xfer.pl petscii                         stdin ASCII -> stdout PETSCII (NUL escapes a raw byte)
#   xfer.pl keys SKIP_LF CMD...             runs CMD, feeding it the caller's keys
#   xfer.pl shell SKIP_LF CMD...            the same for comixsh.sh: ^C also sends USR1 to CMD
#                                           and its children, and more C64 keys are translated
#   xfer.pl send TELNET x|k|y FILE
#   xfer.pl recv TELNET x|y DIR MAX_BYTES    x saves DIR/xmodem, y saves DIR/<sent name>
#
# Exit status: 0 ok, 1 failed or cancelled, 2 file too large.
use strict;
use warnings;

use constant { SOH => 1, STX => 2, EOT => 4, ACK => 6, NAK => 21, CAN => 24, SUB => 26 };
use constant { SE => 240, SB => 250, WILL => 251, WONT => 252, DO => 253, DONT => 254, IAC => 255 };

binmode STDIN;
binmode STDOUT;
$SIG{PIPE} = 'IGNORE';

my $telnet = 0;                  # the caller speaks telnet, so IAC must be escaped
my ($cr_in, $cr_out) = (0, 0);   # peer refused BINARY, so CR travels as CR NUL
my $last_cr = 0;
my ($iac, $verb) = (0, 0);       # telnet command parser state

# ---------------------------------------------------------------- input
# One byte straight off the wire. No buffering, so nothing is lost when we exit.
our $on_hangup;                  # run_keys sets this to stop its child
our $shell_mode = 0;             # run_keys: feeding comixsh.sh
sub raw_byte {
  my ($timeout) = @_;
  my $bits = '';
  vec($bits, fileno(STDIN), 1) = 1;
  return undef unless select($bits, undef, undef, $timeout) > 0;
  my $n = sysread(STDIN, my $c, 1);
  if (!$n) { $on_hangup->() if $on_hangup; exit($on_hangup ? 98 : 1) }   # caller hung up (98 tells bbs.sh)
  return ord $c;
}

# One data byte with telnet commands removed, or undef after $timeout quiet seconds.
sub get_byte {
  my ($timeout, $parse) = @_;
  $parse = $telnet unless defined $parse;
  while (defined(my $b = raw_byte($timeout))) {
    if ($iac == 0) {
      if ($parse && $b == IAC) { $iac = 1; next }
      if ($cr_in && $last_cr && $b == 0) { $last_cr = 0; next }
      $last_cr = ($b == 13);
      return $b;
    }
    elsif ($iac == 1) {
      $telnet = 1;
      if    ($b == IAC)                { $iac = 0; return IAC }
      elsif ($b >= WILL && $b <= DONT) { $verb = $b; $iac = 2 }
      elsif ($b == SB)                 { $iac = 3 }
      elsif ($b == 244 && $shell_mode) { $iac = 0; return 3 }   # Interrupt Process: ^C
      else                             { $iac = 0 }
    }
    elsif ($iac == 2) {
      if ($b == 0) {             # BINARY
        $cr_in  = 1 if $verb == WONT;
        $cr_out = 1 if $verb == DONT;
      }
      $iac = 0;
    }
    elsif ($iac == 3) { $iac = 4 if $b == IAC }
    else              { $iac = ($b == SE) ? 0 : 3 }
  }
  return undef;
}

sub drain {
  my ($quiet) = @_;
  my $end = time + 15;
  while (time < $end && defined get_byte($quiet)) { }
}

# ---------------------------------------------------------------- output
sub put_raw {
  my ($s) = @_;
  my $off = 0;
  while ($off < length $s) {
    my $n = syswrite(STDOUT, $s, length($s) - $off, $off);
    exit 1 unless $n;
    $off += $n;
  }
}

sub put {
  my ($s) = @_;
  if ($telnet) {
    $s =~ s/\r/\r\0/g if $cr_out;
    $s =~ s/\xff/\xff\xff/g;
  }
  put_raw($s);
}

sub put_byte { put(chr $_[0]) }

sub binary_on  { put_raw(pack('C*', IAC, WILL, 0, IAC, DO, 0)) if $telnet }
sub binary_off { put_raw(pack('C*', IAC, WONT, 0, IAC, DONT, 0)) if $telnet }

sub finish {
  my ($status) = @_;
  put(chr(CAN) x 5 . "\b" x 5) if $status;
  drain(1);
  ($cr_in, $cr_out) = (0, 0);
  binary_off();
  drain(0.3);
  exit $status;
}

# ---------------------------------------------------------------- blocks
sub crc16 {
  my $crc = 0;
  for my $b (unpack 'C*', $_[0]) {
    $crc ^= $b << 8;
    for (1 .. 8) { $crc = ($crc & 0x8000) ? (($crc << 1) ^ 0x1021) & 0xFFFF : ($crc << 1) & 0xFFFF }
  }
  return $crc;
}

sub sum8 { return unpack('%32C*', $_[0]) & 0xFF }

# Waits for one of the wanted bytes, ignoring anything else. Two CANs abort.
sub expect {
  my ($timeout, %want) = @_;
  my $cans = 0;
  my $end = time + $timeout;
  while (time < $end) {
    my $b = get_byte(1);
    next unless defined $b;
    if ($b == CAN) { finish(1) if ++$cans >= 2; next }
    $cans = 0;
    return $b if $want{$b};
  }
  return undef;
}

sub send_block {
  my ($num, $data, $crc) = @_;
  my $head = length($data) == 1024 ? STX : SOH;
  my $block = pack('CCC', $head, $num & 0xFF, 255 - ($num & 0xFF)) . $data
            . ($crc ? pack('n', crc16($data)) : pack('C', sum8($data)));
  for (1 .. 10) {
    put($block);
    my $r = expect(10, ACK, 1, NAK, 1);
    return if defined $r && $r == ACK;
  }
  finish(1);
}

sub send_eot {
  for (1 .. 10) {
    put_byte(EOT);
    my $r = expect(10, ACK, 1, NAK, 1);
    return if defined $r && $r == ACK;
  }
  finish(1);
}

# The receiver starts the transfer: 'C' asks for CRC, NAK for checksum.
sub wait_start {
  my $r = expect(90, ord('C'), 1, NAK, 1);
  finish(1) unless defined $r;
  return $r == ord('C');
}

sub send_file {
  my ($proto, $path) = @_;
  open my $fh, '<:raw', $path or finish(1);
  my $left = -s $fh;
  my $crc = wait_start();

  if ($proto eq 'y') {
    (my $name = $path) =~ s{.*/}{};
    my $hdr = sprintf("%s\0%d %o", $name, $left, (stat $fh)[9]);
    send_block(0, $hdr . "\0" x (128 - length $hdr), $crc);
    $crc = wait_start();
  }

  my $num = 1;
  while ($left > 0) {
    my $size = ($proto ne 'x' && $crc && $left > 128) ? 1024 : 128;
    my $got = read($fh, my $data, $size);
    finish(1) unless $got;
    $left -= $got;
    send_block($num++, $data . chr(SUB) x ($size - $got), $crc);
  }
  send_eot();

  if ($proto eq 'y') {           # an all-zero header ends the batch
    send_block(0, "\0" x 128, wait_start());
  }
  finish(0);
}

# Reads the rest of a block after SOH/STX. Returns (number, data) or nothing.
sub read_block {
  my ($size, $crc) = @_;
  my @in;
  for (1 .. $size + 3 + ($crc ? 1 : 0)) {
    my $b = get_byte(10);
    return unless defined $b;
    push @in, $b;
  }
  my ($num, $inv) = splice @in, 0, 2;
  my $check = $crc ? (($in[-2] << 8) | $in[-1]) : $in[-1];
  splice @in, $crc ? -2 : -1;
  my $data = pack 'C*', @in;
  return unless $num + $inv == 255 && $check == ($crc ? crc16($data) : sum8($data));
  return ($num, $data);
}

# Receives blocks until EOT. $first is the number of the first block expected.
# Calls $sink->(number, data) once per new block, then returns.
sub recv_blocks {
  my ($first, $start, $sink) = @_;
  my ($next, $started, $errors, $tries, $cans, $eots) = ($first, 0, 0, 0, 0, 0);
  my $crc = 1;
  put_byte($start);
  while (1) {
    my $b = get_byte($started ? 10 : ($crc ? 3 : 10));
    if (!defined $b) {
      if (!$started) {           # try CRC mode first, then fall back to checksum
        finish(1) if ++$tries >= 16;
        $crc = 0 if $first == 1 && $start == ord('C') && $tries >= 8;
        put_byte($crc ? ord('C') : NAK);
      } else {
        finish(1) if ++$errors > 10;
        put_byte(NAK);
      }
      next;
    }
    if ($b == CAN) { finish(1) if ++$cans >= 2; next }
    $cans = 0;
    if ($b == EOT) {             # NAK the first EOT in case it was line noise
      if (++$eots < 2) { put_byte(NAK); next }
      put_byte(ACK);
      return;
    }
    next unless $b == SOH || $b == STX;
    my ($num, $data) = read_block($b == STX ? 1024 : 128, $crc);
    if (!defined $num) {
      finish(1) if ++$errors > 10;
      drain(0.5);
      put_byte(NAK);
      next;
    }
    if ($num == ($next & 0xFF)) {
      ($started, $errors, $eots) = (1, 0, 0);
      $next++;
      my $done = $sink->($num, $data);
      put_byte(ACK);
      return if $done;
    }
    elsif ($started && $num == (($next - 1) & 0xFF)) { put_byte(ACK) }   # repeat
    else { finish(1) }
  }
}

sub recv_xmodem {
  my ($dir, $max) = @_;
  my $path = "$dir/xmodem";
  open my $fh, '+>:raw', $path or finish(1);
  my $total = 0;
  recv_blocks(1, ord('C'), sub {
    my (undef, $data) = @_;
    $total += length $data;
    finish(2) if $total > $max + 1023;
    print {$fh} $data or finish(1);
    return 0;
  });
  # XMODEM sends no length, so strip the ^Z padding from the end.
  $fh->flush;
  my $size = $total;
  while ($size > 0) {
    seek $fh, $size - 1, 0;
    read $fh, my $c, 1;
    last unless ord($c) == SUB;
    $size--;
  }
  truncate $fh, $size;
  close $fh;
  finish(2) if $size > $max;
  finish(0);
}

sub safe_name {
  my ($name) = @_;
  $name =~ s{.*[/\\]}{};
  $name =~ s/[^A-Za-z0-9._-]/_/g;
  $name =~ s/\.\.+/./g;
  $name =~ s/^[^A-Za-z0-9]+//;
  return substr($name, 0, 64) || 'upload';
}

sub recv_ymodem {
  my ($dir, $max) = @_;
  my $total = 0;
  for my $count (1 .. 20) {
    my ($name, $size) = ('', undef);
    recv_blocks(0, ord('C'), sub {
      my (undef, $data) = @_;
      my ($n, $meta) = split /\0/, $data, 3;
      $name = defined $n ? $n : '';
      $size = $1 if defined $meta && $meta =~ /^(\d+)/;
      return 1;
    });
    finish(0) if $name eq '';    # end of batch

    finish(2) if defined $size && $total + $size > $max;
    open my $fh, '>:raw', "$dir/" . safe_name($name) or finish(1);
    my $got = 0;
    recv_blocks(1, ord('C'), sub {
      my (undef, $data) = @_;
      $data = substr($data, 0, $size - $got) if defined $size && $got + length($data) > $size;
      $got += length $data;
      finish(2) if $total + $got > $max + (defined $size ? 0 : 1023);
      print {$fh} $data or finish(1);
      return 0;
    });
    close $fh;
    $total += $got;
  }
  finish(1);
}

# ---------------------------------------------------------------- line input
# Echoes to fd 3 (stdout is captured by bbs.sh) unless ECHO is 0, for passwords.
# A line ends at CR or LF. Telnet clients send CR LF or CR NUL; C64 terminals
# often send CR alone. The LF or NUL after a CR is consumed right away, so that
# doors (which read stdin themselves) don't see it. If it has not arrived yet,
# SKIP_LF=1 drops it next time. Any other byte read while looking is handed back
# as PENDING so it starts the next line.
sub read_line {
  my ($timeout, $skip, $pending, $echo) = @_;
  # UltimateTerm sends real ASCII (a shifted letter is already a capital); only raw
  # PETSCII terminals send unshifted letters as 0x41-0x5A
  my $ut = (($ENV{PETSCII_TERM} || '') eq 'ultimateterm');
  open my $tty, '>&', 3 or exit 1;
  my $say = sub { syswrite($tty, $_[0]) };
  my $line = '';
  my ($skip_next, $next) = (0, 0);
  while (1) {
    my $b = $pending || get_byte($timeout, 1);
    $pending = 0;
    exit 1 unless defined $b;
    if ($skip) { $skip = 0; next if $b == 10 || $b == 0 }
    if ($b == 27) {                                         # arrow and other keys: ESC [ A, ESC O A, ...
      my $n = get_byte(0.2, 1);
      if (defined $n && ($n == 91 || $n == 79)) {           # not text, so don't let "[A" into the line
        while (defined(my $f = get_byte(0.2, 1))) { last if $f >= 0x40 && $f <= 0x7e }
      }
      elsif (defined $n) { $pending = $n }
      next;
    }
    if ($b == 13) {
      my $n = get_byte(0.2, 1);
      if (!defined $n) { $skip_next = 1 }
      elsif ($n != 10 && $n != 0) { $next = $n }
      last;
    }
    last if $b == 10;
    if ($b == 8 || $b == 127 || $b == 20) {                 # 20 is the C64 DEL key
      if (length $line) { chop $line; $say->("\b \b") if $echo }
    }
    elsif ($ENV{PETSCII} && !$ut && $b >= 65  && $b <= 90)  { $b += 32; $line .= chr $b; $say->(chr $b) if $echo }
    elsif ($ENV{PETSCII} && $b >= 193 && $b <= 218) { $b -= 128; $line .= chr $b; $say->(chr $b) if $echo }
    elsif ($b >= 32 && $b <= 126 && length $line < 2048) {
      $line .= chr $b;
      $say->(chr $b) if $echo;
    }
  }
  $say->("\r\n");
  printf '%d%d%03d%s', $skip_next, $telnet, $next, $line;
  exit 0;
}

# ---------------------------------------------------------------- full screen
# For programs that read single keys (w3m). Enter arrives as CR LF or CR NUL,
# but the program must see only the CR, or the extra byte acts as a second key.
# Exits with the program's own status.
sub run_keys {
  my ($skip, @cmd) = @_;
  local $SIG{PIPE} = 'DEFAULT';
  my $pid = open(my $in, '|-', @cmd) or exit 1;
  $SIG{PIPE} = 'IGNORE';
  # If the caller drops (or we are signalled), end the whole child tree
  # (script, sh, w3m), or w3m is left running on an orphaned pty.
  my $tree;
  $tree = sub { my $p = shift; ($p, map { $tree->($_) } split ' ', (`pgrep -P $p 2>/dev/null` // '')) };
  $on_hangup = sub {
    my @all = $tree->($pid);            # list the whole tree BEFORE killing: once the
    kill 'HUP', @all;                   # parent dies the children are reparented and
    select(undef, undef, undef, 0.3);   # could no longer be found through it
    @all = (@all, grep { my $k = $_; !grep { $_ == $k } @all } $tree->($pid));
    kill 'KILL', @all;
    waitpid($pid, 1);
  };
  $SIG{$_} = sub { $on_hangup->(); exit 98 } for qw(HUP TERM INT);
  my $after_cr = $skip;
  my $ut = (($ENV{PETSCII_TERM} || '') eq 'ultimateterm');
  until (waitpid($pid, 1) == $pid) {           # 1 = WNOHANG
    my $b = get_byte(0.1, 1);
    next unless defined $b;
    my $extra = $after_cr && ($b == 10 || $b == 0);
    $after_cr = ($b == 13);
    next if $extra;
    if ($ENV{PETSCII}) {                       # PETSCII keys -> what w3m expects
      my %k = (0x11 => "\e[B", 0x91 => "\e[A", 0x1d => "\e[C", 0x9d => "\e[D", 0x14 => "\x08");
      # comix64's keys: shift - is |, F1 {, F3 }, F5 and F7 page, HOME, and _
      %k = (%k, 0xdd => '|', 0x85 => '{', 0x86 => '}', 0x87 => "\e[5~", 0x88 => "\e[6~",
            0x13 => "\e[H", 0xa4 => '_') if $shell_mode;
      if (exists $k{$b})                { syswrite($in, $k{$b}); next }
      # UltimateTerm sends real ASCII (arrows are ESC [ A..D, a capital is a capital)
      if ($b >= 65  && $b <= 90)        { $b += 32 unless $ut }
      elsif ($b >= 193 && $b <= 218)    { $b -= 128 }
      elsif ($b >= 128)                 { next }
    }
    syswrite($in, chr $b);
    kill 'USR1', $tree->($pid) if $b == 3 && $shell_mode;
  }
  exit($? >> 8);
}

# ---------------------------------------------------------------- petscii
# Converts the BBS's ASCII / VT100 output to PETSCII for a 40x25 terminal.
#  - Letters: in the upper/graphics charset (needed for most PETSCII art) either
#    case is 0x41-0x5A, so text is all capitals. With PETSCII_CASE=mixed, lowercase
#    is 0x41-0x5A and uppercase 0xC1-0xDA (and a clear also selects that charset).
#  - PETSCII_TERM=ultimateterm: see ultimateterm_inverse. The text uses the lower/upper charset.
#  - A NUL byte means the next byte is already PETSCII (.seq screens): passed as is.
#    The art may switch the character set (0x0E / 0x8E) or leave reverse video on,
#    so those bytes are watched, and the wanted state is restored before the next
#    text, or the letters after the art would come out in the wrong charset.
#  - ESC[?9001h / ESC[?9001l (sent by bbs.sh around w3m) switch "terminal mode" on
#    and off. In terminal mode the filter behaves like a VT100: it keeps a model of
#    the 40x25 screen, and cursor addressing, erases, scroll regions, line and
#    character insert/delete, index/reverse index and reverse video are translated
#    (scrolling and inserts are done by redrawing the affected rows). Outside it, CR
#    is a newline and LF is ignored, as the BBS prints CR LF.
# UltimateTerm (the terminal of the C64 Ultimate; PETSCII_TERM=ultimateterm): the BBS's
# telnet handshake puts it in its ANSI mode, where it locks the lower/upper charset and
# turns every byte it gets from ASCII into PETSCII with a table before printing it, and
# it understands next to no ANSI (cursor addressing, erases and scroll regions are not
# handled, and anything unknown prints an error). So the converter does the screen
# work as for any PETSCII terminal, the text uses the lower/upper charset, and the last
# step sends each PETSCII byte as the byte that the table turns back into it.
sub ultimateterm_inverse {
  my @asc2pet = map { hex } qw(
    00 01 02 03 04 05 06 07 14 20 0a 11 93 0d 0e 0f
    10 0b 12 13 08 15 16 17 18 19 1a 1b 1c 1d 1e 1f
    20 21 22 23 24 25 26 27 28 29 2a 2b 2c 2d 2e 2f
    30 31 32 33 34 35 36 37 38 39 3a 3b 3c 3d 3e 3f
    40 c1 c2 c3 c4 c5 c6 c7 c8 c9 ca cb cc cd ce cf
    d0 d1 d2 d3 d4 d5 d6 d7 d8 d9 da 5b 5c 5d 5e 5f
    c0 41 42 43 44 45 46 47 48 49 4a 4b 4c 4d 4e 4f
    50 51 52 53 54 55 56 57 58 59 5a db dd dc de df
    80 81 82 83 84 85 86 87 88 89 8a 8b 8c 8d 8e 8f
    90 91 92 0c 94 95 96 97 98 99 9a 9b 9c 9d 9e 9f
    a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 aa ab ac ad ae af
    b0 b1 b2 b3 b4 b5 b6 b7 b8 b9 ba bb bc bd be bf
    60 61 62 63 64 65 66 67 68 69 6a 6b 6c 6d 6e 6f
    70 71 72 73 74 75 76 77 78 79 7a 7b 7d 7c 7e 7f
    e0 e1 e2 e3 e4 e5 e6 e7 e8 e9 ea eb ec ed ee ef
    f0 f1 f2 f3 f4 f5 f6 f7 f8 f9 fa fb fc fd fe ff
  );
  my %eaten = map { $_ => 1 } (0x00, 0x07, 0x0a, 0x1b, 0xff);   # NUL, bell, LF, ESC and IAC never get printed
  my @inv;
  for my $b (0 .. 255) {
    next if $eaten{$b};
    my $p = $asc2pet[$b];
    $inv[$p] = $b if !defined $inv[$p] || $b == $p;      # keep the byte itself where it maps to itself
  }
  $inv[0xff] = $inv[0xde];                               # pi: 0xff would be telnet's IAC, 0xde draws the same
  return map { defined $_ ? chr $_ : '' } @inv;
}

sub run_petscii {
  my $ut = (($ENV{PETSCII_TERM} || '') eq 'ultimateterm');
  my @inv = $ut ? ultimateterm_inverse() : ();
  my $mixed = $ut || (($ENV{PETSCII_CASE} || '') eq 'mixed');
  my ($W, $H) = (40, 25);
  my ($row, $col, $pend) = (0, 0, 0);    # cursor; $pend: wrapped after the last column
  my ($rev, $crev) = (0, 0);             # wanted / actual reverse video
  my $want = $mixed ? 1 : 0;             # wanted charset: 1 lower/upper, 0 upper/graphics
  my ($cs, $dirty) = ($want, 0);         # actual charset; $dirty: raw bytes were just sent
  my ($top, $bot) = (0, $H - 1);         # scroll region
  my ($vt, $cr, $saved) = (0, 0, undef);
  my ($st, $seq, $raw) = (0, '', 0);     # st: 0 text, 1 ESC, 2 CSI, 3 ESC ( x, 4 OSC
  my (@ch, @at);                         # the screen model
  my $out = '';
  my $blank = sub { $ch[$_[0]] = [(' ') x $W]; $at[$_[0]] = [(0) x $W] };
  $blank->($_) for 0 .. $H - 1;

  my $clamp = sub { my ($v, $lo, $hi) = @_; $v < $lo ? $lo : $v > $hi ? $hi : $v };
  my $setrev = sub {
    my $w = shift;
    return if $w == $crev;
    $out .= $w ? "\x12" : "\x92"; $crev = $w;
  };
  my $conv = sub {
    my $b = ord $_[0];
    return $b >= 65 && $b <= 90 ? ($mixed ? chr($b + 128) : $_[0])
         : $b >= 97 && $b <= 122 ? chr($b - 32)
         : $b == 95 ? "\xa4" : $b == 124 ? "\xdd" : $_[0];
  };
  my $goto = sub {                       # absolute move, always from home
    ($row, $col) = ($clamp->($_[0], 0, $H - 1), $clamp->($_[1], 0, $W - 1));
    $pend = 0;
    $out .= "\x13" . ("\x11" x $row) . ("\x1d" x $col);
  };
  my $draw = sub {                       # redraw row $r, columns $c1..$c2, then go back
    my ($r, $c1, $c2) = @_;
    my ($or, $oc, $orev) = ($row, $col, $rev);
    $c2 = $W - 2 if $r == $H - 1 && $c2 > $W - 2;       # never write the corner
    return if $c2 < $c1;
    $goto->($r, $c1);
    for my $c ($c1 .. $c2) { $setrev->($at[$r][$c]); $out .= $conv->($ch[$r][$c]) }
    $setrev->(0);
    $goto->($or, $oc);
    $rev = $orev; $setrev->($rev);
  };
  my $fill = sub {                       # blank cells r,c1..c2 and redraw them
    my ($r, $c1, $c2) = @_;
    for my $c ($c1 .. $c2) { $ch[$r][$c] = ' '; $at[$r][$c] = 0 }
    $draw->($r, $c1, $c2);
  };
  my $scroll = sub {                     # dir > 0: content moves up. region t..b, n lines
    my ($t, $b, $n, $dir, $redraw) = @_;
    $n = $b - $t + 1 if $n > $b - $t + 1;
    for (1 .. $n) {
      if ($dir > 0) { splice(@ch, $t, 1); splice(@at, $t, 1); splice(@ch, $b, 0, undef); splice(@at, $b, 0, undef); $blank->($b) }
      else          { splice(@ch, $b, 1); splice(@at, $b, 1); splice(@ch, $t, 0, undef); splice(@at, $t, 0, undef); $blank->($t) }
    }
    if ($redraw) { $draw->($_, 0, $W - 1) for $t .. $b }
  };
  my $clear = sub {
    $blank->($_) for 0 .. $H - 1;
    $out .= "\x93" . ($want ? "\x0e" : "\x8e"); $cs = $want;
    ($row, $col, $pend, $crev) = (0, 0, 0, 0);
    $setrev->($rev);
  };
  my $newline = sub {                    # line feed in terminal mode (column kept)
    if ($row == $bot) { $scroll->($top, $bot, 1, 1, 1); $goto->($row, $col) }
    elsif ($row < $H - 1) { $goto->($row + 1, $col) }
  };
  my $put = sub {
    my $c = shift;
    if ($pend) {                         # the C64 has already wrapped
      $pend = 0; $col = 0;
      if ($row == $bot && $vt) { $scroll->($top, $bot, 1, 1, 1); $goto->($row, 0) } elsif ($row < $H - 1) { $row++ }
    }
    $ch[$row][$col] = $c; $at[$row][$col] = $rev;
    $setrev->($rev);
    $out .= $conv->($c);
    if (++$col >= $W) { $col = $W - 1; $pend = 1 }
  };
  my $csi = sub {
    my ($p, $f, $priv) = @_;
    my @n = map { $_ eq '' ? 0 : $_ } split /;/, $p, -1;
    my $a = $n[0] || 0;
    my $one = $a || 1;
    if ($priv) {
      if ($p eq '9001') {
        $vt = ($f eq 'h') ? 1 : 0;
        ($top, $bot) = (0, $vt ? $H - 3 : $H - 1);   # terminal mode: 23 rows, see bbs.sh
        ($rev, $crev, $saved) = (0, 0, undef);
        $clear->();
      }
      return;                            # other private modes are dropped
    }
    if    ($f eq 'H' || $f eq 'f') { $goto->(($n[0] || 1) - 1, (($n[1] // 0) || 1) - 1) }
    elsif ($f eq 'A') { $goto->($row - $one, $col) }
    elsif ($f eq 'B') { $goto->($row + $one, $col) }
    elsif ($f eq 'C') { $goto->($row, $col + $one) }
    elsif ($f eq 'D') { $goto->($row, $col - $one) }
    elsif ($f eq 'G') { $goto->($row, $one - 1) }
    elsif ($f eq 'd') { $goto->($one - 1, $col) }
    elsif ($f eq 'J') {
      if ($a == 2) { $clear->() }
      elsif ($a == 0) { $fill->($row, $col, $W - 1); $fill->($_, 0, $W - 1) for $row + 1 .. $H - 1 }
      elsif ($a == 1) { $fill->($_, 0, $W - 1) for 0 .. $row - 1; $fill->($row, 0, $col) }
    }
    elsif ($f eq 'K') {
      if    ($a == 0) { $fill->($row, $col, $W - 1) }
      elsif ($a == 1) { $fill->($row, 0, $col) }
      else            { $fill->($row, 0, $W - 1) }
    }
    elsif ($f eq 'X') { $fill->($row, $col, $clamp->($col + $one - 1, 0, $W - 1)) }
    elsif ($f eq '@') {
      my $k = $clamp->($one, 0, $W - $col);
      splice(@{$ch[$row]}, $W - $k, $k); splice(@{$at[$row]}, $W - $k, $k);
      splice(@{$ch[$row]}, $col, 0, (' ') x $k); splice(@{$at[$row]}, $col, 0, (0) x $k);
      $draw->($row, $col, $W - 1);
    }
    elsif ($f eq 'P') {
      my $k = $clamp->($one, 0, $W - $col);
      splice(@{$ch[$row]}, $col, $k); splice(@{$at[$row]}, $col, $k);
      push @{$ch[$row]}, (' ') x $k; push @{$at[$row]}, (0) x $k;
      $draw->($row, $col, $W - 1);
    }
    elsif ($f eq 'L') { $scroll->($row, $bot, $one, -1, 1) if $row >= $top && $row <= $bot; $goto->($row, 0) }
    elsif ($f eq 'M') { $scroll->($row, $bot, $one, 1, 1)  if $row >= $top && $row <= $bot; $goto->($row, 0) }
    elsif ($f eq 'S') { $scroll->($top, $bot, $one, 1, 1) }
    elsif ($f eq 'T') { $scroll->($top, $bot, $one, -1, 1) }
    elsif ($f eq 'r') {
      my ($t, $b) = (($n[0] || 1) - 1, (($n[1] // 0) || $H - ($vt ? 2 : 0)) - 1);
      my $max = $vt ? $H - 3 : $H - 1;
      ($top, $bot) = ($clamp->($t, 0, $max), $clamp->($b, 0, $max));
      ($top, $bot) = (0, $max) if $top >= $bot;
      $goto->(0, 0);
    }
    elsif ($f eq 'm') {
      for my $v (@n ? @n : (0)) { $rev = 1 if $v == 7; $rev = 0 if $v == 0 || $v == 27 }
      $setrev->($rev);
    }
    # everything else is dropped
  };
  while (1) {
    my $n = sysread(STDIN, my $in, 4096);
    last unless $n;
    $out = '';
    for my $c (split //, $in) {
      my $b = ord $c;
      if ($raw) {
        $out .= ($c eq "\xff" && !$ut) ? "\xff\xff" : $c; $raw = 0; $dirty = 1;
        if    ($b == 0x0e) { $cs = 1 }                        # lower/upper charset
        elsif ($b == 0x8e) { $cs = 0 }                        # upper/graphics charset
        elsif ($b == 0x12) { $crev = 1 }                      # reverse on
        elsif ($b == 0x92 || $b == 13 || $b == 0x8d) { $crev = 0 }   # reverse off (CR ends it too)
        next;
      }
      if ($dirty && $b != 0) {           # art is over: put the terminal back as it was
        $dirty = 0;
        $out .= "\x9b" if $ut;            # the art's colour must not leak into the text: light grey
        if ($cs != $want) { $out .= $want ? "\x0e" : "\x8e"; $cs = $want }
      }
      if ($st == 1) {
        $st = 0;
        if    ($c eq '[') { $st = 2; $seq = '' }
        elsif ($c eq '(' || $c eq ')') { $st = 3 }
        elsif ($c eq ']') { $st = 4 }
        elsif ($c eq 'D') { $newline->() }
        elsif ($c eq 'E') { $newline->(); $goto->($row, 0) }
        elsif ($c eq 'M') { if ($row == $top) { $scroll->($top, $bot, 1, -1, 1); $goto->($row, $col) } else { $goto->($row - 1, $col) } }
        elsif ($c eq '7') { $saved = [$row, $col, $rev] }
        elsif ($c eq '8') { if ($saved) { $rev = $saved->[2]; $goto->($saved->[0], $saved->[1]); $setrev->($rev) } }
        elsif ($c eq 'c') { $clear->() }
        next;
      }
      if ($st == 2) {
        if ($b >= 0x40 && $b <= 0x7e) { my $p = $seq; my $priv = ($p =~ s/^[?>]//); $csi->($p, $c, $priv); $st = 0 }
        elsif ($b == 0x1b) { $st = 1 }
        else { $seq .= $c }
        next;
      }
      if ($st == 3) { $st = 0; next }
      if ($st == 4) { $st = 0 if $b == 7; next }
      if ($cr) {                         # a CR is waiting (terminal mode)
        $cr = 0;
        if ($b == 10) { $newline->(); $goto->($row, 0); next }
        $goto->($row, 0);
      }
      if    ($b == 0)    { $raw = 1 }
      elsif ($b == 0x1b) { $st = 1 }
      elsif ($b == 13) {
        if ($vt) { $cr = 1 }
        else {
          $out .= "\r"; $crev = 0; ($col, $pend) = (0, 0);
          if ($row < $H - 1) { $row++ } else { $scroll->(0, $H - 1, 1, 1, 0) }
        }
      }
      elsif ($b == 10)   { $newline->() if $vt }
      elsif ($b == 0x93) { $out .= $c; ($row, $col, $pend, $crev) = (0, 0, 0, 0) }
      elsif ($b == 8)    { if ($col > 0) { $pend ? ($pend = 0) : $goto->($row, $col - 1) } }
      elsif ($b == 9)    { $put->(' ') for 1 .. (8 - $col % 8) }
      elsif ($b >= 32 && $b < 127) { $put->($c) }
    }
    $out =~ s/([\x00-\xff])/$inv[ord $1]/g if $ut;
    my $off = 0;
    while ($off < length $out) {
      my $w = syswrite(STDOUT, $out, length($out) - $off, $off);
      if (!defined $w) {
        if ($!{EAGAIN} || $!{EINTR}) {           # socket was set non-blocking: wait
          my $bits = ''; vec($bits, fileno(STDOUT), 1) = 1;
          select(undef, $bits, undef, 1);
          next;
        }
        if (open my $log, '>>', ($ENV{BBS_DIR} || '.') . '/logs/petscii.log') {
          print $log scalar(localtime), " write failed: $!\n";
        }
        exit 1;
      }
      exit 1 unless $w;
      $off += $w;
    }
  }
  exit 0;
}

# ---------------------------------------------------------------- main
my $mode = shift @ARGV || '';
if ($mode eq 'petscii') { run_petscii() }
if ($mode eq 'line') { read_line(@ARGV) }
if ($mode eq 'keys') { run_keys(@ARGV) }
if ($mode eq 'shell') { $shell_mode = 1; run_keys(@ARGV) }

$telnet = shift @ARGV;
my $proto = shift @ARGV;
$SIG{ALRM} = sub { finish(1) };
alarm 3600;
binary_on();
if ($mode eq 'send') { send_file($proto, @ARGV) }
elsif ($mode eq 'recv') { $proto eq 'y' ? recv_ymodem(@ARGV) : recv_xmodem(@ARGV) }
exit 1;
