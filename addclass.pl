#!/usr/bin/perl
# Creates a database and user for every username in a class list
# (one username per line), each with its own random password:
#   ./addclass.pl class_list > passwords.tsv
#
# Prints "username<TAB>password" for each account created, so the
# passwords can be handed out. ./createdb.sh can be used on its own
# for one-off accounts.

use strict;
use warnings;
use FindBin qw($Bin);

die "usage: ./addclass.pl listfile > passwords.tsv\n" unless @ARGV;

sub random_password {
  my $len = shift // 16;
  my @chars = ('A'..'Z', 'a'..'z', '0'..'9');
  open(my $rand, '<:raw', '/dev/urandom') or die "cannot read /dev/urandom: $!\n";
  my $password = '';
  while (length $password < $len) {
    read($rand, my $byte, 1) == 1 or die "short read from /dev/urandom\n";
    my $n = ord $byte;
    next if $n >= 248;    # 248 = 4 * 62; skip to avoid modulo bias
    $password .= $chars[$n % @chars];
  }
  close $rand;
  return $password;
}

my $failed = 0;
while (my $user = <>) {
  $user =~ s/^\s+|\s+$//g;    # trim whitespace and CR/LF
  next if $user eq '';
  unless ($user =~ /^[A-Za-z0-9_]{1,32}$/) {
    warn "skipping invalid username: $user\n";
    $failed++;
    next;
  }
  my $password = random_password();
  # List form of system() runs the script directly, without a shell.
  if (system("$Bin/createdb.sh", $user, $user, $password) == 0) {
    print "$user\t$password\n";
  } else {
    warn "failed to create database/user for $user\n";
    $failed++;
  }
}
exit($failed ? 1 : 0);
