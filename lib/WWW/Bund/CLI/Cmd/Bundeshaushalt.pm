package WWW::Bund::CLI::Cmd::Bundeshaushalt;
our $VERSION = '0.003';
# ABSTRACT: Bundeshaushalt API command

use Moo;
use MooX::Cmd;
use MooX::Options protect_argv => 0;

=head1 SYNOPSIS

    bund bundeshaushalt budget-data 2024 income   # Federal budget, income side

=head1 DESCRIPTION

CLI commands for Bundeshaushalt API (German federal budget). Uses L<WWW::Bund::CLI::Role::APICommand>.

=cut

with 'WWW::Bund::CLI::Role::APICommand';

sub api_id { 'bundeshaushalt' }

1;
