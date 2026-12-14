#!/usr/bin/perl
# For every username in a class list, removes all of that user's privileges
# and grants access to their own database only. Passwords are not changed.
#   ./modclass.pl class_list

use strict;
use warnings;
use FindBin qw($Bin);

die "usage: ./modclass.pl listfile\n" unless @ARGV;

my $failed = 0;
while (my $user = <>) {
  $user =~ s/^\s+|\s+$//g;
  next if $user eq '';
  unless ($user =~ /^[A-Za-z0-9_]{1,32}$/) {
    warn "skipping invalid username: $user\n";
    $failed++;
    next;
  }
  if (system("$Bin/moddb.sh", $user, $user) != 0) {
    warn "failed to reset privileges for $user\n";
    $failed++;
  }
}
exit($failed ? 1 : 0);
