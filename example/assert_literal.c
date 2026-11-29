// zig cc -g -std=c99 -Werror -Weverything -Wno-unsafe-buffer-usage -Wno-declaration-after-statement -Wno-switch-default ./example/assert_literal.c -o ./build/assert_literal.exe && ./build/assert_literal.exe
// zig cc -g -std=c11 -Werror -Weverything -Wno-gnu-folding-constant -Wno-gnu-statement-expression-from-macro-expansion -Wno-unsafe-buffer-usage -Wno-declaration-after-statement -Wno-switch-default -Wno-pre-c11-compat ./example/assert_literal.c -o assert_literal.exe && ./assert_literal.exe
// zig cc -g -std=c23 -Werror -Weverything -Wno-gnu-folding-constant -Wno-gnu-statement-expression-from-macro-expansion -Wno-unsafe-buffer-usage -Wno-declaration-after-statement -Wno-switch-default -Wno-c++98-compat -Wno-pre-c11-compat -Wno-pre-c23-compat ./example/assert_literal.c -o assert_literal.exe && ./assert_literal.exe
#include <assert.h>
#include <stdbool.h>
#include <stdlib.h>
#if (__STDC_VERSION__ >= 199901L) // HAS_C99
#define STR_IMPL(x) #x
#define STR(x) STR_IMPL(x)
#define IS_LITERAL(x) ((STR(x))[0] == '"')
#define IS_STR_LIT(x) (void)((void)(x), &("" x ""))
#endif

#if (__STDC_VERSION__ == 199901L) // HAS_C99
#define ASSERT_LITERAL(x) ((void)sizeof("" x))
#elif (__STDC_VERSION__ >= 201112L) // HAS_C11
#define ASSERT_LITERAL(x) assert(IS_LITERAL(x))
// #define static_assert_literal(x) \
//   _Static_assert(_Generic(({ x; }), char *: true, default: false), "not a string literal")

// -Wno-gnu-folding-constant -Wno-gnu-statement-expression-from-macro-expansion
// #define static_assert_literal(x)                                                              \
//   do {                                                                                        \
//     _Static_assert(_Generic(({ x; }), char *: true, default: false), "not a string literal"); \
//   } while (false)

// will fail if someone passes a struct
#define static_assert_literal(x)                                                             \
  do {                                                                                       \
    _Static_assert(_Generic((x) + 0, char *: true, default: false), "not a string literal"); \
  } while (false)

#endif

/// C99 string literal check
int main(void) {
  static char const c_programming[] = "c_programming";
  ASSERT_LITERAL("c_programming"); // NOLINT(misc-static-assert,cert-dcl03-c)
  IS_STR_LIT("test123");
  bool is_literal = IS_LITERAL("c_programming");
  bool is_not_literal = IS_LITERAL(c_programming);
  assert(is_literal);
  assert(!is_not_literal);

  (void)c_programming;

  // fails expectedly:
  // ASSERT_LITERAL(c_programming);
  // IS_STR_LIT(c_programming);

#if (__STDC_VERSION__ >= 201112L) // HAS_C11
  static_assert_literal("c_programming");

  // fails expectedly:
  //static_assert_literal(c_programming);

  // -Wno-gnu-folding-constant -Wno-gnu-statement-expression-from-macro-expansion
  // error: expression is not an integer constant expression; folding it to a constant is a GNU extension
  // static_assert(IS_LITERAL("c_programming"), "literal");
#endif

#if (__STDC_VERSION__ >= 199901L) // HAS_C99
  return IS_LITERAL("c_programming") ? EXIT_SUCCESS : EXIT_FAILURE;
  // return IS_LITERAL(c_programming) ? EXIT_FAILURE : EXIT_SUCCESS;
#else
  return 0;
#endif
}
