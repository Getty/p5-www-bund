#!/usr/bin/env perl

use strict;
use warnings;
use File::Spec;
use FindBin;
use Test::More;

my $cpanfile = File::Spec->catfile( $FindBin::Bin, File::Spec->updir, 'cpanfile' );

plan skip_all => 'cpanfile is not part of the distribution' unless -f $cpanfile;

# The cpanfile is what the installer reads. A library the code loads but the
# cpanfile does not name is not missing while the distribution is built, it is
# missing when the library is loaded on a machine where the module is not
# installed yet. The suite reads the cpanfile, so that gap fails here.

open my $fh, '<', $cpanfile or die "cannot read $cpanfile: $!";
my %requires;    # phase => { module => 1 }
my %order;       # phase => [ modules in the order of the cpanfile ]
my $perl;        # the minimum perl of the runtime phase, if one is declared
my $phase = 'runtime';
while ( my $line = <$fh> ) {
    if ( $line =~ /^\s*on\s+(\w+)\s*=>\s*sub\s*\{/ ) {
        $phase = $1;
        next;
    }
    next unless $line =~ /^\s*requires\s+'([^']+)'(?:\s*(?:,|=>)\s*'([^']*)')?/;
    if ( $1 eq 'perl' ) {    # the interpreter, not a module
        $perl = $2 if $phase eq 'runtime';
        next;
    }
    $requires{$phase}{$1} = 1;
    push @{ $order{$phase} }, $1;
}
close $fh;

my $runtime = $requires{runtime} || {};
my $test    = $requires{test}    || {};

# The libraries the code loads, per phase. The first name of a requirement is
# the module, the names behind it are the distributions that carry it: where
# module and distribution run apart, the distribution counts and the cpanfile
# may name either of them.
my @runtime = (
    [qw( File::ShareDir::ProjectDistDir File::ShareDir )],
    [qw( HTTP::Request HTTP::Message )],
    [qw( JSON::MaybeXS )],
    [qw( LWP::Protocol::https )],
    [qw( LWP::UserAgent )],
    [qw( Log::Any Log::Any::Adapter )],
    [qw( Moo Moo::Role )],
    [qw( MooX::Cmd )],
    [qw( MooX::Options )],
    [qw( URI::Escape URI )],
    [qw( XML::Twig )],
    [qw( YAML::PP )],
    [qw( namespace::clean )],
);

my @test = (
    [qw( HTTP::Response HTTP::Message HTTP::Request )],
    [qw( JSON::MaybeXS )],
    [qw( Log::Any::Adapter Log::Any )],
    [qw( Moo )],
    [qw( Test::Exception )],
    [qw( Test::More )],
    [qw( YAML::PP )],
);

# A runtime prerequisite has to stand in the runtime phase: an entry in the
# test phase alone is not installed when the distribution is applied. A test
# prerequisite may stand in the test phase or in the runtime phase, because the
# runtime phase is installed in any case.

# The code uses the defined-or operator (//), which perl 5.8 does not parse:
# Registry.pm, Auth.pm and the other modules fail to compile there. Cache.pm
# imports make_path from File::Path, which perl ships from 5.10.1 on; the
# File::Path of perl 5.10.0 does not export it. The cpanfile names the perl the
# code needs, so an older perl is not offered the distribution instead of
# failing its tests.

ok( defined $perl, 'the minimum perl is declared' );
SKIP: {
    skip 'no minimum perl declared', 1 unless defined $perl;
    cmp_ok( $perl, '>=', 5.010001, 'the minimum perl is at least 5.10.1' );
}

for my $requirement ( @runtime ) {
    ok( scalar( grep { $runtime->{$_} } @$requirement ),
        "$requirement->[0] is a declared prerequisite" );
}

for my $requirement ( @test ) {
    ok( scalar( grep { $runtime->{$_} || $test->{$_} } @$requirement ),
        "$requirement->[0] is a declared prerequisite for the tests" );
}

# The other direction: every prerequisite the cpanfile declares is one of the
# libraries above. A prerequisite that nothing loads is installed for nothing.
my %loaded_runtime = map { $_ => 1 } map { @$_ } @runtime;
my %loaded_test    = map { $_ => 1 } map { @$_ } @test;

for my $module ( @{ $order{runtime} || [] } ) {
    ok( $loaded_runtime{$module}, "$module is loaded by the code" );
}

for my $module ( @{ $order{test} || [] } ) {
    ok( $loaded_test{$module}, "$module is loaded by the tests" );
}

# The cpanfile lists its prerequisites alphabetically, case-insensitively:
# otherwise LWP::Protocol::https would stand before Log::Any.
sub sort_modules { sort { lc $a cmp lc $b } @_ }

is_deeply( $order{runtime}, [ sort_modules( @{ $order{runtime} || [] } ) ],
    'the runtime prerequisites are listed alphabetically' );
is_deeply( $order{test}, [ sort_modules( @{ $order{test} || [] } ) ],
    'the test prerequisites are listed alphabetically' );

done_testing;
