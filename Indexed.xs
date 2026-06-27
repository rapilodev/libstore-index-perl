#define PERL_NO_GET_CONTEXT
#include "EXTERN.h"
#include "perl.h"
#include "XSUB.h"
#include "ppport.h"
#include <stdint.h>

typedef struct {
    int cols;
    int max_rows;
    uint32_t *offsets;
    char *pool;
    size_t pool_size;
    size_t pool_used;
} IndexedStore;

/* Helper function: Must be static to avoid namespace conflicts */
static IndexedStore* get_self(pTHX_ SV* obj) {
    if (!SvROK(obj)) croak("Object is not a reference");
    return INT2PTR(IndexedStore *, SvIV(SvRV(obj)));
}

MODULE = Store::Indexed::XS  PACKAGE = Store::Indexed::XS

PROTOTYPES: ENABLE

SV *
_new(int cols)
    CODE:
        IndexedStore *self = (IndexedStore *)malloc(sizeof(IndexedStore));
        self->cols = cols;
        self->max_rows = 1000;
        self->offsets = (uint32_t *)calloc(self->max_rows * self->cols, sizeof(uint32_t));
        self->pool_size = 1024 * 1024;
        self->pool = (char *)malloc(self->pool_size);
        self->pool_used = 1;
        self->pool[0] = '\0';
        
        SV *iv = newSViv(PTR2IV(self));
        RETVAL = newRV_noinc(iv);
    OUTPUT:
        RETVAL

void
_set(SV *obj, int id, int col, SV *val)
    CODE:
        IndexedStore *self = get_self(aTHX_ obj);
        if (id >= self->max_rows) {
            int old_max = self->max_rows;
            self->max_rows = id + 1000;
            self->offsets = (uint32_t *)realloc(self->offsets, self->max_rows * self->cols * sizeof(uint32_t));
            memset(self->offsets + (old_max * self->cols), 0, (self->max_rows - old_max) * self->cols * sizeof(uint32_t));
        }
        STRLEN len;
        char *str = SvPV(val, len);
        if (self->pool_used + len + 1 > self->pool_size) {
            size_t new_size = self->pool_size * 2 + len + 1;
            char *new_pool = (char *)realloc(self->pool, new_size);
            if (!new_pool) croak("Out of memory");
            self->pool = new_pool;
            self->pool_size = new_size;
        }
        int idx = id * self->cols + col;
        self->offsets[idx] = (uint32_t)self->pool_used;
        memcpy(self->pool + self->pool_used, str, len + 1);
        self->pool_used += (len + 1);

SV *
_get(SV *obj, int id, int col)
    CODE:
        IndexedStore *self = get_self(aTHX_ obj);
        if (id < 0 || id >= self->max_rows || self->offsets[id * self->cols + col] == 0) {
            RETVAL = &PL_sv_undef;
        } else {
            uint32_t offset = self->offsets[id * self->cols + col];
            RETVAL = newSVpv(self->pool + offset, 0);
        }
    OUTPUT:
        RETVAL

void
DESTROY(SV *obj)
    CODE:
        IndexedStore *self = get_self(aTHX_ obj);
        if (self) {
            if (self->offsets) free(self->offsets);
            if (self->pool)    free(self->pool);
            free(self);
            sv_setiv(SvRV(obj), 0);
        }