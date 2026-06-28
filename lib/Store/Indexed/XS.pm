package Store::Indexed::XS;
use strict;
use warnings;
use XSLoader;
use Scalar::Util qw(refaddr);

our $VERSION = '0.2';
XSLoader::load(__PACKAGE__, $VERSION);

our %CACHE;

sub new {
    my ($class, @fields) = @_;

    @fields = sort @fields;
    my $id = join '::', @fields;
    my $pkg = $CACHE{$class}{$id};
    my $self = Store::Indexed::XS::_new(scalar @fields);
    return bless $self, $pkg if $pkg;

    # custom class with getters/setters for fieldset
    no strict 'refs';
    $CACHE{$class}{$id} = $pkg = "${class}::I::${id}";
    unless (%{"${pkg}::"}) {
        my %offset;
        @offset{@fields} = 0 .. $#fields;
        @{"${pkg}::ISA"} = ($class);
        for my $key (@fields) {
            my $col = $offset{$key};
            *{"${pkg}::get_$key"}    = sub {$_[0]->_get($_[1], $col)};
            *{"${pkg}::set_$key"}    = sub {$_[0]->_set($_[1], $col, $_[2])};
        }
        *{"${pkg}::fields"} = sub { @fields };
    }
    return bless $self, $pkg;
}


1;
