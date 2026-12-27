#!/usr/bin/env perl
# listen.pl PORT MAX COMMAND... - accept callers and run COMMAND once for each,
# with the connection as its stdin and stdout.
#
# This replaces "ncat -lk --sh-exec". Ncat gives up on a caller, with "getpeername
# failed: Invalid argument", when it cannot look up their address. Here the
# address is only used for the log, so the session runs either way.
use strict;
use warnings;
use IO::Socket::IP;
use POSIX qw(:sys_wait_h);

my ($port, $max, @cmd) = @ARGV;
die "usage: listen.pl PORT MAX COMMAND...\n" unless @cmd;

# One socket for IPv4 and IPv6; plain IPv4 where there is no IPv6.
my %opt = (LocalPort => $port, Listen => 64, ReuseAddr => 1);
my $server = IO::Socket::IP->new(%opt, LocalHost => '::', V6Only => 0)
          || IO::Socket::IP->new(%opt, LocalHost => '0.0.0.0')
          or die "cannot listen on port $port: $!\n";

my %kids;
while (1) {
  my $caller = $server->accept;
  while ((my $pid = waitpid(-1, WNOHANG)) > 0) { delete $kids{$pid} }
  unless ($caller) { select undef, undef, undef, 0.1; next }
  next if keys %kids >= $max;          # full: closing $caller hangs up

  my $addr = eval { $caller->peerhost };
  $addr = 'unknown' unless defined $addr;
  $addr =~ s/^::ffff://;               # an IPv4 caller on the IPv6 socket

  my $pid = fork;
  if (!defined $pid) { warn "fork: $!\n"; next }
  if ($pid) { $kids{$pid} = 1; next }

  close $server;
  open STDIN,  '<&', $caller or die "stdin: $!\n";
  open STDOUT, '>&', $caller or die "stdout: $!\n";
  close $caller;
  $ENV{NCAT_REMOTE_ADDR} = $addr;      # the name bbs.sh already reads
  exec @cmd or die "exec: $!\n";
}
