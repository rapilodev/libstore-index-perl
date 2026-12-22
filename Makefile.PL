#!/usr/bin/perl
# Fuer das Debian-Paket und direkte Builds; dzil erzeugt fuer CPAN ein eigenes.
use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME             => 'Store::Indexed::XS',
    DISTNAME         => 'Store-Indexed',
    VERSION_FROM     => 'lib/Store/Indexed/XS.pm',
    ABSTRACT         => 'Fast, isolated key-indexed data storage',
    AUTHOR           => 'Milan Chrobok <mc@radiopiloten.de>',
    LICENSE          => 'artistic_1',
    META_ADD         => { license => [ 'artistic_1', 'gpl_3' ] },
    MIN_PERL_VERSION => '5.014',
    INC              => '-I.',
);
