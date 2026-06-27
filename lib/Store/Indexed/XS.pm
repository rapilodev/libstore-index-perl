package Store::Indexed::XS;
use strict;
use warnings;
use XSLoader;
use Scalar::Util qw(refaddr);

our $VERSION = '0.2';
XSLoader::load(__PACKAGE__, $VERSION);

sub new {
    my ($class, @keys) = @_;
    my %offset;
    my $i = 0;
    $offset{$_} = $i++ for @keys;

    my $self = Store::Indexed::XS::_new(scalar @keys);

    no strict 'refs';
    my $pkg = "${class}::I::" . refaddr($self);
    @{"${pkg}::ISA"} = ($class);

    for my $key (@keys) {
        my $col = $offset{$key};
        *{"${pkg}::get_$key"}    = sub {$_[0]->_get($_[1], $col)};
        *{"${pkg}::set_$key"}    = sub {$_[0]->_set($_[1], $col, $_[2])};
    }

    bless $self, $pkg;
    return $self;
}
1;
