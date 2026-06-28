package Store::Indexed::PP;
use strict;
use warnings;
use Scalar::Util qw(refaddr);
#use Data::Dumper;
our $VERSION = '0.2';

our %CACHE;

sub new {
    my ($class, @fields) = @_;

    @fields = sort @fields;
    my $id = join '::', @fields;
    my $pkg = $CACHE{$class}{$id};
    my $self = [];
    return bless $self, $pkg if $pkg;

    # custom class with getters/setters for fieldset
    no strict 'refs';
    $CACHE{$class}{$id} = $pkg = "${class}::I::${id}";
    unless (%{"${pkg}::"}) {
        my $cols   = scalar @fields;
        my %offset;
        @offset{@fields} = 0 .. $#fields;
        @{"${pkg}::ISA"} = ($class);
        for my $key (@fields) {
            my $col = $offset{$key};
            *{"${pkg}::get_$key"} = sub { $_[0]->[$_[1] * $cols + $col] };
            *{"${pkg}::set_$key"} = sub { $_[0]->[$_[1] * $cols + $col] = $_[2] };
        }
        *{"${pkg}::fields"} = sub { @fields };
    }
    return bless $self, $pkg;
}

1;
