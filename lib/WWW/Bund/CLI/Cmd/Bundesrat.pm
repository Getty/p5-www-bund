package WWW::Bund::CLI::Cmd::Bundesrat;
our $VERSION = '0.003';
# ABSTRACT: Bundesrat API command

use Moo;
use MooX::Cmd;
use MooX::Options protect_argv => 0;

=head1 SYNOPSIS

    bund bundesrat termine         # Dates of the plenary sessions
    bund bundesrat mitglieder      # Members of the Bundesrat

=head1 DESCRIPTION

CLI commands for Bundesrat API (German Federal Council data). Uses L<WWW::Bund::CLI::Role::APICommand>.

=cut

with 'WWW::Bund::CLI::Role::APICommand';

sub api_id { 'bundesrat' }

1;
