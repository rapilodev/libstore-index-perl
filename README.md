# NAME

Store::Indexed - Fast, isolated key-indexed data storage.

# SYNOPSIS

    use Store::Indexed;

    # Auto-detects backend (XS preferred)
    my $user_store = Store::Indexed->new(qw(username email));
    $user_store->set_username(0, "alice");

    # Multiple schemas operate independently
    my $inventory = Store::Indexed->new(qw(sku price));
    $inventory->set_sku(42, "SKU-9988");

# DESCRIPTION

**Store::Indexed** manages data via integer IDs and column names. It utilizes an 
optimized flat-array structure to ensure high performance.

The module provides both a C-based XS backend and a Pure-Perl (PP) fallback. 
Every store instance is dynamically isolated into a unique namespace, allowing 
multiple stores with different schemas to coexist safely in the same process 
without method name collisions.

# METHODS

## new(@keys)

Initializes a new store instance with the specified columns.

Dynamic accessors (`get_`, `set_`, `exists_`, `delete_`) are generated automatically for each 
provided key. These methods are installed into a package per set of columns,
 generated at runtime, ensuring that the method `get_username` for 
one store does not conflict with a method of the same name in another.

Returns the instance object.

## Generated Accessors

For every key provided to `new()`, the following methods are created:

- `get_$key($id)`: Retrieves the value at the specified row (ID).
- `set_$key($id, $value)`: Assigns a value to the specified row (ID).
Storing `undef` empties the cell.
- `exists_$key($id)`: True if the cell holds a defined value.
- `delete_$key($id)`: Empties the cell.

# CONFIGURATION

- **STORE\_BACKEND**: Environment variable. Set to `XS` or `PP` to 
override the automatic backend detection.
- **use Store::Indexed ':XS'**: Force XS backend usage via import tags.

# AUTHOR

Milan Chrobok <mc@radiopiloten.de>

# COPYRIGHT AND LICENSE

This software is copyright (c) 2026 by Milan Chrobok.

This is free software; you can redistribute it and/or modify it under
the terms of either the Artistic License 1.0, or the GNU General Public
License as published by the Free Software Foundation, either version 3
of the License, or (at your option) any later version. See the files
LICENSE and COPYING.
