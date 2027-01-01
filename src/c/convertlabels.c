/* beebasm2nl.c — convert beebasm -dd/-labels output to FCEUX .nl symbol files
 *
 * usage: beebasm2nl <labels.txt> <romname.nes>
 * writes: <romname.nes>.ram.nl  (symbols < $8000)
 *         <romname.nes>.0.nl    (symbols >= $8000, single 16K bank)
 *
 * build: cc -O2 -o beebasm2nl beebasm2nl.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <stdint.h>

typedef struct {
    uint32_t addr;
    char    *name;
} Sym;

static Sym   *syms  = NULL;
static size_t nsyms = 0, cap = 0;

static void die(const char *msg) {
    fprintf(stderr, "beebasm2nl: %s\n", msg);
    exit(1);
}

static void push(uint32_t addr, const char *name, size_t len) {
    /* dedupe by address: keep first occurrence */
    for (size_t i = 0; i < nsyms; i++)
        if (syms[i].addr == addr) return;

    if (nsyms == cap) {
        cap = cap ? cap * 2 : 256;
        syms = realloc(syms, cap * sizeof *syms);
        if (!syms) die("out of memory");
    }
    syms[nsyms].addr = addr;
    syms[nsyms].name = malloc(len + 1);
    if (!syms[nsyms].name) die("out of memory");
    memcpy(syms[nsyms].name, name, len);
    syms[nsyms].name[len] = '\0';
    nsyms++;
}

/* Parse:  'label':12345L   (label may contain anything except ') */
static void parse(const char *buf, size_t n) {
    size_t i = 0;
    while (i < n) {
        /* find opening quote */
        if (buf[i] != '\'') { i++; continue; }
        size_t start = ++i;
        while (i < n && buf[i] != '\'') i++;
        if (i >= n) break;
        size_t len = i - start;
        i++;                                  /* skip closing quote */

        /* skip whitespace, expect ':' */
        while (i < n && isspace((unsigned char)buf[i])) i++;
        if (i >= n || buf[i] != ':') continue;
        i++;
        while (i < n && isspace((unsigned char)buf[i])) i++;
        if (i >= n || !isdigit((unsigned char)buf[i])) continue;

        /* read decimal address */
        uint32_t addr = 0;
        while (i < n && isdigit((unsigned char)buf[i])) {
            addr = addr * 10u + (uint32_t)(buf[i] - '0');
            i++;
        }
        /* skip optional 'L' suffix and spaces */
        while (i < n && (buf[i] == 'L' || isspace((unsigned char)buf[i]))) i++;

        /* strip leading '.' from beebasm local label */
        const char *nm = buf + start;
        size_t nlen = len;
        if (nlen && nm[0] == '.') { nm++; nlen--; }
        if (nlen == 0) continue;
        if (addr >= 0x10000u) continue;       /* drop .romEnd=65536 */

        push(addr, nm, nlen);
    }
}

static int cmp_addr(const void *a, const void *b) {
    const Sym *x = a, *y = b;
    return (x->addr > y->addr) - (x->addr < y->addr);
}

int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "usage: %s <labels> <romname>\n", argv[0]);
        return 1;
    }
    const char *labels_path = argv[1];
    const char *rom_name    = argv[2];

    FILE *f = fopen(labels_path, "rb");
    if (!f) { perror("fopen labels"); return 1; }
    fseek(f, 0, SEEK_END);
    long sz = ftell(f);
    if (sz < 0) die("ftell failed");
    fseek(f, 0, SEEK_SET);
    char *buf = malloc((size_t)sz + 1);
    if (!buf) die("out of memory");
    size_t got = fread(buf, 1, (size_t)sz, f);
    fclose(f);
    buf[got] = '\0';

    parse(buf, got);
    free(buf);

    if (nsyms == 0) die("no symbols parsed");
    qsort(syms, nsyms, sizeof *syms, cmp_addr);

    /* build output paths */
    size_t rlen = strlen(rom_name);
    char *ram_file  = malloc(rlen + sizeof ".ram.nl");
    char *bank_file = malloc(rlen + sizeof ".0.nl");
    if (!ram_file || !bank_file) die("out of memory");
    sprintf(ram_file,  "%s.ram.nl", rom_name);
    sprintf(bank_file, "%s.0.nl",   rom_name);

    FILE *fr = fopen(ram_file,  "w");
    FILE *fb = fopen(bank_file, "w");
    if (!fr || !fb) { perror("fopen output"); return 1; }

    size_t nram = 0, nbank = 0;
    for (size_t i = 0; i < nsyms; i++) {
        FILE *out = syms[i].addr < 0x8000u ? fr : fb;
        fprintf(out, "$%04X#%s#\n", syms[i].addr, syms[i].name);
        if (out == fr) nram++; else nbank++;
    }
    fclose(fr);
    fclose(fb);

    printf("wrote %zu RAM symbols  -> %s\n", nram,  ram_file);
    printf("wrote %zu ROM symbols  -> %s\n", nbank, bank_file);

    for (size_t i = 0; i < nsyms; i++) free(syms[i].name);
    free(syms);
    free(ram_file);
    free(bank_file);
    return 0;
}
