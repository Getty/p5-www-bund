#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;
use File::Spec;
use FindBin;

# Every API that `bund list` names is reachable as a command under the id it
# lists, and under the hyphenated spelling the POD of its command class gives.
# Every subcommand that a SYNOPSIS names is an endpoint of that API.

use WWW::Bund::Registry;

my $lib = File::Spec->catdir( $FindBin::Bin, File::Spec->updir, 'lib' );
my $bin = File::Spec->catfile( $FindBin::Bin, File::Spec->updir, 'bin', 'bund' );

sub run_bund {
    my $out = `$^X -I$lib $bin @_ 2>&1`;
    return ( $out, $? );
}

for my $id (qw( bundestag_lobbyregister dashboard_deutschland eco_visio pegel_online )) {
    ( my $dash = $id ) =~ s/_/-/g;
    for my $name ( $id, $dash ) {
        my ( $out, $rc ) = run_bund($name);
        is( $rc, 0, "bund $name exits 0" );
        unlike( $out, qr/Unbekannte API/, "bund $name is a known command" );
    }
}

my $registry = WWW::Bund::Registry->new;
my $dir = File::Spec->catdir( $FindBin::Bin, File::Spec->updir, 'lib', 'WWW', 'Bund', 'CLI', 'Cmd' );
opendir my $dh, $dir or die "cannot read $dir: $!";
for my $file ( sort grep { /^[A-Z].*\.pm$/ } readdir $dh ) {
    open my $fh, '<', File::Spec->catfile( $dir, $file ) or die $!;
    my $src = do { local $/; <$fh> };
    next unless $src =~ /^sub api_id \{ '(\w+)' \}/m;
    my $api = $1;
    my ($syn) = $src =~ /^=head1 SYNOPSIS\n(.*?)^=head1/ms or next;
    my %action = map { my $n = $_->{name}; $n =~ s/^\Q$api\E_//; $n =~ s/_/-/g; ( $n => 1 ) }
        @{ $registry->endpoints_for_api($api) };
    for my $line ( split /\n/, $syn ) {
        next unless $line =~ /^\s+bund\s+(\S+)\s+(\S+)/;
        my ( $cmd, $sub ) = ( $1, $2 );
        next if $sub =~ /^[#\[<]/ || $sub =~ /^--/;
        ok( $action{$sub}, "$file: '$cmd $sub' of the SYNOPSIS is an endpoint of $api" );
    }
}

done_testing;
