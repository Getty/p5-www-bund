requires 'perl', '5.012';

requires 'File::ShareDir';
requires 'File::ShareDir::ProjectDistDir';
requires 'HTTP::Request';
requires 'JSON::MaybeXS';
requires 'Log::Any';
requires 'LWP::Protocol::https';
requires 'LWP::UserAgent';
requires 'Moo';
requires 'MooX::Cmd', '1.002';
requires 'MooX::Options';
requires 'namespace::clean';
requires 'URI::Escape';
requires 'XML::Twig';
requires 'YAML::PP';

on test => sub {
    requires 'Test::Exception';
    requires 'Test::More';
};
