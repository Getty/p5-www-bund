package WWW::Bund::CLI::Cmd::Smard;
our $VERSION = '0.003';
# ABSTRACT: SMARD (Strommarktdaten) API command

use Moo;
use MooX::Cmd;
use MooX::Options protect_argv => 0;

=head1 SYNOPSIS

    bund smard indices FILTER REGION RESOLUTION   # Available time stamps

=head1 DESCRIPTION

CLI commands for SMARD API (Strommarktdaten - electricity market data). Uses L<WWW::Bund::CLI::Role::APICommand>.

=cut

with 'WWW::Bund::CLI::Role::APICommand';

sub api_id { 'smard' }

1;
