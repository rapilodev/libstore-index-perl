package Store::Indexed::PP;
use strict;
use warnings;
use Scalar::Util qw(refaddr);
our $VERSION = '0.2';

sub new {
    my ($class, @keys) = @_;

    my $cols   = scalar @keys;
    my %offset = ();
    my $i      = 0;
    $offset{$_} = $i++ for sort @keys;
    my $self = bless [], $class;

    no strict 'refs';
    my $pkg = "${class}::I::" . refaddr($self);
    @{"${pkg}::ISA"} = ($class);

    for my $key (@keys) {
        my $col = $offset{$key};
        *{"${pkg}::get_$key"} = sub {$_[0]->[$_[1] * $cols + $col]};
        *{"${pkg}::set_$key"} = sub {$_[0]->[$_[1] * $cols + $col] = $_[2]};
    }
    bless $self, $pkg;
    return $self, $pkg;
}

1;
