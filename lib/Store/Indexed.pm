package Store::Indexed;
use strict;
use warnings;

our $VERSION = '0.2';
our $BACKEND;

sub import {
    my ($class, @tags) = @_;
    ($BACKEND) = map {uc($1)} grep {/^:(XS|PP)$/i} @tags;
}

sub new {
    my ($class, @keys) = @_;

    my ($i) = grep $keys[$_] eq 'backend', 0 .. $#keys;
    my ($key, $backend) = defined $i ? splice(@keys, $i, 2) : ();
    my $type = $backend || $BACKEND || $ENV{STORE_BACKEND} || 'AUTO';
    $type = eval {require Store::Indexed::XS; 1} ? 'XS' : 'PP'
      if $type eq 'AUTO';
    my $target = ($type eq 'XS') ? 'Store::Indexed::XS' : 'Store::Indexed::PP';
    eval {(my $f = "$target.pm") =~ s|::|/|g; require $f};
    die "Load failed: $@" if $@;
    return $target->new(@keys);
}

1;

=pod

=head1 NAME

Store::Indexed - Fast, isolated key-indexed data storage.

=head1 SYNOPSIS

    use Store::Indexed;

    # Auto-detects backend (XS preferred)
    my $user_store = Store::Indexed->new(qw(username email));
    $user_store->set_username(0, "alice");

    # Multiple schemas operate independently
    my $inventory = Store::Indexed->new(qw(sku price));
    $inventory->set_sku(42, "SKU-9988");

=head1 DESCRIPTION

B<Store::Indexed> manages data via integer IDs and column names. It utilizes an 
optimized flat-array structure to ensure high performance.

The module provides both a C-based XS backend and a Pure-Perl (PP) fallback. 
Every store instance is dynamically isolated into a unique namespace, allowing 
multiple stores with different schemas to coexist safely in the same process 
without method name collisions.

=head1 METHODS

=head2 new(@keys)

Initializes a new store instance with the specified columns.

Dynamic accessors (C<get_>, C<set_>) are generated automatically for each 
provided key. These methods are installed into a unique, per-instance 
package generated at runtime, ensuring that the method C<get_username> for 
one store does not conflict with a method of the same name in another.

Returns the instance object.

=head2 Generated Accessors

For every key provided to C<new()>, the following methods are created:

=over 4

=item * C<get_$key($id)>: Retrieves the value at the specified row (ID).

=item * C<set_$key($id, $value)>: Assigns a value to the specified row (ID).

=back

=head1 CONFIGURATION

=over 4

=item * B<STORE_BACKEND>: Environment variable. Set to C<XS> or C<PP> to 
override the automatic backend detection.

=item * B<use Store::Indexed ':XS'>: Force XS backend usage via import tags.

=back

=head1 LICENSE

Same terms as Perl itself.

=cut
