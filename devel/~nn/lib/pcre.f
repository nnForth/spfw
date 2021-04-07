\ $Id: pcre.f,v 1.2 2011/11/20 15:19:44 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-05-17 15:45

REQUIRE S>ZTEMP ~nn/lib/string.f

MODULE: PCRE-MODULE

#define REG_ICASE     0x01
#define REG_NEWLINE   0x02
#define REG_NOTBOL    0x04
#define REG_NOTEOL    0x08

\ These are not used by PCRE, but by defining them we make it easier
\ to slot PCRE into existing programs that make POSIX calls. */

\ Error values. Not all these are relevant or used by the wrapper. */

\   REG_ASSERT = 1,  /* internal error ? */
\   REG_BADBR,       /* invalid repeat counts in {} */
\   REG_BADPAT,      /* pattern error */
\   REG_BADRPT,      /* ? * + invalid */
\   REG_EBRACE,      /* unbalanced {} */
\   REG_EBRACK,      /* unbalanced [] */
\   REG_ECOLLATE,    /* collation error - not relevant */
\   REG_ECTYPE,      /* bad class */
\   REG_EESCAPE,     /* bad escape sequence */
\   REG_EMPTY,       /* empty expression */
\   REG_EPAREN,      /* unbalanced () */
\   REG_ERANGE,      /* bad range inside [] */
\   REG_ESIZE,       /* expression too big */
\   REG_ESPACE,      /* failed to get memory */
\   REG_ESUBREG,     /* bad back reference */
\   REG_INVARG,      /* bad argument */
\   REG_NOMATCH      /* match failed */



\ /* The structure representing a compiled regular expression. */

0 \ typedef struct {
1 CELLS -- re_pcre \  void *re_pcre;
1 CELLS -- re_nsub \  size_t re_nsub;
1 CELLS -- re_erroffset \  size_t re_erroffset;
CONSTANT /regex_t

\ /* The structure in which a captured offset is returned. */

\ typedef int regoff_t;

0 \ typedef struct {
1 CELLS -- rm_so \  regoff_t rm_so;
1 CELLS -- rm_eo \  regoff_t rm_eo;
CONSTANT /regmatch_t

\ /* The functions */
WARNING @ WARNING 0!
WINAPI: regcomp  PCRE.DLL
: regcomp regcomp >R 2DROP DROP R> ;
\ extern int regcomp(regex_t *, const char *, int);

WINAPI: regexec  PCRE.DLL
: regexec regexec >R 2DROP 2DROP DROP R> ;
\ extern int regexec(const regex_t *, const char *, size_t, regmatch_t *, int);

WINAPI: regerror PCRE.DLL
: regerror regerror >R 2DROP 2DROP R> ;
\ extern size_t regerror(int, const regex_t *, char *, size_t);

WINAPI: regfree  PCRE.DLL
: regfree regfree DROP ;
\ extern void regfree(regex_t *);
WARNING !

EXPORT
: RE-ERROR { n re \ msg len -- a u }
    128 TO len
    len TEMP-ALLOC TO msg
    .S
    len msg re n regerror msg SWAP ANSI>TEMP
;
: RE-MATCH ( a-text u-text a-re u-re -- ?)
    { \ re re-match nre-match str err -- }
    /regex_t ALLOCATE THROW TO re
    >ANSITEMP DROP REG_ICASE SWAP re regcomp .
    32 TO nre-match
    /regmatch_t nre-match * ALLOCATE THROW TO re-match
    >ANSITEMP DROP TO str
    ( REG_NOTBOL) 0 re-match nre-match str re regexec DUP . CR re RE-ERROR TYPE CR
    re-match 32 DUMP
;
;MODULE

: test
    S" this this is a test string Слово. test слово. this is the end." S" (слово).*(слово)" RE-MATCH
;
test

