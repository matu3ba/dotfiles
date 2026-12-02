static_assert(__cplusplus >= 201703L, "require c++17 for some sanity");

// tldr;
// Purpose of C++ is linear types, operator overloading and kernels for the
// functional parts. Constrains like concepts, templates etc are all
// fancy/somewhat more structured CTFE without advantage of verification or
// logical deduced completeness. OOP with vtable is one of many composition +
// abstraction patterns.
//
// So existing features are too complex (only 1 constructor + destructor necessary
// selecting functionality via tagged union) or have poor external integration (no
// lib abi to invoke external kernels) and wanted ones like CTFE dont get
// implemented due to legacy. OOP not being optional to use std functionality,
// especially allocator stuff, is an antipattern.

//====perf
//====tooling
//====changes
//====libraries
//====best_practice_compilers
//====best_practice_compilation_times
//====potential_tradeoffs_memory_improvements
//====literals
//====trait_helpers
//====code_patterns
//====code_version_changes

// Tested with
// zig c++ -std=c++14 -Werror -Weverything -Wno-c++98-compat-pedantic -Wno-disabled-macro-expansion -Wno-unsafe-buffer-usage -Wno-switch-default ./templates/common.cpp -o ./build/commoncpp14.exe && ./build/commoncpp14.exe
// zig c++ -std=c++17 -Werror -Weverything -Wno-c++98-compat-pedantic -Wno-disabled-macro-expansion -Wno-unsafe-buffer-usage -Wno-switch-default ./templates/common.cpp -o ./build/commoncpp17.exe && ./build/commoncpp17.exe
// zig c++ -std=c++20 -Werror -Weverything -Wno-c++98-compat-pedantic -Wno-c++20-compat -Wno-disabled-macro-expansion -Wno-unsafe-buffer-usage -Wno-switch-default ./templates/common.cpp -o ./build/commoncpp20.exe && ./build/commoncpp20.exe
// zig c++ -std=c++23 -Werror -Weverything -Wno-c++98-compat-pedantic -Wno-c++20-compat -Wno-disabled-macro-expansion -Wno-unsafe-buffer-usage -Wno-switch-default ./templates/common.cpp -o ./build/commoncpp23.exe && ./build/commoncpp23.exe
// zig c++ -std=c++26 -Werror -Weverything -Wno-c++98-compat-pedantic -Wno-c++20-compat -Wno-disabled-macro-expansion -Wno-unsafe-buffer-usage -Wno-switch-default ./templates/common.cpp -o ./build/commoncpp26.exe && ./build/commoncpp26.exe

//====perf
//C++ exception performance numbers https://youtu.be/bY2FlayomlE?t=4336
// fn depth  | std::expected  | gcc & libunwind | perf-optimized impl
//  6(multi) |  556(1x)       |  15344(27x)     |  2652(4.77x)
// 96(multi) | 8556(1x)       | 184454(21.5x)   | 22102(2.6x)
// https://github.com/ashvardanian/less_slow.cpp

//====tooling
// hot restart as feature - https://github.com/proximafusion/vmecpp
// comparing lib std and compilers by c++ versions - https://build-bench.com/
// type safe printf - https://github.com/tfc/pprintpp

//====best_practice_compilers
// idea use -fsanitize=type https://llvm.org/devmtg/2017-10/slides/Finkel-The%20Type%20Sanitizer.pdf

// -Wunsafe-buffer-usage opt-out:
// [[clang::unsafe_buffer_usage]]
// void method() { .. }
// struct A {
//   [[clang::unsafe_buffer_usage]] int *ptr1;
//   [[clang::unsafe_buffer_usage]] int *ptr2, buf[10];
//   [[clang::unsafe_buffer_usage]] size_t sz;
// };
// backwards compat
// #pragma clang unsafe_buffer_usage begin
// #pragma clang unsafe_buffer_usage end
// The heuristics for this feature can as of clang 20 not detect static
// wraparound arrays and (often) do not distinguish between
// 1. possible unhandled nullptr
// 2. possible invalid pointer arithmetic
// 3. possible out of bounds access

// no abi
// see https://github.com/simdutf/simdutf how to do it

// disable diagnostics https://clang.llvm.org/docs/DiagnosticsReference.html
// #pragma clang diagnostic push
// #pragma clang diagnostic ignored "-Wnullability-extension"
// some code section
// #pragma clang diagnostic pop

// Alternative to -Wno-switch-default is to always default to using default in switch case (MISRA C),
// but this has drawback of making any refactorings much more annoying.
// -Wno-covered-switch-default

// Fix -Wpadded via clangd neovim vim.lsp.buf.hover keybinding K to show padding.
// ./dir/file.hpp:line:col: error: padding class 'Class' with 4 bytes to align 'transforms' [-Werror,-Wpadded]
//    44 |   uint64_t transforms;
//       |            ^
// => add 4 bytes padding before field 'uint64_t transforms;'

// best practice https://github.com/cpp-best-practices/cppbestpractices
// comptime stuff https://github.com/lefticus/tools

// https://bughunters.google.com/blog/6368559657254912/llvm-s-rfc-c-buffer-hardening-at-google
// best practice security
// * safe coding (tolerance against risky dev/user choices, understandable invariants + checks)
// * hardened libc++ via bounds checking
//   - -D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_NONE
//     o _LIBCPP_HARDENING_MODE_[NONE|FAST|EXTENSIVE|DEBUG]
//     o FAST only checks valid access and input ragen
//     o EXTENSIVE also checks for non-null, valid deallocation etc
//     o DEBUG also checks semantic-requirement and internal
//   - index-based iteration unnecessary slow, can use iterators at cost of slower debug builds
//   - store refs for repeatedly accessed container element, but be aware of outdated refs
// * C-style arrays/buffers + pointer arithmetic unsafe and to be replaced with hardened C++ code
// * no fix for temporal memory problems, sanitizers with hopefully enough coverage only options
// * ~1% queries per second, ~2.5% latency regression

//====best_practice_compilation_times
// * https://codingnest.com/the-little-things-speeding-up-c-compilation/
//   - include less, ideally IWYU https://include-what-you-use.org/
//   - forward decls
//   - replace 'throw foo;' with '[[noreturn]] void throw_foo(char const* msg)'
//   - hidden friend
//    struct A {
//        friend int operator<<(A, int); // hidden friend
//        friend int operator<<(int, A); // not a hidden friend
//    };
//    int operator<<(int, A);
// * prefer c headers
// * no #include <algorithm>
// * no #include <iostream>
// * no #include <ranges>
// * unclear: effect of modules
//   - on doubt do not use modules unless able to debug underlying C++ problems,
//     see https://www.youtube.com/watch?v=flu-f6SDnOE
//     depends on compiler, lang version, build flags
//   - https://www.reddit.com/r/cpp/comments/1btx5j6/c_modules_build_times_and_ease_of_use/
//     private module fragment changes only work with ccache. Pure CMake + Ninja combo will
//     still attempt to rebuild the entire dependency chain.
//   - modules work with precompiled headers
//   - C++ modules didn't help build times and destroyed parallelism performance and thus
//     pre-compiled headers are being considered to allow for more quickly building LLVM
// * sccache https://github.com/mozilla/sccache
// or distcc https://www.distcc.org/ with distcc server container
// https://developers.redhat.com/blog/2019/05/15/2-tips-to-make-your-c-projects-compile-3-times-faster
// * -DCMAKE_CXX_COMPILER_LAUNCHER=ccache
//   export CMAKE_CXX_COMPILER_LAUNCHER=ccache
//   cmake -S ... -B ...
// * use std::span, it is very cheap
// * <spanstream>
// * https://vitaut.net/posts/2024/faster-cpp-compile-times/
// * https://vitaut.net/posts/2024/binary-size/
// * https://learnmoderncpp.com/2023/12/29/replacing-the-preprocessor-in-modern-c/
//   - replace #define with 'static constexpr' and 'auto lambda_fn = [](auto ..) {}'
//   - templates instead of type params (or write out coercible types): template <typename T> T square(T n) { return n * n; }
//   - constexpr/consteval if and SFINAE (ie std::enable_if or concepts)
//   - Argument dependent Lookup (ADL)
//     * decl of class member, decl of fn block/scope, decl not in fn/fn template,
//       and more longer rules
//   - variadic templates instead of macro ellipsis/VA_ARGS
//   template <typename... Args>
//   void printValues(Args&&... args) {
//     ((std::cout << args << " "), ...);
//   }
//   - replace __FILE_NAME__ __LINE__ with const std::source_location location =  std::source_location::current()
//   - use std::stacktrace trc = std::stacktrace::current()
//   - static_asserts instead of #error
//   - exceptions instead of asserts xor
//   FIXME what does 'extern constexpr bool' mean?
//   extern constexpr bool ReleaseBuild = false;
//   template<typename T>
//   inline void log_assert(
//     T&& assertion
//     , const std::string_view log_msg = {}
//     , std::ostream& out = std::cerr
//     , const char *file = __FILE_NAME__
//     , const int line = __LINE__
//   ) {
//     if constexpr (!ReleaseBuild) {
//       if (!assertion) {
//         out << file << ':' << line << " *** assertion failed: " << log_msg << '\n';
//       }
//     }
//   }

// best practice custom allocator
// https://johnfarrier.com/custom-allocators-in-c-high-performance-memory-management/

//====potential_tradeoffs_memory_improvements
// potential future C++ memory improvements (profiles etc)
// * most likely catchy name for "integrate control into the language" for ASAN,
// different types of assertions etc to make usage uniform/simple
// * Why no "safe c++": Even with reference implementation, realistically would take very long time to hash out details in standard,
// even longer for all the mainstream compilers to have ok support, so something that can be achieved in the near(er) future
// was prioritized. Convert/Inter-op with legacy code unclear and rewrite of code bases likely simpler in Rust.
//   - pessimistic time needed 15-20 years
// * spatial memory problems: spatial means all arithmetic-related things
// * temporal memory problems: temporal means if there is a timing when stuff is used in an potentially undesired way or underlying bits in an potentially undefined way
//   - undesired would be, if one messes up synchronization by incorrect usage annotation
//   - bear in mind one can also do memory accesses intentionally racy if only visiting or only writing memory
//   - pointer chasing hard, because identifying overlapping sets on arithmetic is hard and over-approximation tricky
//     o rust chose to just miscompile stuff in unsafe, if one does not satisfy
//     the requirements to have no third "unoptimized unsafe mode"
//   - graph annotations for sync problems require solver framework with applying wlp,
//   but advantage would be to have immediate options for better sync perf once weak memory gets solved/becomes usable
// * deadlock/livelock problems: typestate programming (encode allowed and disallowed automata over fns)

// list of undefined behavior https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2019/p1705r1.html
// partial program correctness (yet unused) https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2024/p1494r4.html

// C++ tooling mandates C++17 or compatible C++ compiler with features
// https://github.com/andreasfertig/cppinsights
// alternative more sane syntax
// https://github.com/hsutter/cppfront
// C++ will not add safety like Rust and instead cppfront claims they can
// improve without it, see proposals "Safe C++" and "Memory safety without lifetime parameters"

// https://github.com/fffaraz/awesome-cpp
// HPC
// https://github.com/joadnacer/atomic_queues

// std::string sucks due to allocating, use for string handling
// https://github.com/skullchap/chadstr

// simple to read C++
// https://github.com/magiblot/tvision
// https://github.com/hsutter/cppfront

// safe C++ syntax horrible to write with ^
// overview https://www.circle-lang.org/site/index.html
// https://safecpp.org/draft-lifetimes.html https://github.com/cplusplus/papers/issues/2045
// lifetimes https://safecpp.org/draft.html https://github.com/cplusplus/papers/issues/2108

//====literals
// https://en.cppreference.com/w/cpp/language/string_literal
// https://learn.microsoft.com/en-us/cpp/cpp/string-and-character-literals-cpp?view=msvc-170
// (1,2) | ordinary string literal | const char[N]             | ordinary literal encoding
// (3,4) | wide string literal     | const wchar_t[N]          | wide literal encoding
// (5,6) | UTF-8 string literal    | const char[N]             | UTF8
//                                 | const char8_t[N] s. C++20 |
// (7,8) | UTF-16 string literal   | const char16_t[N]         | UTF-16
// (9,10)| UTF-32 string literal   | const char32_t[N]         | UTF-32
//
// (1)"", (2)R"", (3)L"", (4)LR"", (5)u8"", (6)u8R"", (7)u"", (8)uR"", (9)U"", (10)UR""
// s-char only in "", L"", u8"", u"", U""
// d-char (r-char) d-char in R"", LR"", u8R"", uR"", UR""

// SHENANIGAN allowed list very incomplete and may require dangerous downcasting
// 1  const char*
// 2  unsigned long long int
// 3  long double
// 4  char
// 5  wchar_t
// 6  char8_t
// 7  char16_t
// 8  char32_t
// 9  const char*, std::size_t
// 10 const wchar_t*, std::size_t
// 11 const char8_t*, std::size_t
// 12 const char16_t*, std::size_t
// 13 const char32_t*, std::size_t

// C++20 overview https://www.scs.stanford.edu/~dm/blog/param-pack.html
// [-Wunused-variable]
// [-Wimplicit-fallthrough]
// more: https://oleksandrkvl.github.io/2021/04/02/cpp-20-overview.html

//====trait_helpers
// type_traits helpers
// std::remove_reference
// std::add_lvalue_reference
// std::add_rvalue_reference
// std::remove_cv
// std::remove_const
// std::remove_volatile
// std::add_cv
// std::add_const
// std::add_volatile

// https://medium.com/@barryrevzin/value-categories-in-c-17-f56ae54bccbe
//     glvalue  |  rvalue
// lvalue |  xvalue  | prvalue
// xvalue can be reused, meaning location arbitrary

// #if (__cplusplus >= 201402L)
// #define HAS_CPP14 1
// static_assert(HAS_CPP14, "use HAS_CPP14 macro");
// #endif
#if (__cplusplus >= 201703L)
#define HAS_CPP17 1
static_assert(HAS_CPP17, "use HAS_CPP17 macro");
#endif
#if (__cplusplus >= 202002L)
#define HAS_CPP20 1
static_assert(HAS_CPP20, "use HAS_CPP20 macro");
#endif
#if (__cplusplus >= 202302L)
#define HAS_CPP23 1
static_assert(HAS_CPP23, "use HAS_CPP23 macro");
#endif
#if (__cplusplus >= 202702L) // fix when published
#define HAS_CPP26 1
static_assert(HAS_CPP26, "use HAS_CPP26 macro");
#endif

#if defined(_WIN32)
#define _CRT_SECURE_NO_WARNINGS
#define WIN32_LEAN_AND_MEAN
#include <process.h>
#include <windows.h>
#endif // defined(_WIN32)

#include <cassert>
// #include <cmath> // nan
#include <cstddef>
#include <cstdint> // std::uintptr_t
#include <cstdio>  // fprintf
#include <cstring> // C++ has no string split method, so use strtok() or strsep()

#include <algorithm>
#include <array>
#include <atomic>
#include <fstream>    // fstream
#include <functional> // std::invoke
#include <future>     // future
#include <iostream>   // io stream operators
#include <limits>
#include <list>
#include <map>
#include <memory> // unique_ptr, shared_ptr
#include <mutex>
#include <ostream> // std::ostream for stream operator
#include <queue>
#include <set>
#include <sstream>   // std::stringstream
#include <stdexcept> // std::runtime_error
#include <string>
#include <type_traits> // trait helpers
#include <utility>     // std::true_type
#include <vector>
#if defined(HAS_CPP17)
#include <charconv> // std::from_chars
#include <string_view>
#endif // defined(HAS_CPP17)
#if defined(HAS_CPP20)
#include <concepts> // NOLINT
// https://stackoverflow.com/questions/57402464/is-c20-char8-t-the-same-as-our-old-char
static_assert(!std::is_same_v<unsigned char, char8_t>, "char8_t not distinct type; has C semantics");
#endif // defined(HAS_CPP20)
#if defined(HAS_CPP23)
#include <expected>
#include <flat_map>
#include <flat_set>
#include <print>
#endif // defined(HAS_CPP23)

// #if defined(HAS_CPP23)
// #include <optional>
// #endif // defined(HAS_CPP23)

#if ((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)
#include <variant>
#endif // ((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)

//====code_patterns

// posix only
#if !defined(_WIN32)
#include <sys/mman.h> // mmap flags
#include <unistd.h>   // execve in libc
#endif                // !defined(_WIN32)

/// logging (better would be test based and scoped macros)
// #define DEBUG_FN_ENTER(message)                                \
//     if (debug)                                                 \
//     {                                                          \
//         debug_nesting += 1;                                    \
//         std::cout << message << ": " << debug_nesting << "\n"; \
//     }
//
// #define DEBUG_FN_EXIT(message)                                 \
//     if (debug)                                                 \
//     {                                                          \
//         std::cout << message << ": " << debug_nesting << "\n"; \
//         debug_nesting -= 1;                                    \
//     }
// #define DEBUG_COUT(message)           \
//     if (debug)                        \
//     {                                 \
//         std::cout << message << "\n"; \
//     }
// #define DEBUG_COUT_SAMELINE(message)  \
//     if (debug)                        \
//     {                                 \
//         std::cout << message;         \
//     }

#pragma clang diagnostic push // Wunused
#pragma clang diagnostic ignored "-Wunneeded-internal-declaration"
#pragma clang diagnostic ignored "-Wunneeded-member-function"
#pragma clang diagnostic ignored "-Wunused"
#pragma clang diagnostic ignored "-Wunused-member-function"
#pragma clang diagnostic ignored "-Wunused-template"
namespace {
void default_init_vector();
void default_init_vector() {
  std::size_t const num_elems = 20;
  int32_t const default_val = 10;
  std::vector<int32_t> const vect(num_elems, default_val); // default initialize vector
  (void)vect;
}

void custom_search();
void custom_search() {
  std::vector<int> v1 = {1, 2, 3, 4, 5};
  auto cmp1 = [](int a, int b) { return a < b; };
  assert(std::binary_search(v1.begin(), v1.end(), 1, cmp1));

  // since C++17
  // auto const quote = "bla___abcdef___bla";
  // auto const word = "abcdef";
  // std::boyer_moore_searcher const searcher(word.begin(), word.end());
  // auto const it = std::search(quote.begin(), quote.end(), searcher);
}

void use_queue();
void use_queue() {
  int const some = 10;
  std::queue<int32_t> q;
  q.push(some);
}

/// taken from boost hash_combine, only ok for <10% of used range, optimized for performance
inline void hash_combine(unsigned long &seed, unsigned long const &value) {
  seed ^= value + 0x9e3779b9 + (seed << 6) + (seed >> 2);
}
// idea: get better non-cryptographic hash from zig
// xxhash claims 31 GB/s, so thats ~10 byte/clock cycle on a 3 GHz cpu
// ssic" old-school hash is for (string) |char| hash = 31 *% hash +% char;,
// which has a multiply and add on the critical path, so it has 5-7 cycles of
// latency per byte, plus 11 or so for the branch mispredict at the end of the loop.
// FNV hash algorithm ?

// Macros for creating enum + string for lookup up to 256 values from https://stackoverflow.com/a/5094430
#if defined(BOOST_VERSION)
#define X_DEFINE_ENUM_WITH_STRING_CONVERSIONS_TOSTRING_CASE(r, data, elem) \
  case elem:                                                               \
    return BOOST_PP_STRINGIZE(elem);

#define DEFINE_ENUM_WITH_STRING_CONVERSIONS(name, enumerators)                                      \
  enum name { BOOST_PP_SEQ_ENUM(enumerators) };                                                     \
                                                                                                    \
  inline const char *ToString(name v) {                                                             \
    switch (v) {                                                                                    \
      BOOST_PP_SEQ_FOR_EACH(X_DEFINE_ENUM_WITH_STRING_CONVERSIONS_TOSTRING_CASE, name, enumerators) \
      default:                                                                                      \
        return "[Unknown " BOOST_PP_STRINGIZE(name) "]";                                            \
    }                                                                                               \
  }

void enum_to_string_example();
void enum_to_string_example() {
  DEFINE_ENUM_WITH_STRING_CONVERSIONS(OS_type, (Linux)(Apple)(Windows))
  OS_type t = Windows;
  fprintf(stdout, "%s %s\n", ToString(t), ToString(Apple));
}
#endif // defined(BOOST_VERSION)

// better enums via enum class
void enum_class_example();
void enum_class_example() {
  enum class Loc : std::uint8_t {
    Abs,
    Rel,
  };
  Loc const loc1 = Loc::Rel;
  (void)loc1;
}

enum class eType : uint8_t {
  ty1 = 0,
  ty2,
};

// SHENANIGAN operators and functions can not be part of enum class

template<class _eTy> class CImageHistory {
public:
  CImageHistory() = default;
};

// SHENANIGAN: only works without constructor and destructor
// void C_like_aggregate_construction_() {
//   sTemplatedTaggedUnion templ_tagged_union = {eType::ty1, CImageHistory<int64_t>()};
// }

void tagged_union();
void tagged_union() {
#if ((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)
  std::variant<int, std::string> v = "abc";
  fprintf(stdout, "v.index = %zu\n", v.index());
  v = {};
  fprintf(stdout, "v.index = %zu\n", v.index());
#else  // !((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)
  // accessing union by index in a stable way requires compiler support
#endif // ((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)
}

// unions in c++ have the concept of "active member" and can not be used for
// type punning https://dev.to/pauljlucas/unions-stdvariant-in-c-2op1

#if ((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)

struct sTemplatedVariant {
  using VariantType =
      std::variant<std::shared_ptr<CImageHistory<int64_t> const>, std::shared_ptr<CImageHistory<int8_t> const>>;

  explicit sTemplatedVariant(eType pix_ty)
      : m_im_hist(make_variant(pix_ty)) {}
  [[nodiscard]]
  VariantType const &im_hist() const [[clang::lifetimebound]] {
    return m_im_hist;
  }

private:
  static VariantType make_variant(eType pix_ty) {
    switch (pix_ty) {
      case eType::ty1:
        return std::make_shared<CImageHistory<int64_t> const>();
      case eType::ty2:
        return std::make_shared<CImageHistory<int8_t> const>();
    }
    return {}; // or std::unreachable() in C++23
  }

  VariantType m_im_hist;
};

int32_t use_sTemplatedVariant();
int32_t use_sTemplatedVariant() {
  sTemplatedVariant const tv0(eType::ty1);
  sTemplatedVariant const tv1(eType::ty2);

  return 0;
}
#endif // ((defined(_MSVC_LANG) && _MSVC_LANG >= 201703L) || __cplusplus >= 201703L)

// defer-like behavior in C++
// #if !defined(_WIN32)
// #include <openssl/err.h>
// #include <openssl/evp.h>
// using EVP_CIPHER_CTX_free_ptr = std::unique_ptr<EVP_CIPHER_CTX, decltype(&::EVP_CIPHER_CTX_free)>;
//
// unsigned char* encrypt(unsigned char* plaintext, size_t plaintext_len, unsigned char key[16], unsigned char iv[16]);
// unsigned char* encrypt(unsigned char* plaintext, size_t plaintext_len, unsigned char key[16], unsigned char iv[16]) {
//   (void)plaintext;
//   (void)key;
//   (void)iv;
//   // equivalent of c++
//   // EVP_CIPHER_CTX *ctx = try { EVP_CIPHER_CTX_new(); }
//   // with equivalent of Zig
//   // defer EVP_CIPHER_CTX_free(ctx);
//   EVP_CIPHER_CTX_free_ptr ctx(EVP_CIPHER_CTX_new(), ::EVP_CIPHER_CTX_free);
//
//   std::unique_ptr<int[]> p(new int[10]);
//   std::unique_ptr<unsigned char[]> p2(new unsigned char[plaintext_len]);
//
//   // main problem: throw not forced to be handled locally and hidden control
//   // other problem: we cant only defer on error to provide ctx to another function
//   return NULL;
// }
// #endif // !defined(_WIN32)

// SHENANIGAN: default values prevent the class from being an aggregate, so
// list initialization breaks with a very unhelpful message like:
// error: could not convert xxx from race-enclosed initializer list
//
// The lsp is even worse/more unhelpful claiming "no matching constructor" without
// bothering any explanation.

// map only works with iterators AND SHOULD ONLY BE USED WITH ITERATORS, see below
// This is extremely easy to miss,
void iterate_map();
void iterate_map() {
  std::map<int, std::string> mapexample;
  mapexample[1] = "t1"; // do not use this, reason below
  mapexample[2] = "t2"; // do not use this
  for (auto iter = std::cbegin(mapexample); iter != std::cend(mapexample); ++iter) {
    printf("mapexample period.uiStartPeriod: %d %s", iter->first, iter->second.c_str());
  }
  std::string const *ptr_str = nullptr; // or 0 if portability is needed
  for (auto iter = std::begin(mapexample); iter != std::end(mapexample); ++iter) {
    printf("mapexample period.uiStartPeriod: %d %s", iter->first, iter->second.c_str());
    ptr_str = &iter->second;
    (void)ptr_str; // read the value
  }
  auto search = mapexample.find(1);
  if (search != mapexample.end()) {
    ptr_str = &search->second;
  }
  (void)ptr_str; // read the value
}

void sortarray();
void sortarray() {
  std::array<int, 5> arr_x{{0, 1, 2, 3, 4}};
  std::sort(arr_x.begin(), arr_x.end()); // cbegin, cend
}

void sortarray_lambda_expression();
void sortarray_lambda_expression() {
  std::array<int, 5> arr_x{{0, 1, 2, 3, 4}};
  std::sort(arr_x.begin(), arr_x.end(), [](int a, int b) { return a < b; });
}

void simpleCAS();
void simpleCAS() {
  // SHENANIGAN atomic default initializer of integers is 0, but not well documented/simple to find
  std::atomic<bool> is_initialized(false);

  // imagine 2 threads could do stuff with is_initialized

  // CAS: expect atomic transition is_initialized false -> true, no spurious wakeups.
  // atomic equal with expected => replace with desired
  //                       else => load memory into expected
  bool expected = false;
  bool const desired = true;
  is_initialized.compare_exchange_strong(expected, desired);
  if (expected) {
    return; // already initialized
  }
}

void vector_reserve_capacity();
void vector_reserve_capacity() {
  std::vector<int> someints1;
  someints1.reserve(20); //basic reserve for fast push_back/insert etc

  std::vector<int> const someints2(20); // ctor with resize

  std::vector<int> const someints3{1, 2, 3}; // ctor with list initializer

  std::vector<int> const someints4;
  // fill + back_inserter
  // std::fill_n(std::back_inserter(phone_book), n, entry);

  // execute code on insertion via lambda
  // std::generate_n(std::back_inserter(phone_book), n, [] { return entry_generator(); });
}

void always_emplace_back();
void always_emplace_back() {
  std::vector<int> someints;
  someints.push_back(1);    // might make unnecessary copies, which can be seen in the move call.
  someints.emplace_back(1); // can leverage constructor as arguments
}

// SHENANIGAN: managed objects like std::string or std::vector require manual
// call of the destructor with active tag and construction of the destructor
// `~Union(){}`.
union S {
  std::string str;
  std::vector<int> vec;
  ~S() {} // whole union occupies max(sizeof(string), sizeof(vector<int>))
};
int libmain();
int libmain() {
  S s = {"Hello, world"};
  // at this point, reading from s.vec is undefined behavior
  printf("s.str = %s\n", s.str.c_str());
  s.str.~basic_string();
  return 0;
}

bool contains(std::map<int, int> &container, int search_key);
bool contains(std::map<int, int> &container, int search_key) {
  // return container.end() != container.find(search_key);
  return 1 == container.count(search_key); // std::map enforces 0 or 1 matches
}

// SHENANIGAN: Random access operators on hashmap use on non-existent of object
// a default constructor or fail with an extremely bogus error message, if none
// is given.
// It always better to never use hashmap[key], because there is no check for the elements
// existence or values (typically raw C values) object creation can remain undefined.
// tldr; do not use hashmap[key], use `auto search_hashmap = hashmap.find();`
// and write via iterator or use `emplace`.

class T1 {
public:
  T1() = default; // needed to allow convenient random access via [] operator
  T1(std::string const &t1)
      : mName(t1) {}
  std::string mName; // NOLINT(misc-non-private-member-variables-in-classes)
  std::string prop1; // NOLINT(misc-non-private-member-variables-in-classes)
};
class T2 {
public:
  std::map<std::string, T1> mapex1; // NOLINT(misc-non-private-member-variables-in-classes)
  void AddT1(std::string const &t1str) {
    T1 t1obj(t1str);
    mapex1.emplace(t1str, t1obj);
    mapex1[t1str].prop1 = "blabla"; // potential footgun!
  }
};

// SHENANIGAN: C++11 emplace() may or may not create in-place (eliding the move).
// more context https://jguegant.github.io/blogs/tech/performing-try-emplace.html

#if !defined(_WIN32)
// Also does split string;  C++17/20 replacement: std::string_view + std::from_chars
void stringRawDataAccess(std::string &comp);
void stringRawDataAccess(std::string &comp) {
  std::string component_name =
      comp.c_str(); // // NOLINT(readability-redundant-string-cstr) may or may not copy construct (careful)
  // char* p_component_name = component_name.data(); returns const char*
  char *p_component_name = &component_name[0]; // NOLINT(readability-container-data-pointer)
  // component_X_Y, X,Y in [0-9]+
  // char* component_name = "some_example_t1";
  if (p_component_name == nullptr) {
    return;
  }
  char const *name = strtok(p_component_name, "_"); // strok deprecated by windows
  if (name == nullptr) {
    return;
  }
  printf("%s\n", name);

  // awkward hackaround
  int the_int = -1;
  try {
    the_int = std::stoi(std::string(comp));
  } catch (...) {
    goto ACTIONEXIT;
  }
ACTIONEXIT:
  printf("%d\n", the_int);

  char *end;
  long const i = strtol(p_component_name, &end, 10);
  (void)i;
  // This requires usage of errno, so pick your poison.
  // alternative: use find with substring
}
#endif // !defined(_WIN32)

class ClassWithMutex { // class with mutex
  std::string s1;
  std::mutex m1;
  // copy constructor
  ClassWithMutex(ClassWithMutex const &class1) {
    s1 = class1.s1;
    // mutex has forbidden move and copy constructor, so it must be omitted.
  }
};

// SHENANIGAN Providing a const char* to function with reference will use the stack-local
// memory instead of using a copy. If further, c_str() is used to emplace into a std::map,
// this leads to UB due to usage of invalid memory once the stack local memory goes out of scope.
// - 1. In doubt, alloc a copy with `std::string newstring = std::string(some_string)`
// - 2. Especially in std::map or other owned containers.
// - 3. **Only** if there is an explicit comment on the storage including
//      handling of move and copy constructor, use `(const) char*` as provided
//      argument for `(const) std::string &`.

// Note: Reinterpreting bytes requires reinterpret_cast instead of static_cast.

int use_reinterpret_cast();
int use_reinterpret_cast() {
  // see also common.c no_reinterpret_cast
  // clang-format off
  uint8_t some_vals[9] = {0, 1, 0, 0, 0, 0, 0, 0, 0};
  // clang-format on
  int64_t const val = *reinterpret_cast<int64_t *>(&some_vals[1]);
  // SHENANIGAN less type safe than C variant (memcpy)
  // WRONG int64_t val = *reinterpret_cast<int64_t*>(some_vals[1]);
  if (val != INT64_MIN) {
    return 1;
  }
  return 0;
}

int ptr_no_reinterpret_cast();
int ptr_no_reinterpret_cast() {
  char some_vals[5] = {0, 0, 0, 0, 1};
  // SHENANIGAN less type safe than C variant
  // WRONG int32_t val = reinterpret_cast<int32_t*>(some_vals[1]);
  int32_t const *i32_arr_ptr = reinterpret_cast<int32_t *>(&some_vals[1]);
  (void)i32_arr_ptr;
  // dont return stack local variable here
  return 0;
}

void ptr_to_int();
void ptr_to_int() {
  char const str[] = "somestring";
  std::uintptr_t const uiptr_str = reinterpret_cast<std::uintptr_t>(str);
  // int_to_ptr
  // derived_str must satisfy aliasing rules!
  char const *derived_str = reinterpret_cast<char const *>(uiptr_str); // NOLINT(performance-no-int-to-ptr)
  (void)derived_str;
}

int32_t handle_allocation_failure_with_nothrow(char const *buf, size_t size);
int32_t handle_allocation_failure_with_nothrow(char const *buf, size_t size) {
  char *buf_cpy = new (std::nothrow) char[size];
  if (buf_cpy == nullptr) {
    return 1;
  }
  memcpy(buf_cpy, buf, size * sizeof(*buf_cpy));
  // compute ..

  delete[] buf_cpy;
  return 0;
}

int32_t handle_allocation_failure_with_bad_alloc(char const *buf, size_t size);
int32_t handle_allocation_failure_with_bad_alloc(char const *buf, size_t size) {
  char *buf_cpy;
  try {
    buf_cpy = new char[size];
  } catch (std::bad_alloc const &) {
    return 1;
  }
  memcpy(buf_cpy, buf, size * sizeof(*buf_cpy));
  // compute ..

  delete[] buf_cpy;
  return 0;
}
// https://wiki.sei.cmu.edu/confluence/display/cplusplus/MEM52-CPP.+Detect+and+handle+memory+allocation+errors

// SHENANIGAN https://en.cppreference.com/w/cpp/container/map/find
// "Compiler decides whether to return iterator of (non) const type by way of
// accessing map. Not the standard???

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wthread-safety-negative"

// Object oriented in-place mutex storage, with aforementioned limitation might not work.
// class Variable {
// public:
//   Variable() = delete; // forbid default constructor to prevent [] access in std::map
//   explicit Variable(std::string value)
//       : mValue(std::move(value)) {}
//   Variable(Variable const &aCpyVar) { mValue = aCpyVar.mValue; } // mutex requires copy constructor
//   std::string mValue;
//   std::mutex mValueMutex; // must not be initialized and must not be copied
// };
class Variable {
public:
  Variable() = delete;
  explicit Variable(std::string value)
      : mValue(std::move(value)) {}

  // No implicit copy or move anywhere:
  Variable(Variable const &) = delete;
  Variable &operator=(Variable const &) = delete;
  Variable(Variable &&) = delete;
  Variable &operator=(Variable &&) = delete;
  ~Variable() = default;

  // Explicit copy only when intentionally requested:
  [[nodiscard]] std::string snapshot() const {
    std::scoped_lock const lock(mValueMutex);
    return mValue;
  }

  std::string mValue;
  mutable std::mutex mValueMutex;
};
#pragma clang diagnostic pop
struct struct_iter {
  std::map<std::string, Variable> map_str_str;
};

int findReturnsMutIterAssignBoolValue(struct struct_iter *str_iter_ptr, std::string const &search_key, bool value);
int findReturnsMutIterAssignBoolValue(struct struct_iter *str_iter_ptr, std::string const &search_key, bool value) {
  auto var_iter = str_iter_ptr->map_str_str.find(search_key);
  if (var_iter == str_iter_ptr->map_str_str.end()) {
    return 1;
  }
  { // locked section
    std::unique_lock<std::mutex> const lock(var_iter->second.mValueMutex);
    if (value) {
      var_iter->second.mValue = std::string("true");
    } else {
      var_iter->second.mValue = std::string("false");
    }
  }
  return 0;
}

std::map<std::string, Variable> iterGetValues(struct struct_iter *str_iter_ptr, std::string const &search_key,
                                              bool value);
std::map<std::string, Variable> iterGetValues(struct struct_iter *str_iter_ptr, std::string const &search_key,
                                              bool value) {
  (void)search_key;
  (void)value;
  std::map<std::string, Variable> res;
  std::map<std::string, Variable>::iterator var_iter;
  for (var_iter = str_iter_ptr->map_str_str.begin(); var_iter != str_iter_ptr->map_str_str.end(); var_iter++) {
    std::unique_lock<std::mutex> const lock(var_iter->second.mValueMutex);
    res.emplace(std::piecewise_construct, std::forward_as_tuple(var_iter->first),
                std::forward_as_tuple(var_iter->second.mValue)); // multiple keys not possible in std::map
  }
  return res;
}

void use_mutex();
void use_mutex() {
  std::mutex m1; // incorrect for simplification
  std::lock_guard<std::mutex> const guard(m1);
  // critical section
  // Prefer immutable object, see SimplifiedImmutable for time critical code
  // or possible changes to use atomic swap ie via ImmutableObject, which is
  // automatically handled ptr with atomic cnt.
  // Consider using adaptions of SimplifiedImmutable for special cases, like
  // to forbid copy constructor, handle different types of callbacks, data etc.
}

template<typename T_Ret, typename Ty> class Callback {
  // how to update SimplifiedImmutable, typically via loop
};

// ImmutableObject as template for shared_ptr with constructors and operators on
// top. It usually has fancy templates to check and inline properties of a
// method externally provided often called 'update' via delegator/callback
// instead of fn ptrs for additional type and runtime safety.
// static_assert(std::is_copy_constructible<Type>::value, "not default constructible!");
// static_assert(std::is_default_constructible<Type>::value, "not copy constructible!");
template<typename T_in> class SimplifiedImmutable {
  SimplifiedImmutable();

  std::shared_ptr<T_in const> Get() const;
  void Set(T_in const &Val);
  void Set(T_in &&Val);
  void Update(Callback<void, T_in &> const &CallsLater);
  void Reset();
  T_in Type() const;

private:
  void Set(std::shared_ptr<T_in const> Val);
  std::shared_ptr<T_in const> m_Obj;
};
template<typename T_in> inline void SimplifiedImmutable<T_in>::Set(T_in const &Val) {
  Set(std::make_shared<T_in const>(Val));
}
template<typename T_in> inline void SimplifiedImmutable<T_in>::Set(std::shared_ptr<T_in const> Val) {
  std::atomic_store(&m_Obj, Val);
}
// ..

// idea: criteria-based (name) selection of operator implementation of class to
// reduce template boilerplate (concepts) should be possible in C++23 or something

// Naive DOD-based intrusive structure would use
// 1. std::vector for value_storage
// 2. std::map<std::string, int> for the index into value_storage
// 3. std::vector<int, std::mutex> for the mutexes

// googletest reference
// http://google.github.io/googletest/reference/actions.html

// SHENANIGAN googlemock googletest
// std::shared_ptr is not assignable
//   MOCK_METHOD3(TheMock_MockedFn, uint8_t(Object::enum0 e0, const std::string &arg1, std::shared_ptr<VarI> & var2));
//     EXPECT_CALL(*THE_MOCK, TheMock_MockedFn(_,"arg",_))
//       .Times(AtLeast(0))
//       .WillRepeatedly(DoAll(SetArgPointee<2>(map.find("map_key")->second),Return(0)));
// One must use
//   MOCK_METHOD3(TheMock_MockedFn, uint8_t(Object::enum0 e0, const std::string &arg1, std::shared_ptr<VarI> var2));
//     EXPECT_CALL(*THE_MOCK, TheMock_MockedFn(_,"arg",_))
//       .Times(AtLeast(0))
//       .WillRepeatedly(DoAll(SetArgReferee<2>(map.find("map_key")->second),Return(0)));
// or use 'Invoke(object_pointer, &class::method)' instead of 'SetArgReferee<X>(..>)'.

// SHENANIGAN googlemock requires default constructor, even though usage can
// create UB (for types without explicit default constructor).
// Workaround: Make default constructor protected and use FriendOfVariable2.
// #define protected public
// #include <Variable.h>
// #undef protected
class Variable2 {
private:
  friend class FriendOfVariable2;

protected:
  Variable2() = default;

public:
  // Variable2() = delete; // forbid default constructor to prevent [] access in std::map
  explicit Variable2(std::string value)
      : mValue(std::move(value)) {}                // initializer list
  Variable2 &operator=(Variable2 other) noexcept { // user-defined copy assignment (copy-and-swap idiom)
    std::swap(mValue, other.mValue);
    return *this;
  }
  Variable2(Variable2 const &aCpyVar) { mValue = aCpyVar.mValue; } // mutex requires copy constructor
  std::string mValue;
  std::mutex mValueMutex; // must not be initialized and must not be copied
};
struct struct_iter2 {
  std::map<std::string, Variable2> map_str_str;
};
class FriendOfVariable2 {
public:
  FriendOfVariable2() { mVar = Variable2(); }
  Variable2 mVar;
};

// SHENANIGAN googlemock creates default return values for mocked objects, which
// hides the origin of errors and invalidates iterators and pointers.
// SHENANIGAN cheat sheet by fuchsia is better than official docs and cook book
// Solution: EXPECT_CALL(testobject, testfunction(_, _, _)).WillOnce(DoAll(SetArgReferee<0>(v), SetArgReferee<1>(i), Return(true)));
// adjusted from https://fuchsia.googlesource.com/third_party/googletest/+/HEAD/googlemock/docs/cheat_sheet.md

// SHENANIGAN googlemock can require to introduce additional objects to prevent segfaults etc.
//   Mock function call argument (prevent null pointer access in non-mocked function):
// EXPECT_CALL(testobject, testfunction(_)).Times(AtLeast(1))
//                 .WillRepeatedly(Return(returnval));
// ON_CALL(testobject, defaultfunctioncall(_,_,_,_,_))
//                 .WillByDefault(Return(1));
// EXPECT_CALL(testobject, testfunction(_,"specialval1",_,_,_))
//                 .Times(AtLeast(0))
//                 .WillRepeatedly(DoAll(SetArgReferee<2>(mockedarg1),Return(0)));
// EXPECT_CALL(testobject, testfunction(_,"specialval2",_,_,_))
//                 .Times(AtLeast(0))
//                 .WillRepeatedly(DoAll(SetArgReferee<2>(mockedarg2),Return(0)));

// SHENANIGAN namespaces can not befriended, so test code relying on those
// plus macros or templates forces use of macro hacks to prevent outlined above
// to prevent accidental use of the default constructor: In short, friend
// classes are a leaky abstraction (useless or force to use the pattern
// everywhere).
// => In practice it is simpler to use
// - 1. hacks
// - 2. horrible behavior
// - 3. DOD / C with more sane ~~namespaces~~classes + more typed macros

// SHENANIGAN googlemock
// inline implementation in headers can not be mocked and fail with bogus errors
//   error: redefinition of constructor(const std::string& str)
//   ..
//   error: redefinition of constructor(const std::string& str)
// for each such used function.

// SHENANIGAN googlemock
// Template types force senseless duplicate code (not DRY),
// because templated functions can not be linked against. See 'SHENANIGAN DESIGN ERROR'.
// Googlemock assumes it can link against .h code, which is not the case for templates
// and all code should be directly used in the unit test instead like "inline fns".
// https://github.com/google/googletest/issues/2660

// PERF of exceptions with handling
// * Walk the stack with the help of the exception tables until it finds a handler for that exception
//   in the function info tables.
// * Unwind the stack until it gets to that handler.
// * Actually call the handler.
// => Even with additional bookkeeping by OS, this is slow.
// => ~1.5us per level of stack, see https://stackoverflow.com/questions/1018800/cost-of-throwing-c0x-exceptions/1019020#1019020
// without handling on x86_64 OS does heavy lifting, on x86 not.

// idea if needed
// - minimal own unit testing lib
//   * high perf + 0BSD to let others steal the code
// - minimal own injection lib
//   * high perf + 0BSD to let others steal the code

// SHENANIGAN
// "static initialization order fiasco problem"
// 2 static objects in 'x.cpp' and 'y.cpp', y.init() calls method on x object.
// poor solution "Construct On First Use Idiom", which never destructs
// better solution "Make it a lib" to provide explicit context instead of implicit
// object one, because comptime-code execution should not hide control flow
// okayish solution "Explicit dependencies on objects/strong coupling"

// Note
// << operator uses as few digits as possible to print, also omitting '.0' digits.

// SHENANIGAN
// The linker is a separate thing without knowledge on the compiler invocation,
// so it does not explain linking failures with context.
// Linkerpath filepath:line: undefined reference to `classname::functionname()'
// Most likely, functionname() was declared in class, but no implementation
// given as classname::functionname().
// Other typical causes are incorrect usage of mocking or linker substitution.

// performance traps https://wolchok.org/posts/cxx-trap-1-constant-size-vector/

// SHENANIGAN
// C++ conversion string to int is worse without boost, so use C's strtol from templates/common.c
// https://stackoverflow.com/questions/11598990/is-stdstoi-actually-safe-to-use

// Logging exceptions
// catch (const std::exception &e) {
//     log(e.what());
// }

// SHENANIGAN
// error: Unknown classname, did you mean xyz?
// headers with classes include another:
//  h1.h: #include h2.h
//  h2.h: #include h1.h
// must use in h1.h (assumed to be main class) as class declaration
//  class h2;

// SHENANIGAN
// Template usage with base class adding to map via emplace (base class with interfaces is not
// templated, specialized one is) may have undecipherable error messages (due no automatic upcast to base class):
//   file.cpp:1032:64:   required from here
//   /usr/include/c++/9/ext/new_allocator.h:146:4: error: no matching function for call to std::pair<const std::__cxx11::basic_string<char>, std::shared_ptr<FileInterface> >::pair(std::__cxx11::basic_string<char>, std::shared_ptr<File<std::__cxx11::basic_string<char> > >&)
//     146 |  { new((void *)__p) _Up(std::forward<_Args>(__args)...); }
//         |    ^~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// It does not matter to use std::shared_ptr<Variable<std::string>> var_obj = std::make_shared<Variable<std::string>>(varValue, varName.c_str(), varPath.c_str(), varAttr);
//      or std::shared_ptr<Variable<std::string>> var_obj(new Variable<std::string>>(varValue, varName.c_str(), varPath.c_str(), varAttr));
// Solution:
//   1. Make functions within interface class templated (no virtual) or purely virtual (no body and write 'virtual fnname() = 0;')
//   2. Remove all data from interface class
//   4. Check, if constructor of base class is public to make it accessible to specialized one
//   5. Use one of the following patterns:
//     + 1. fns not impacting object lifetime should use 'int foo(bar& b)'
//     + 2. fns consuming object should use 'baseobjfn(unique_ptr<specialobj> b)' and be called with std::move to move the value into fn
//     + 3. fns extending lifetime object should use 'baseobjfn(shared_ptr<specialobj>)' and care should be taken to avoid circular references

// SHENANIGAN DESIGN ERROR
// Virtual functions can only be used with overloaded and explicit implementations,
// because templated functions can not be linked against.
//    class Base {
//    public:
//       template <typename T> void f( T a ) {}
//       virtual void f( int a ) { std::cout << "base" << std::endl; }
//    };
//    class Derived : public Base {
//    public:
//       virtual void f( int a ) { std::cout << "derived" << std::endl; }
//    };
//    int main() {
//       Derived d;
//       Base& b = d;
//       b.f( 5 ); // The compiler will prefer the non-templated method and print "derived"
//    }
// Solution: 1. Use regular function overloading (copy-pasta or spaghetti code) or
// 2. template <typename T> std::string GetValueAsString() {}
//    template <typename Y=T>
//    std::string GetValueAsString() {
//      if (std::is_same<Y, std::string>::value) { return mtVal; }
//      else { return std::to_string(mtVal); }
//    }
// Solution 2. has drawback, that caller must know type or lookup must be annotated somewhere (ie in the base class),
// so we have barely an advantage over not using enum + union.

// Constructor types and assignment operator types
// NOLINTBEGIN(clang-diagnostic-padded)
class ExampleClass {
  int mValue{0};
  uint8_t _pad1[4]{};
  std::mutex mMut;
  // default ctor, generated only if no user ctors exist; primitives stay uninitialized unless initialized
  ExampleClass() = default;

  // move constructor (move means much (2) ampersand arg)
  // ExampleClass ex2 = std::move(ex1); // i.e. static_cast<ExampleClass &&>(ex1)
  // default: not declared if copy ops/dtor exist (falls back to copy ctor); deleted by std::mutex
  ExampleClass(ExampleClass &&aCpyVar) noexcept
      : mValue(std::move(aCpyVar.mValue)) {} // NOLINT(performance-move-const-arg)

  // simple constructor
  // ExampleClass ex1(1);
  // default: suppresses implicit default ctor unless = default is added
  explicit ExampleClass(int aValue) noexcept
      : mValue(aValue) {}

  // copy constructor: ExampleClass ex1(1); ExampleClass ex2(ex1); // also ExampleClass ex2 = ex1;
  // default: generated unless move ops exist; deleted by std::mutex -> requires opt-in
  ExampleClass(ExampleClass const &aCpyVar)
      : mValue(aCpyVar.mValue) {} // mutex requires copy constructor

  // On absence of assignment operators primitive types are assigned, whereas
  // the according default assignment (and on absence simple constructor) is
  // called

  // move assign operator (move means much (2) ampersand arg) usually used for move-only types
  // ExampleClass ex1(1); ExampleClass ex2(2); ex2 = std::move(ex1); // i.e. static_cast<ExampleClass &&>(ex1)
  // default: not declared if copy ops/dtor exist (falls back to copy-assign); deleted by std::mutex
  ExampleClass &operator=(ExampleClass &&other) noexcept {
    // swap lifts destruction and deallocation out of a critical/hot section
    // but is UB on unequal non-propagating allocators; std::move handles them safely and leaves other valid
    std::swap(mValue, other.mValue);
    return *this;
  }

  // simple assign operator (C++98 style)
  // copy assign operator (const& allows const sources & leaves other intact; C++98 non-const & is obsolete)
  // ExampleClass ex2(1), ex1(2); ex2 = ex1;
  // default: generated unless move ops exist; deleted by std::mutex
  ExampleClass &operator=(ExampleClass const &other) {
    // move leaves moved items "undestroyed" to have defined state for
    // different allocators usage not being UB
    // => no allocations => use std::swap
    // => allocations => use std::move
    if (this == &other) {
      return *this;
    }
    mValue = other.mValue;
    return *this;
  }

  // copy assign operator (must have a public copy assignment operator)
  // default: requires opt-in unless other assignment operators forbidden
  // ExampleClass &operator=(ExampleClass other) noexcept {
  //   std::swap(mValue, other.mValue);
  //   return *this;
  // }
  // Ambiguis cases if coexisting with other operators
  // ex2 = ex1;            // ERROR: ambiguous between operator=(const&) and operator=(ExampleClass)
  // ex2 = std::move(ex1); // ERROR: ambiguous between operator=(&&) and operator=(ExampleClass)
};
// NOLINTEND(clang-diagnostic-padded)

// https://stackoverflow.com/questions/1226634/how-to-use-base-classs-constructors-and-assignment-operator-in-c
// You can and might need to explicitly call constructors and assignment operators.
class Base {
  int32_t m_val;

public:
  Base(Base const &copyctor)
      : m_val(copyctor.m_val) {}
  // Base& operator=(const Base& copy_asgnctor) { this->m_val = copy_asgnctor.m_val; return *this; } // simple assign op, NOLINT
  Base &operator=(Base const &copy_asgnop) {
    if (this == &copy_asgnop) {
      return *this;
    }
    this->m_val = copy_asgnop.m_val;
    return *this;
  } // simple assign op, NOLINT
  Base &operator=(Base &&move_asgnop) noexcept {
    this->m_val = move_asgnop.m_val;
    return *this;
  } // move assign op, NOLINT
  // Existence of a destructor prevents implicit move constructor
};

class Derived : public Base {
  int additional_;

public:
  Derived(Derived const &d)
      : Base(d) // dispatch to base copy constructor
      , additional_(d.additional_) {}
  Derived &operator=(Derived const &d) { // simple assign op
    if (this == &d) {
      return *this;
    }
    Base::operator=(d);
    additional_ = d.additional_;
    return *this;
  }
  Derived &operator=(Derived &&d) noexcept { // move assign op
    if (this == &d) {
      return *this;
    }
    additional_ = d.additional_;
    Base::operator=(std::move(d));
    return *this;
  }
};

// Debugging templates guidelines
// * do *never* try to separate templates code into .h and .cpp. It will not work. Use .hpp.
// * static_assert everywhere
// * Sandboxes: Test as soon as it starts behaving weird, ideally with commits (ie on separate branch)
// * Specify temporary types for better source location info, debugging, to prevent compiler limitations etc
// * use typeid: std::cout << "testing type " << typeid(T).name() << std::endl;
// * remove unnecessary default implementations
//     template<typename T, bool is_integral = boost::is_numeric<T>::value >
//       struct my_traits;
//
//     template<typename T>
//       struct my_traits<T, true> {
//         typedef uint32_t cast_type;
//       };
//
//     template<typename T>
//       void print_whole_number(T &val) {
//         std::cout << static_cast<my_traits<T>::cast_type>(val) << std::endl;
//       }
// * use templight or metashell
// * try https://cppinsights.io
// * std::cout << "testing type " << typeid(T).name() << std::endl;
// * To generalize a type (GetVarAsString) via base class, one has to
//   overload the pure function and use inner functions as templates.

// From https://gpfault.net/posts/mapping-types-to-values.txt.html
// SHENANIGAN
// std::type_info::hash_code can return different values for different types
// for all std::type_info objects referring to the same type, their hash code is the same.
// type_id and dynamic_cast are the other options
// std::type_index

// Nice template overview: https://caiorss.github.io/C-Cpp-Notes/CPP-template-metaprogramming.html
// function overloading and the object code need a unique function name for
// every function, the compiler generates an unique name for every function
// overload, classes and template classes. This process is called name mangling,
// or name decoration and is unique to each compiler.
// Possible Template Parameters: 1. class or typename, 2. Integers, 3. Function pointer, 4. Member function pointer

// SHENANIGAN
// Non-template classes need to be stored in helper structure or have lookup
// helper function.

// SHENANIGAN
// Checking, if typename is a string is complex (even with C++17 extension)
#if __cplusplus > 201402L
template<typename STR> inline constexpr bool is_string_class_decayed = false;
template<typename... STR> inline constexpr bool is_string_class_decayed<std::basic_string<STR...>> = true;
// decay_t will remove const, & and volatile from the type
template<typename STR> inline constexpr bool is_string_class = is_string_class_decayed<std::decay_t<STR>>;
template<typename TChar, typename TString>
inline constexpr bool is_string = is_string_class<TString> && std::is_same_v<TChar, typename TString::value_type>;
static_assert(is_string_class<std::string>);
static_assert(is_string_class<std::wstring const &>); // that's why we need decay_t
static_assert(!is_string_class<int>);
static_assert(!is_string_class<double const>);
static_assert(!is_string_class<char const *>);
static_assert(!is_string_class<std::vector<char>>);
#endif

// SHENANIGAN
// stringstream is simpler to use than template code (DIY is annoying)
// std::string GetValueAsString() override {
//     std::stringstream ss;
//     ss << (*mtValue);
//     return ss.str();
// }

// SHENANIGAN
// std::to_string not defined for std::string, which is ennoying for generics

// SHENANIGAN
// Errors are unfeasible to decipher. Consider
// std::string GetValueAsString1() {
//   if (!std::is_same<bool, Y>::value && !std::numeric_limits<Y>::is_integer && !std::is_floating_point<Y>::value) { return *mtValue; }
//   else { return std::to_string(*mtValue); }
// }
// template <typename Y=T>
// std::string GetValueAsString2() {
//   if (std::is_same<std::basic_string<char>, Y>::value) { return *mtValue; }
//   return std::to_string(*mtValue);
// }
// Neither function works and comparing types in templates is very cryptic.

// SHENANIGAN
// Errors from pure virtual functions, ie destructors, which are needed are cryptic:
// undefined reference to `VarInterface::~VarInterface()'
// Solution: Change 'virtual ~VarInterface() = 0' to 'virtual ~VarInterface() {}'

// Singleton http://www.java2s.com/example/cpp/template/create-the-singleton-template.html
// https://stackoverflow.com/questions/41328038/singleton-template-as-base-class-in-c

// Using C++ as C with templates:
// 1. Compile with g++, link with gcc
//   g++ -nodefaultlibs -fno-exceptions -fno-rtti -std=c++11 -c main.cpp -o main.o
//   gcc -o main main.o
// 2. Using clang
//   clang++ -nodefaultlibs -fno-exceptions -fno-rtti -std=c++11 -c main.cpp -o main.o
// Mac might need `-nostdlib -L libcpath` due to automatically invoking -stdlib=libc++.
//
// Separately linking libc++:
// clang your.cpp -lstdc++

// SHENANIGAN
// make_shared is faster due having references next to storage
// make_shared and weak_ptr do not co-exist well, because one can only call the
// destructor to remove all associated memory.

// SHENANIGAN
// Problem auto does verbatim replacement of the return type, which can hide a stack-local copy
// Solution: Only use 'auto' for well-known iterators and status tuples, **never**
// for objects.

#if defined(_POSIX)
// IPC over shared process memory
enum ProcState { IDLE, STOPPING, RUNNING };
static void *some_memregion = nullptr; // c++ only
static bool app_stopped = false;
void some_ipc() {
  some_memregion = mmap(nullptr, sizeof(ProcState), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0);
  if (some_memregion == MAP_FAILED) {
    perror("mmap failed");
    exit(1);
  }
  ProcState proc_state = ProcState::IDLE;
  memcpy(some_memregion, &proc_state, sizeof(proc_state));

  // process/thread creation

  // write to process/thread
  proc_state = ProcState::RUNNING;
  memcpy(some_memregion, &proc_state, sizeof(proc_state));
  msync(some_memregion, sizeof(proc_state), MS_SYNC | MS_INVALIDATE);
  printf("starting proc_state...");
}

void ipc_read() {
  while (!app_stopped) {
    ProcState proc_state; // undefined
    // get old state
    memcpy(some_memregion, &proc_state, sizeof(proc_state));
    switch (proc_state) {
      case ProcState::STOPPING: {
        proc_state = ProcState::IDLE;
        // write back new state
        memcpy(some_memregion, &proc_state, sizeof(proc_state));
        msync(some_memregion, sizeof(proc_state), MS_ASYNC);
        break;
      }
      case ProcState::IDLE:
        [[fallthrough]];
      case ProcState::RUNNING:
        break;
    }
  }
}
#endif // defined(_POSIX)

// SHENANIGAN
// interoperating type safe with c strings is very cumbersome
void cstring_interop_annoying();
void cstring_interop_annoying() {
  char const *cmd = "ls";
  char const *const buffer[] = {"ls", "-l", nullptr};
  char *const *argv = const_cast<char *const *>(buffer);
  // Posix name is deprecated, use _execve
#if defined(_WIN32)
  intptr_t execed = _execve(cmd, argv, nullptr);
#else  // !defined(_WIN32)
  const intptr_t execed = execve(cmd, argv, nullptr);
#endif // defined(_WIN32)
  (void)execed;
}

#if defined(_WIN32)
// unique_ptr pattern to handle file handles and cleanup via RAII
void raii_filehandles();
void raii_filehandles() {
  std::string sFile = "blablabla";
  char csFile[MAX_PATH] = "";
  memcpy(csFile, sFile.c_str(), sFile.size());
  std::unique_ptr<void, decltype(&CloseHandle)> hFile(nullptr, CloseHandle);
  // GENERIC_WRITE, FILE_SHARE_WRITE for setting anything on the file
  // accessors: SYNCHRONIZED, GENERIC_READ, GENERIC_WRITE
  // shared_as: FILE_SHARE_READ, FILE_SHARE_WRITE
  // ops: CREATE_ALWAYS (overwrite if existing), OPEN_EXISTING
  HANDLE tmphFile =
      CreateFile(csFile, GENERIC_READ, FILE_SHARE_READ, nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
  if (tmphFile == INVALID_HANDLE_VALUE)
    fprintf(stderr, "could not open file handle\n");
  hFile.reset(tmphFile);

  // do some work
  // < unique_ptr deleter is run
}

void systemtime_filetime();
void systemtime_filetime() {
  // { 0 }; // looks like compiler does not support C initialization list (since C11/C++11)
  // -Wmissing-field-initializers complains, but technically the default init is called by applying value to other fields.
  // except if the structure/union/enum has default fields/is no POD
  // = { .. }; as C initialization list exists since C11/C++11
  // SYSTEMTIME st_base = { 0 };
  SYSTEMTIME st_base;
  memset(&st_base, 0, sizeof(st_base));
  st_base.wYear = 2000;
  FILETIME ft_base;
  FILETIME ft_wanted;

  bool bSt = false;
  bSt = SystemTimeToFileTime(&st_base, &ft_base);
  if (bSt == false)
    exit(1);

  st_base.wMonth = 12;
  st_base.wDayOfWeek = 12;
  st_base.wDay = 12;
  st_base.wHour = 12;
  st_base.wMinute = 12;
  st_base.wSecond = 12;
  st_base.wMilliseconds = 12;
  bSt = SystemTimeToFileTime(&st_base, &ft_wanted);
  if (bSt == false)
    exit(2);
}

// https://stackoverflow.com/questions/70715882/modify-file-create-time-in-windows-using-only-c

// windows GetLastError
//
// #include <system_error>
void printGetLastError();
void printGetLastError() {
  DWORD error = GetLastError();
  std::string message = std::system_category().message(static_cast<int32_t>(error));
  fprintf(stdout, "ERROR: %s\n", message.c_str());
}
#endif // defined(_WIN32)

/// Prefer 'if constexpr' over 'enable_if' over SFINAE to keep things readable.
/// Prefer template type specialization, if possible ('template <int T>').
/// enable_if, enable_if_t etc available since C++14 (implementable via SFINAE)
/// if constexpr since C++17 (not implementable via SFINAE)
// template <typename _Integral>
// void BestPracticeTemplateUsage(std::unique_ptr<Class<_Integral>> & ClassRef, const _Integral expected)
// {
//   // prefer in class definition:
//   static_assert( std::is_same<_Integral, int64_t>::value || std::is_same<_Integral, double>::value );
//   if constexpr (std::is_same<_Integral, int64_t>::type_id) {
//     std::shared_ptr<const CIntVal> out_data = ClassRef->GetTypedData();
//     TEST_EQUAL(out_data->ToInt64(), expected);
//   }
//   else if constexpr (std::is_same<_Integral, double>) {
//     std::shared_ptr<const CIntVal> out_data = ClassRef->GetTypedData();
//     TEST_EQUAL(out_data->ToDouble(), expected);
//   } else {
//     static_assert(!std::is_same<_Integral, _Integral>::value); // template error
//   }
// }

// substitution failure is not an error (SFINAE) to conditionally include
// function best via https://en.cppreference.com/w/cpp/types/enable_if
// using enable_if_int64 = std::enable_if_t<true, int64_t>::value>;
// using enable_if_double = std::enable_if_t<std::is_base_of<Foo, T>::value>;
// template <typename T, typename = std::enable_if_t< std::is_base_of<Foo, T>::value>

// more simple std::is_same<T, int64_t>:
template<typename T_Integral, typename std::is_same<T_Integral, int64_t>::type_value> void fun_placeholder1();

// Forward declaration must specify one template per class and variable name
// in order of first occurrence.
// template<typename T>
// template <int N>
// class Outer<T>::Inner {};
// or Class1<T>::Fn1(const Class2<N> arg) { .. }

// https://stackoverflow.com/questions/2351148/explicit-template-instantiation-when-is-it-used
// Best practice to prevent hidden code bloat is "template interface":
// interfacefile.xyz = [template_interface.hpp|template.h]
// interfacefile.xyz
//   no includes of template.[hpp|cpp]
//   template fn + class declarations
//   extern template class Class<int>;
//   typedef Class<int> ClassInt;
// template.hpp
//   include of interfacefile.xyz
//   template fn + classes implementations
// template.cpp
//   include of interfacefile.xyz and template.hpp
//   include of _def files for the static bits, see IWYU and clang tooling
//   template class Class<int>;
// usage.cpp
//   include interfacefile.xyz
//   ClassInt classIntInstance;

// With injection template.hpp also forces tests to be written inside, because
// underlying types must be resolved.
// Pure templates are ideal, since their testing can be contextual.

// templace specialization
//   template <typename T, bool AorB>
//   struct dummy;
//   template <typename T, true>
//   struct dummy {
//     static void MyFunc() {  FunctionA<T>(); }
//   }
//   template <typename T, false>
//   struct dummy {
//     static void MyFunc() {  FunctionB<T>(); }
//   }
//   template <typename T>
//   void Facade() {
//     dummy<T, MeetsConditions<T>::value>::MyFunc();
//   }
// enable_if
//   template<typename _Integral, std::enable_if_t<true, int64_t>::value>
//   MyFunc() {
//     FunctionA<T>();
//   }
//   template<typename _Integral, std::enable_if_t<true, double>::value>
//   MyFunc() {
//      FunctionB<T>();
//   }
// specialization of member class
//   template<>
//   static void MyFunc<true>() {}
// specialization of member fn inside class
//   private:
//     template <int I>
//     void foo();

// void msvcExampleFunction()
// {
// printf("Function name: %s\n", __FUNCTION__);
// printf("Decorated function name: %s\n", __FUNCDNAME__);
// printf("Function signature: %s\n", __FUNCSIG__);
// // Sample Output
// // -------------------------------------------------
// // Function name: exampleFunction
// // Decorated function name: ?exampleFunction@@YAXXZ
// // Function signature: void __cdecl exampleFunction(void)
// }

// SHENANIGAN
// C++ standard forbids specializations of a templatized function inside a class
// (via SFINAE).
// This might work with enable_if if constexpr + static_cast.

// https://learn.microsoft.com/en-us/cpp/cpp/explicit-instantiation?view=msvc-170
// "The extern keyword in the specialization only applies to member functions
// defined outside of the body of the class. Functions defined inside the
// class declaration are considered inline functions and are always
// instantiated." => Always move template fn implementations outside of
// classes.

// original recursive version
// template<typename T, size_t S> inline constexpr size_t fname_offs(T const (&str)[S], size_t i = S - 1) {
//   return (str[i] == '/' || str[i] == '\\') ? i + 1 : (i > 0 ? fname_offs(str, i - 1) : 0);
// }
// template<typename T> inline constexpr size_t fname_offs(T (&str)[1]) {
//   (void)str;
//   return 0;
// }

// SHENANIGAN
// msvc has no reliable relative paths as macro yet (see experimental:deterministic mode)
// workaround get filename by Andry https://stackoverflow.com/a/54335644

template<typename T, size_t S> constexpr size_t fname_offs(T const (&str)[S]) {
  for (size_t i = S; i > 0; --i) {
    if (str[i - 1] == '/' || str[i - 1] == '\\') {
      return i;
    }
  }
  return 0;
}

namespace util_force_const_eval {
template<typename T, T v> struct const_expr_value {
  static constexpr T const value = v;
};
} // namespace util_force_const_eval
#define FORCE_CONST_EVAL(exp) util_force_const_eval::const_expr_value<decltype(exp), exp>::value
#define LEAF(FN) (&(FN)[FORCE_CONST_EVAL(fname_offs(FN))])

int testEq(int a, int b);
int testEq(int a, int b) {
  if (a != b) {
    // Prefer __FILE_NAME__, which also works in C. Ideally, the compiler
    // can be told to provide relative file paths.
    fprintf(stderr, "%s:%d got '%d' expected '%d'\n", LEAF(__FILE__), __LINE__, a, b);
    return 1;
  }
  return 0;
}

#if defined(CPP20)
template<class TVAL, class TEXP, class TEPS>
requires std::convertible_to<TVAL, double> && std::convertible_to<TEXP, double>
bool testApprox(const TVAL &Val, const TEXP &Expect, const TEPS &Eps) {
  return abs(Val - Expect) <= Eps;
}

template<class TVAL>
requires std::convertible_to<TVAL, double>
// inline typename std::enable_if<std::is_convertible<TVAL, double>::value, void>::type
bool isNan(const TVAL &Val) {
  return (Val != Val); // NaN => (Val != Val)
}

void test_testApprox();
void test_testApprox() {
  double a = 10.0;
  testApprox(a, 10.0, 0.00001);
}
void test_isNan();
void test_isNan() {
  double c = nan("");
  bool is_nan = isNan(c);
  (void)is_nan;
}
#endif // defined(CPP20)

void someLambda(bool bVal, std::string const &sName);
void someLambda(bool bVal, std::string const &sName) {
  auto DrawOp = [&](bool bVal1, std::string const &sName1) {
    if (bVal1) {
      fprintf(stdout, "%s\n", sName1.c_str());
    }
  };
  DrawOp(bVal, sName);
}

/// Windows Performance counter API's
// WINBASEAPI BOOL WINAPI
// QueryPerformanceCounter(__out LARGE_INTEGER *lpPerformanceCount);
// WINBASEAPI BOOL WINAPI
// QueryPerformanceFrequency(__out LARGE_INTEGER *lpFrequency);

// SHENANIGAN
// C++ does not capture C type problems, especially memcpy, memset etc
// Prefer ape_printing, not ape_printing_bad
#if defined(_WIN32)
void ape_printing_bad();
void ape_printing_bad() {
  std::fstream fs;
  fs.open("filename.txt", std::fstream::app | std::fstream::out);
  fs << "somestuff\n";
  fs.close();
}
#endif // defined(_WIN32)

#if defined(_WIN32)
// make msvc not complain about fopen
// to be used in first lines of .cpp file
#if defined(_MSC_VER)
// #define _CRT_SECURE_NO_WARNINGS
// #define _CRT_SECURE_NO_DEPRECATE
#endif // defined(_MSC_VER)
#endif // defined(_WIN32)
void ape_print();
void ape_print() {
  FILE *f1 = fopen("file1", "a+");
  if (f1 != nullptr) {
    fprintf(f1, "sometext\n");
    fprintf(f1, "f1 ptr: %p\n", static_cast<void *>(f1));
    fclose(f1);
  }
}

[[noreturn]] void ape_throw();
[[noreturn]] void ape_throw() { throw std::runtime_error("error"); }

// Cast iterator to pointer
void ape_itertoptr();
void ape_itertoptr() {
  std::string const my_str = "hello world";
  std::string::const_iterator const it = my_str.cbegin();
  assert(it != my_str.cend());
  char const *pointer_inside_buffer = &*it;
  fprintf(stdout, "%s\n", pointer_inside_buffer);
}

// SHENANIGAN
// destructors of virtual classes should ALWAYS have lifetime annotation
// Otherwise: hell to debug, because ambiguous object lifetimes
// (unless final class)
// Use clang -Wnon-virtual-dtor or recent msvc (~ year 2020)

// SHENANIGAN
// Classes must be annotated as final, if they are not supposed to be inherited from.

// SHENANIGAN
// Delete copy + move constructors for non-final classes with no pure-virtual methods.

// Consider marking copy constructr as explicit and deleting copy assignment, if
// copying class is expensive. Consider providing a "clone fn" as syntactic sugar.

// SHENANIGAN
// synchronization of virtual classes should ALWAYS be annotated
// Otherwise: hell to debug, because ambiguous synchronization

// SHENANIGAN clang-format annoyingly verbose to setup and configure
// clang-format -style=llvm -dump-config > .clang-format

// https://learn.microsoft.com/de-de/cpp/error-messages/compiler-warnings/compiler-warning-level-1-c4251?view=msvc-170
// SHENANIGAN poor phrasing of "use virtual classes or c abi for dll exports"
// class __declspec(dllexport) X
// {
// public:
//     X();
//     ~X();
//     void do_something();
// private:
//     void do_something_else();
//     std::vector<int> data; // warning c4251
// };
// SHENANIGAN no explanation how dllexports can be omitted (private classes)

// SHENANIGAN Error C2681 invalid expression type for dynamic_cast
// is confusing. The type may simply not known instead of "invalid".

// SHENANIGAN: high_resolution_clock not implemented across libstds;
// use steady_clock for measurements, system_clock for wall-clock time
void use_chrono();
void use_chrono() {
  // auto timeFromDb = std::chrono::system_clock::from_time_t(std::mktime(&dbTime));

  auto t_start = std::chrono::steady_clock::now();
  // the work...
  auto t_end = std::chrono::steady_clock::now();
  double const elapsed_time = std::chrono::duration<double, std::milli>(t_end - t_start).count();
  int64_t const elapsed_time_ms_cast = std::chrono::duration_cast<std::chrono::milliseconds>(t_end - t_start).count();

  double const elapsed_time_ms =
      std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t_start).count();
  (void)elapsed_time;
  (void)elapsed_time_ms_cast;
  (void)elapsed_time_ms;
  // fprintf ..
}

// UB: OOB access very evil and may lead to eventual crashes.
// ape_debug via tracing amount of expected loops vs actual loops, which may
// prevent crash.

// SHENANIGAN C2259 'class' : cannot instantiate abstract class
// if virtual function overload is missing from class provides no correct source
// locations (may point to useless template classes instead)

// Bounded quantification
// universal or existential quantifier which are restricted to range only over subtypes
// of a particular type (parametric polymorphism <-> subtyping)

// F-bounded quantification
// * purpose: allow polymorphic fns to depend on specific behavior of objects
//   instead of type inheritance
// * assume: record-based model for object classes (each class member is record element and class members are named fns)
// * application of bounded quantification on recursive types

// The Curiously Recurring Template Pattern (CRTP) = F-bounded polymorphism (subform of F-bounded quantification)
// * Data, context and interaction (DCI)
// * no runtime overhead in contrast to dynamic
// * simplified with C++23
template<class T> class Base1 {
  // methods within Base1 can use template to access members of Derived
};
class Derived1 : public Base1<Derived> {
  // ..
};
// Use case Static Polymorphism
template<class T> struct Base2 {
  void interface() { static_cast<T *>(this)->implementation(); }
  static void static_func() { T::static_sub_func(); }
};
struct Derived2 : Base2<Derived> {
  void implementation();
  static void static_sub_func();
};
// other use cases include object counter, polymorphic chaining|copy construct

// simple template specialization

// SHENANIGAN streams do not enforce C abi and are overly complex for printing memory
// This may hide serious bugs like memcpy to std::vector<bool>.
void stream_flags();
void stream_flags() {
  // https://codereview.stackexchange.com/questions/165120/printing-hex-dumps-for-diagnostics
  std::vector<uint8_t> array{1, 0, 0, 0};
  // SHENANIGAN implicit instantiation is allowed at least in msvc of visual studio 2015
  std::fstream fstream{"somestream.txt", std::fstream::app | std::fstream::out};
  /*fstream.open();*/
  auto flags = fstream.flags();
  fstream << std::hex;
  for (uint32_t i = 0; i < array.size(); i += 1) {
    fstream << std::hex << static_cast<unsigned int>(array[i]);
  }
  fstream.flags(flags);
  fstream << "\n";
  fstream.close();
}

// SHENANIGAN Unspecified how the compiler treats references (pointer or copy),
// so "Strict Aliasing Rule" still applies.

// SHENANIGAN C++ compilers
// msvc Compiler Warning (level 2) C4308
// constexpr int64_t cnt_value = (int64_t)((uint64_t) 1 << 63)
// leads to weird warnings, even though its clear that we want to construct a number at comptime
// constexpr int64_t cnt_value = -(((int64_t)1 << 32) + (int64_t)UINT32_MAX);

// SHENANIGAN
// incomplete type can not be instantiated in template:
// * pull in all headers deps of headers
// * class forward declares may create circular dependencies
// * build each file individually
// * might be a circular dependency during template usage

// SHENANIGAN missing virtual destructor for non-final methods in classes technically UB
class ISomeInterface {
public:
  virtual int SomeMethod() = 0;
  // without below fn
  // error: 'ISomeInterface' has virtual functions but non-virtual destructor [-Werror,-Wnon-virtual-dtor]
  virtual ~ISomeInterface() = 0;
};
class CSomeClass : public ISomeInterface {
public:
  CSomeClass();
  int SomeMethod() override { return 1; }
  virtual ~CSomeClass() override;
};
class CSomeDerivedClass final : public CSomeClass {
public:
  CSomeDerivedClass();
  int SomeMethod() override final { return 2; }
  virtual ~CSomeDerivedClass() override final; // optional virtual
};

//====injection via override implementation of base class
// idea: write the private class of "SomeClass" via replacing the shared_ptr
// which the class holds to the private class with the struct class instead.
struct CTestSomeInterface : ISomeInterface {
  int SomeMethod() override {
    // do injected functionality
    return 0;
  }
};

// SHENANIGAN superfluous distinction between dynamic_cast (pointers) and std::dynamic_pointer_cast (shared ptrs)
// if (dynamic_cast<ptrChildClass*>(ptrBaseClass) != nullptr)
// {
//   // found ptrChildClass
// }

struct SomeDll {
  std::string m_filename;
  static void SetupDll(std::string const &config_file) {
    // do stuff and simplify by comparing to config_file
    if (config_file == "DriverError") {
      throw std::runtime_error("DriverError: sometext");
    }
    if (config_file == "InitError") {
      throw std::runtime_error("InitError: sometext");
    }
    if (config_file == "NoDeviceError") {
      throw std::runtime_error("NoDeviceError: sometext");
    }
    // skip unknown runtime_error and unknown exception here for brevity
  }
};

int why_exceptions_dont_scale(char *errmsg_ptr, uint32_t const *errmsg_len);
int why_exceptions_dont_scale(char *errmsg_ptr, uint32_t const *errmsg_len) {
  // SHENANIGAN clangd
  // shows ISO C++11 does not allow conversion from string literal to 'char *const' instead of
  // recommending the proper fix below
  // constexpr char * const_drivermsg = "DriverError: ";
  constexpr char const_drivermsg[] = "DriverError: ";
  constexpr char const_initmsg[] = "InitError: ";
  constexpr char const_nocamfoundmsg[] = "NoCameraFound: ";
  // Underlying idea: prefix exception strings with text. Below case handling
  // shows how error prone this is to make runtime decisions with C abi
  // compatibility across dll. And this does not cover compiler mangling and
  // dependency on runtime etc.
  // Further more, tooling like clangd is unable to infer all possible strings
  // to enforce correct error handling of the bubbled up exceptions and not even
  // all possible derived exception types.
  try {
    SomeDll::SetupDll("someconfig_file");
  } catch (std::runtime_error &rt_err) {
    std::string const err = rt_err.what();
    // std::string::StartsWith : err.rfind("DriverError:", 0) == 0)
    if (err.rfind(const_drivermsg, 0) == 0) {
      int const st = snprintf(&errmsg_ptr[0], *errmsg_len, "%s", &err.c_str()[sizeof(const_drivermsg)]);
      if (st <= 0) {
        return 1; // C89 allows less than 1, C99 NULL
      }
      return 2;
    }
    if (err.rfind(const_initmsg, 0) == 0) {
      int const st = snprintf(&errmsg_ptr[0], *errmsg_len, "%s", &err.c_str()[sizeof(const_initmsg)]);
      if (st <= 0) {
        return 1;
      }
      return 2;
    }
    if (err.rfind(const_nocamfoundmsg, 0) == 0) {
      int const st = snprintf(&errmsg_ptr[0], *errmsg_len, "%s", &err.c_str()[sizeof(const_nocamfoundmsg)]);
      if (st <= 0) {
        return 1;
      }
      return 3;
    }
  } catch (std::exception &exc) {
    std::string const err = exc.what();
    int const st = snprintf(&errmsg_ptr[0], *errmsg_len, "%s", &err.c_str()[sizeof(const_nocamfoundmsg)]);
    if (st <= 0) {
      return 1;
    }
    return 100;
  }
  return 0;
}

// SHENANIGAN tagged unions before C++17 std::variant unusable without third party solution

// idea shared_ptr in union in C++
// * painful
// https://clang.llvm.org/docs/UndefinedBehaviorSanitizer.html
// https://stackoverflow.com/questions/68963247/why-are-the-results-of-this-code-different-with-and-without-fsanitize-undefine
// https://stackoverflow.com/questions/73157920/undefined-behavior-according-to-clang-fsanitize-integer-on-libstdc-stdran
// https://en.cppreference.com/w/cpp/memory/shared_ptr/shared_ptr
// https://stackoverflow.com/questions/62959570/making-shared-ptr-from-the-raw-pointer-of-another-shared-ptr
// https://stackoverflow.com/questions/40302010/shared-ptr-in-union
// https://stackoverflow.com/questions/22832465/stdshared-ptr-in-a-union
// https://stackoverflow.com/questions/3521914/why-compiler-doesnt-allow-stdstring-inside-union/3521998#3521998 struct union_tmp
// https://stackoverflow.com/questions/121162/what-does-the-explicit-keyword-mean
// https://www.modernescpp.com/index.php/c-core-guidelines-rules-for-unions/
// https://www.quora.com/How-do-you-initialize-a-std-shared_ptr-in-C

union union_tmp {
  // WRONG
  // union_tmp() {}
  union_tmp()
      : ptr{} // <--
  {}
  ~union_tmp() {}
  union {
    int a;
    std::shared_ptr<std::vector<int>> ptr;
  };
};

int use_union_tmp();
int use_union_tmp() {
  union_tmp b;
  std::shared_ptr<std::vector<int>> const tmp(new std::vector<int>);
  b.ptr = tmp; // here segmentation fault happens
  return 0;
}

// SHENANIGAN exceptions implementation are complex
// See https://maskray.me/blog/2020-12-12-c++-exception-handling-abi
// and compare to setjmp and longjmp (store and retrieve stack)

// ====caching fixen
// https://stackoverflow.com/questions/1704907/how-can-i-get-my-c-code-to-automatically-print-out-its-git-version-hash
// try: specify macro via msvc compiler
// https://learn.microsoft.com/en-us/cpp/build/reference/d-preprocessor-definitions?view=msvc-170
// https://learn.microsoft.com/de-de/cpp/build/reference/compiler-options?view=msvc-170
// https://learn.microsoft.com/en-us/visualstudio/msbuild/cl-task?view=vs-2022
// adjust graphical msvc compiler invocation
// => must use build system to invoke correct flags, if they are changing to prevent cache misses
// resulting in unnecessary checks

// https://en.cppreference.com/w/cpp/atomic/memory_order
// * difference to C memory order =>
// * guide to check for yourself with cerberus

// SHENANIGAN
// templated classes with forwarded declared private class defined in cpp may
// prevent usage of 'MyClass class = MyClass();' due to unknown type, which
// needs to replaced by 'MyClass class();'

// SHENANIGAN implicit coercion via other class possible
// templated constexpr can coerce implicitly via other class, but it must have the direct includes.

// SHENANIGAN msvc before VS2022 also uses indirect includes for templates
// SHENANIGAN msvc before VS2022 created implicit assignment operators

// SHENANIGAN msvc
// private interior class may need inline constructor to propagate type
// information to header, if forward declared in header

// generic lambda with deduced return type with unpacking the return type
// using ReturnedType = typename std::result_of<CallableType()>::type;
// template <typename T = ReturnedType>
// typename std::enable_if_t<!std::is_same<ReturnedType, void>::value>
//   __ExecuteTask(T* = nullptr)
// {}
//
// template <typename CallableType>
// auto DelegateToThread(CallableType Callable)
// {
//   auto Task = MakeTask(Callable); // std::make_unique<Task<CallableType>>(Callable); with struct task
//   auto Result = Task->GetFuture(); // Task: m_Result.get_future();
//
//   // execute task
//   //  if (!m_Thread.IsExecutingThis())
//   //  AddTask(std::move(Task));
//   // else
//   //  Task->ExecuteTask(const_cast<Private&>(*this));
//
//   return Result.get();
// }

// SHENANIGAN No operator found
// Define one and look for all conflicting implementations, but this might not catch everything.
class OperatorExample {
  OperatorExample() {}
  ~OperatorExample() {}
  void operator*(OperatorExample &other) { m_value *= other.m_value; }
  uint32_t m_value;
};

// Techniques to debug templates https://stackoverflow.com/questions/7325910/debugging-template-instantiations
// Tool
// - https://github.com/mikael-s-persson/templight
// - better use C++20 concepts to parametrize templates
// * 1. Specify temporary types
template<typename T> T some_other_calc(T const &val) { return val; }
template<typename T> T calc(T const &val) {
  T temporary_ = some_other_calc(val);
  return temporary_ / 100.0;
}
// * 2. Use typeid
template<typename T> void test() { fprintf(stdout, "testing type %s\n", typeid(T).name()); }
// * 3. Avoid default implementations
// => Provide implementations or errors for all types without internal state.
// * 4. Use static_assert where possible
// * 5. Show intermediate type of computation
//  template <class T>
//  struct mp_debug : T::MP_DEBUG_FORCE_COMPILE_FAILURE {}; // Shows: Type 'int' cannot be used prior to '::' because it has no members [nested_name_spec_non_tag]
//  using Foo = int; // type to be inspected
//  template struct mp_debug<Foo>;
//  int template_compileerror_debug() {
//    mp_debug<Foo>{};
//  }
//  Shorter via
//  template<typename... Args> void whatis();
//  usage: whatis<T>();
// * 6. avoid decltype and std::declval if possible, for example via concepts
//   * check whether operator exists for identical types trivial,
//   for non-identical ones horrible to write without concepts
//     + https://www.sandordargo.com/blog/2021/02/10/cpp-concepts-motivations
//     + https://www.sandordargo.com/blog/2021/02/24/cpp-concepts-with-classes
//     + https://andreasfertig.blog/2024/01/cpp20-concepts-applied/
//     + https://www.sandordargo.com/blog/2021/05/05/cpp-concepts-and-logical-operators
//     + https://www.modernescpp.com/index.php/c-20-define-the-concept-equal-and-ordering/
// code from https://ideone.com/pldMrr by
// https://stackoverflow.com/questions/6534041/how-to-check-whether-operator-exists/6536204#6536204
// #include <iostream>
// #include <type_traits>
namespace CHECK {

#if defined(HAS_CPP20)
template<typename T1, typename T2>
concept CanMultiply = requires(T1 &a, T2 &b) { a * b; };
template<typename T1, typename T2>
requires CanMultiply<T1, T2> void mul(T1 &t1, T2 &t2) {
  t1.m = t1 * t2;
}

// same_as may use compiler intrinsics to compare types or use something like
// _EXPORT_STD template <class, class>
// constexpr bool is_same_v = false;
// template <class T>
// constexpr bool is_same_v<T, T> = true;
// _EXPORT_STD template <class T1, class T2>
// struct is_same : std::bool_constant<is_same_v<T1, T2>> {};

template<typename T1, typename T2>
requires std::same_as<T1, T2> void mul_sametype(T1 &t1, T2 &t2) {
  t1.m = t1 * t2;
}
// if unsure that RHS is a concept, check the libstd implementation
template<typename T>
// ad-hoc constraint, note keyword used twice
requires requires(T x) { x + x; } T add(T a, T b) {
  return a + b;
}

#else  // !defined(HAS_CPP20)
// check whether operator exists for identical types up to including C++17
struct No {};
template<typename T, typename Arg> No operator==(T const &, Arg const &);
template<typename T, typename Arg = T> struct EqualExists {
  // https://stackoverflow.com/questions/60386792/c20-comparison-warning-about-ambiguous-reversed-operator
  static constexpr bool value =
      !::std::is_same<decltype(*static_cast<T *>(nullptr) == *static_cast<Arg *>(nullptr)), No>::value;
};

// check whether operator exists for non-identical types has horrible error messages
// and is unusable for metaprogramming in C++14 without additional efforts
template<typename T1, typename T2> No operator*(const T1 &, const T2 &);
template<typename T1, typename T2> struct MulExists {
  static constexpr bool value =
      !::std::is_same<decltype(*static_cast<T1 *>(nullptr) * *static_cast<T2 *>(nullptr)), No>::value;
};
#endif // defined(HAS_CPP20)

} // namespace CHECK

struct A {
  bool operator==(A const &);
  int operator*(int factor) const { return m * factor; }
  int m;
};
struct B {
  short operator==(B const &);
};
struct C {};
struct D {
  short operator==(short);
};

int test_OperatorExistence();
int test_OperatorExistence() {
#if !defined(HAS_CPP20)
#if defined(HAS_CPP14)
  std::cout << "A::operator== () exists: " << CHECK::EqualExists<A>::value << '\n';
  std::cout << "B::operator== () exists: " << CHECK::EqualExists<B>::value << '\n';
  std::cout << "C::operator== () exists: " << CHECK::EqualExists<C>::value << '\n';
  std::cout << "D::operator== (short) exists: " << CHECK::EqualExists<D, short>::value << '\n';

  std::cout << "A::operator* () exists: " << CHECK::MulExists<A, int>::value << '\n';
  // std::cout<< "B::operator* () exists: " << CHECK::MulExists<B, double>::value << std::endl; // fails with bogus errors
#endif // defined(HAS_CPP14)
#endif // !defined(HAS_CPP20)

#if defined(HAS_CPP20)
  A a = {2};
  int b = 10;
  CHECK::mul(a, b);
  fprintf(stdout, "a: %d\n", a.m);
#endif // defined(HAS_CPP20)

  return 0;
}

// type punning template works via enum
// inside template class

// typeAt from https://stackoverflow.com/questions/72643091/how-to-get-an-element-of-type-list-by-index
#if defined(HAS_CPP20)
template<typename...> struct type_list {};
template<std::size_t I, typename T> struct typeAt;
template<std::size_t I, typename... Args>
struct typeAt<I, type_list<Args...>> : std::tuple_element<I, std::tuple<Args...>> {};
using L = type_list<int, char, float, double>;
using R = typename typeAt<0, L>::type;
using T = typename typeAt<2, L>::type;
static_assert(std::is_same_v<R, int>, "");
static_assert(std::is_same_v<T, float>, "");
#endif // defined(HAS_CPP20)

// class Functor {
// public:
//     R operator()(P1, ..., Pn) {
//         return R();
//     }
// };

struct Foo {
  Foo()
      : data(0) {}
  void sum(int i) { data += i; }
  int data;
};

// how are futures processed (by producer or consumer)?
// * immediately called on new thread
// * fancy way around creating thread (mixing asynchrony and parallelism)
// * futures require sync classes (impl defined)
// std::async for thread, return_val, fn_name, args
// std::future -> used by consumer via consumer.get()
// std::promise -> low level routines constructed by producer (for C interop)
// and offers methods like .getFuture()

int test_future();
int test_future() {
  Foo foo;
  // & mandatory for member functions, optional for free functions
  auto f = std::async(&Foo::sum, &foo, 42);
  f.get();
  std::cout << foo.data << "\n";

  return 0;
}

// test future by async fn from lambda from local fn
struct SPoint2D {
  int32_t x;
  int32_t y;
};
class CLambda {
public:
  CLambda()
      : m_ok(false) {}

  bool is_0point(SPoint2D const &pt) {
    if (pt.x == 0 && pt.y == 0) {
      this->m_ok = true;
      return true;
    }
    this->m_ok = false;
    return false;
  }
  void WhenMsgRead() {
    // SHENANIGAN VS2022 does not show "Function definition is not allowed here"
    //                                   vvv
    // auto is_other0point [=](const SPoint2D & pt) {
    //   return true;
    // };
    SPoint2D const pt_in = {0, 0};
    // SHENANIGAN Diagnostics to detect necessary scoping do not work, if fn
    // is invalid and may only indicate incorrect usage instead of lambda being
    // at forbidden location.
    std::future<bool> const res = std::async(&CLambda::is_0point, this, pt_in);
    res.wait();
    if (m_ok) {
      fprintf(stderr, "m_ok false");
    }
  }

private:
  bool m_ok;
};

// lambda_usage
// for map signature
// auto fn = [capture_list] (auto, val) { fn_body .. ; };
// auto fn = [capture_list] (const uint32_t & key, const uint32_t & val) { fn_body .. ; };
// with key,val being from map <uint32_t, uint32_t> for example traversed via
// template <typename Ty>
// inline void Foreach(const Ty& Operator) const {
//  for (auto It = m_Map.begin(); It != m_Map.end(); ++It)
//    Operator(It->first,*It->second);
// }
// Used via 'm_Map.Foreach(fn);' or lambda fn being in-place.
// Make sure to use 'const Ty& Operator' and 'inline' in the called fn 'Foreach'
// or the type will be incorrectly propagated.

// lambda_syntax capture_list
// [] nothing
// [this] this pointer per copy
// [var] var per copy
// [&bar] bar per reference
// [&] anything in scope per reference, better explicit list
// [=] anything in scope per copy, better use explicit list, copy only if needed
// [&var,=] var per reference, anything else per copy
// [=var, &] var per copy, anything else per reference, identically to [var, &]
// [&var, &] illegal !!
// [*this] use copy of this (since C++17)

// SHENANIGAN workaround char8_t from given char8_t string literals (u8"", u8R"")
#if defined(HAS_CPP20)
inline char const *operator""_SC(char8_t const *str [[clang::lifetimebound]], std::size_t /*unused*/) {
  return reinterpret_cast<char const *>(str);
}
// Unfortunately string literals are not constexpr in C++20:
// constexpr char const* operator""_SC_constexpr(const char8_t* str, std::size_t) {
//    return reinterpret_cast< const char* >(str);
//}

// More sane alternative would be to use _UC for unsigned char like C23.
// Best solution: use /utf-8 in msvc and use clang/gcc defaults of UTF-8
// and have "default utf-8 strings" instead of "code-page dependent encoding"
// without any usage of u8"unnecessary" instead of u8"only guaranteed utf-8 string".
// C interop requires usage of macros xor /utf-8.
void test_char_encoding();
void test_char_encoding() {
  // FIXME check reflog
  // SHENANIGAN conform.nvim and/or clang-format version 19.1.2 breaks german characters on Windows
  // and it ignores clang-format off
  // clang-format off
  // const unsigned char somechar1 = ''; // 188, Character too large for enclosing character literal type [character_too_large]
  // const signed char somechar2 = ''; // -68, Character too large for enclosing character literal type [character_too_large]
  // const char somechar3 = ''; // -68, Character too large for enclosing character literal type [character_too_large]
  // const uint8_t somechar4 = ''; // 188, Character too large for enclosing character literal type [character_too_large]
  // const char umlaut_ue[] = "ö"; // works
  // clang-format on
}

// C++17 compliant alternative:
// template  <typename Ty>
// using can_create_string_from = std::is_convertible<Ty,std::string>;
// template  <typename Ty>
// using can_create_wstring_from = std::is_convertible<Ty,std::wstring>;
// used via
// can_create_string_from<Ty>::value

template<typename Ty>
concept can_create_string_from = requires(Ty t1) { static_cast<std::string>(t1); };

template<typename Ty>
concept can_create_wstring_from = requires(Ty t1) { static_cast<std::wstring>(t1); };

// std::convertible_to means implicitly convertible to
// "can be implicitly and explicitly converted to the type To"

template<typename Ty>
concept has_bound_toString = requires(Ty t1) {
  { t1.toString() } -> std::convertible_to<std::string>;
};
template<typename Ty>
concept has_free_toString = requires(Ty t1) {
  { toString(t1) } -> std::convertible_to<std::string>;
};
template<typename Ty>
concept has_toString = has_bound_toString<Ty> || has_free_toString<Ty>;

struct S_test_toString {
  int32_t mem;
  std::string toString() const { return std::to_string(mem); }
};
struct S_test_free_toString {
  int32_t mem;
};
std::string toString(S_test_free_toString sfree) { return std::to_string(sfree.mem); }
struct S_test_none_toString {
  int32_t mem;
};

static_assert(has_toString<S_test_toString>, "S_test_toString has no toString");
static_assert(has_bound_toString<S_test_toString>, "S_test_toString has no bound toString");
static_assert(!has_free_toString<S_test_toString>, "S_test_toString has free toString");
static_assert(has_free_toString<S_test_free_toString>, "S_test_free_toString has no free toString");
static_assert(has_toString<S_test_free_toString>, "S_test_free_toString has no toString");
static_assert(!has_free_toString<S_test_none_toString>, "S_test_none_toString has free toString");
static_assert(!has_bound_toString<S_test_none_toString>, "S_test_none_toString has free toString");
static_assert(!has_toString<S_test_none_toString>, "S_test_none_toString has free toString");

struct S_referenceMethods {
  static void referenceMethods() {
    S_test_free_toString sfree = {1};
    std::string str1 = toString(sfree);
    (void)str1;
  }
};

// same as https://mariusbancila.ro/blog/2022/06/20/requires-expressions-and-requires-clauses-in-cpp20/
// has_ostream matches free ostream
// Note that bound ostream does not work due to implicit this pointer being
// unavailable.
template<typename Ty>
concept has_ostream = requires(Ty t1, std::ostream &os) {
  { os << t1 } -> std::same_as<std::ostream &>;
};

// concept <=> constexpr bool
template<typename Ty>
constexpr bool has_ostream_altname = requires(Ty t1, std::ostream &os) {
  { os << t1 } -> std::same_as<std::ostream &>;
};
struct S_test_bound_ostream {
  int32_t mem;
  // You can not do it as a member function, because the implicit this parameter is the left hand side of the <<-operator.
  // SHENANIGAN clangd does not complain about this function:
  std::ostream &operator<<(std::ostream &ostr [[clang::lifetimebound]]) const {
    ostr << std::to_string(mem);
    return ostr;
  }
};
struct S_test_free_ostream {
  int32_t mem;
};
std::ostream &operator<<(std::ostream &ostr [[clang::lifetimebound]], S_test_free_ostream const &SFree_ostream) {
  ostr << std::to_string(SFree_ostream.mem);
  return ostr;
}

void test_ostream();
void test_ostream() {
  S_test_bound_ostream sbound_ostream1 = {1};
  std::stringstream ss1;
  (void)sbound_ostream1;
  (void)ss1;
  // SHENANIGAN: The ostream of sbound_ostream1 is unusable due to implicit this
  // ss1 << sbound_ostream1;
  // std::cout << ss1.str();

  S_test_free_ostream sfree_ostream2 = {1};
  std::stringstream ss2;
  ss2 << sfree_ostream2;
  (void)ss2;
}

static_assert(!has_ostream<S_test_bound_ostream>, "S_test_bound_ostream has a usable ostream");
static_assert(has_ostream<S_test_free_ostream>, "S_test_free_ostream has no ostream");

#if defined(_WIN32)
inline std::string ConvertWideToUtf8(std::wstring const &wstr) {
  int count =
      WideCharToMultiByte(CP_UTF8, 0, wstr.c_str(), static_cast<int32_t>(wstr.length()), nullptr, 0, nullptr, nullptr);
  if (count <= 0)
    return "";
  std::string str(static_cast<size_t>(count), 0);
  WideCharToMultiByte(CP_UTF8, 0, wstr.c_str(), -1, &str[0], count, nullptr, nullptr);
  return str;
}
inline std::wstring ConvertUtf8ToWide(std::string const &str) {
  int count = MultiByteToWideChar(CP_UTF8, 0, str.c_str(), static_cast<int32_t>(str.length()), nullptr, 0);
  if (count <= 0)
    return L"";
  std::wstring wstr(static_cast<size_t>(count), 0);
  MultiByteToWideChar(CP_UTF8, 0, str.c_str(), static_cast<int32_t>(str.length()), &wstr[0], count);
  return wstr;
}
#endif // defined(_WIN32)

struct ValRefStr {
  std::string val;
  std::string ref;
};
template<class Ty1, class Ty2> constexpr ValRefStr ConvertToString(Ty1 const &value, Ty2 const &reference) {
  // 1 enum
  // 2 integral types (integers)
  // 3 float types
  // 4 can_create_string_from (char*, std::string, with and without refs et)
  // * create copy
  // 5 can_create_wstring_from (wchar_t*, std::wstring, with and without refs et)
  // * create tmp copy and convert it to std::string
  // 6 composite types with custom string formatter: toString
  if constexpr (std::is_enum_v<Ty1>) {
    static_assert(std::is_same_v<Ty1, Ty2>);
    // FIXME: check if
    // 1. bound fn exists value.toString()
    // 2. free fn exists toString(value);
    // 3. if bound stream operator exists std::ofstream& operator << (std::ofstream & op);
    // 4. free stream operator exists with additional arg Ty1 value
    // if constexpr (std::is_invocable_v<decltype<&value.toString(), toString&, value>) {
    //
    // }
    // Problem with invocable is that scope must be known, so its not usable to argue
    // on "hasDecl" inside given type scope or in global scope
    // invocable only guards correct arguments, but the symbol must exist in scope
    // https://www.cppstories.com/2021/concepts-callables/
    // https://stackoverflow.com/questions/61260441/stdis-invocable-checking-for-member-function
    // https://stackoverflow.com/questions/67343673/c20-stdinvocable-syntax
    // one nice side effect is however to condition pure fns via regular invocable,
    // see https://johnfarrier.com/breaking-down-c20-callable-concepts/
    using Ty1_underlyingTy = typename std::underlying_type_t<Ty1>;
    auto val_casted = static_cast<Ty1_underlyingTy>(value);
    auto ref_casted = static_cast<Ty1_underlyingTy>(reference);
    return {std::to_string(val_casted), std::to_string(ref_casted)};
  } else if constexpr (std::is_integral_v<Ty1>) {
    static_assert(std::is_integral_v<Ty2>);
    return {std::to_string(value), std::to_string(reference)};
  } else if constexpr (std::is_floating_point_v<Ty2>) {
    static_assert(std::is_floating_point_v<Ty2>);
    return {std::to_string(value), std::to_string(reference)};
  } else if constexpr (can_create_string_from<Ty1>) {
    static_assert(can_create_string_from<Ty2>);
    return {std::string(value), std::string(reference)};
  }
#if defined(_WIN32)
  else if constexpr (can_create_wstring_from<Ty1>) {
    static_assert(can_create_wstring_from<Ty2>);
    // convert wstring -> string for utf8 encoded output
    return {ConvertWideToUtf8(std::wstring(value)), ConvertWideToUtf8(std::wstring(reference))};
  }
#endif // defined(_WIN32)
  else {
    return {value.toString(), reference.toString()};
  }
}

void test_ConvertToString();
void test_ConvertToString() {
  std::string s1 = "s1";
  std::string s2 = "s2";
  ValRefStr vals_refstr = ConvertToString(s1, s2);
  (void)vals_refstr;
}
#endif // defined(HAS_CPP20)

// SHENANIGAN MSVC C++20 freaks out on std::is_pod
// replace with std::is_standard_layout and/or std::is_trivial

// https://brevzin.github.io/c++/2021/11/21/conditional-members/
// https://brevzin.github.io/c++/2019/01/15/if-constexpr-isnt-broken/

// core guidelines
// https://www.sandordargo.com/blog/2021/10/13/cpp-concepts-core-guidelines
// * T.10: Specify concepts for all template arguments
// * T.11: Whenever possible use standard concepts
// * T.12: Prefer concept names over auto for local variables
// * T.13: Prefer the shorthand notation for simple, single-type argument concepts
// template<typename T>       // Correct but verbose: "The parameter is
//     requires sortable<T>   // of type T which is the name of a type
// void sort(T&);             // that is sortable"
//
// template<sortable T>       // Better: "The parameter is of type T
// void sort(T&);             // which is Sortable"
//
// void sort(sortable auto&); // Best: "The parameter is Sortable"
//
//
// The ability to specify meaningful semantics is a defining characteristic of a true concept, as opposed to a syntactic constraint. Example
// template<typename T>
// // The operators +, -, *, and / for a number are assumed to follow the usual mathematical rules
// concept Number = requires(T a, T b) { a + b; a - b; a * b; a / b; };
// template<Number N>
// auto algo(const N& a, const N& b)
// {
//     return a + b;
// }
// * Do not use negation in concepts, but more generalized ones

// SHENANIGAN C++20 has no default stream operator for enum classes, which
// forces explicit casts everywhere.
// Since C++11 there is at least std::is::enum and std::underlying_type.
// C++23 has std::to_underlying as shorthand for static_cast to the underlying type.

// SHENANIGAN C++26 Getting the string name from enum as template via
// reflection is discussed with this syntax:
// template <typename E>
// requires std::is_enum_v<E>
// constexpr std::string enum_to_string(E value) {
//   template for (constexpr auto e : std::meta::enumerators_of(^E)) {
//     if (value == [:e:]) {
//       return std::string(std::meta::name_of(e));
//     }
//   }
//   return "<unnamed>";
// }
//
// enum Color { red, green, blue };
// static_assert(enum_to_string(Color::red) == "red");
// static_assert(enum_to_string(Color(42)) == "<unnamed>");

// C++20 enum class workaround to get underlying type for printing
// Ty Result;
// if constexpr (std::is_enum_v<Result>) {
//  typedef std::underlying_type<_Type>::type _UnderlyingType;
//  _UnderlyingType UnderlResult = static_cast<_UnderlyingType>(Result);
// }

// A change is therefore required which does not match the C semantics,
// and C would then need to be updated to match.
// It should be pointed out that C technically does not have forward progress guarantees,
// but hints at maybe having some guarantees, therefore changes to C ought to consider
// also adding forward progress guarantees.

// SHENANIGAN C++11 to not including C++26 trivial infinite loops undefined behavior
// forward progress guarantee was added resulting in bad behavior
// https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2024/p2809r3.html

// SHENANIGAN syntax for operator call
// Input.operator ReturnValue()

// Wrapper to infer fn args
// template <typename ...T>
// decltype(auto) wrapper(T... t)
// {
//     return func_whos_sig_keeps_changing(t...);
// }

// ensure identical named fn exist in child class, ie for template programming
class ParentClass {
public:
  static int fn_HighLevelClass(int i) { return i; }
};
class ChildClass : ParentClass {
  static int fn_LowLevelClass(int i) {
    // could be more optimized to inline the call
    return fn_HighLevelClass(i);
  }
};

// requires #include <utility>
template<typename> struct is_pair : std::false_type {};
template<typename T, typename U> struct is_pair<std::pair<T, U>> : std::true_type {};

#if defined(HAS_CPP17)
// idea move std::variant here for cleaner overview
// - idea static dispatch via struct
// - idea move dynamic dispatch via std::variant here
// - idea dynamic dispatch via double vtable or something like that
//     https://iamsorush.com/posts/cpp-tag-dispatch/
//     https://gieseanw.wordpress.com/2018/12/29/stop-reimplementing-the-virtual-table-and-start-using-double-dispatch/
static_assert(std::is_unsigned_v<size_t>);

void map_insert();
void map_insert() {
  std::map<uint32_t, uint32_t> i32map;
  auto const [it, success] = i32map.insert({1, 2}); // decomposition declarations
  (void)it;
  (void)success;
}

void use_transform();
void use_transform() {
  std::string lc = "lowercase";
  std::transform(lc.begin(), lc.end(), lc.begin(), [](char c) { return (std::toupper(c)); });
}

// In theory hardware_constructive_interference_size should map to L1 cache line size and
// hardware_destructive_interference_size to the prefetcher size as potential multiple of
// hardware_constructive_interference_size (1x, 2x, ..), but the compile-time
// or runtime detection of hardware might not be sufficient.
// see also https://igoro.com/archive/gallery-of-processor-cache-effects/
// not supported by clang libcpp yet
// static_assert(std::hardware_constructive_interference_size <= std::hardware_destructive_interference_size,
//               "likely promote true-sharing size not lower equals likely avoid false-sharing size");

template<class ITR> void use_is_pair(ITR &&itr) {
  // access of itr->second ok.
  (void)itr;
  if constexpr (is_pair<ITR>::value) {
    printf("is_pair");
    // use here itr.first and itr.second
    // vvv
    // ..
  } else if constexpr (true) { // NOLINT(readability-simplify-boolean-expr)
    printf("longer constexpr example");
  } else {
    printf("unreachable");
  }
}

template<class ITR, typename = typename std::enable_if<is_pair<typename ITR::value_type>::value, ITR>::type>
decltype(auto) use_pair(ITR &&itr) {
  (void)itr;
  // access of itr->second ok.
}

int check_pair();
int check_pair() {
  std::map<int, int> foo{
      {1, 2},
      {3, 4},
  };
  use_pair(foo.begin());
  use_is_pair("");
  return 0;
}

void use_map_extract();
void use_map_extract() {
  std::map<int, std::string> map1{{1, "mango"}, {2, "papaya"}, {3, "guava"}};
  std::map<int, std::string> map2{{1, "banana"}, {2, "papaya"}, {3, "guava"}};
  auto nh = map1.extract(2);
  if (!nh.empty()) {
    nh.key() = 4;
    // nh.mapped() = "blabla"; mapped() showing the value is read-only
    auto const it1 = map1.insert(std::move(nh));
    (void)it1;
  }
  auto const it2 = map2.insert(map1.extract(1)); // splice from map1 into map2
  (void)it2;
  // we could also move the element to map2
}

void use_map_merge();
void use_map_merge() {
  std::map<int, std::string> ma{{1, "apple"}, {5, "pear"}, {10, "banana"}};
  std::map<int, std::string> mb{{2, "zorro"}, {4, "batman"}, {5, "X"}, {8, "alpaca"}};
  std::map<int, std::string> u;
  u.merge(ma); // {1, "apple"}, {5, "pear"}, {10, "banana"}
  u.merge(mb); // {1, "apple"}, {2, "zorro"}, {4, "batman"}, {5, "pear"}, {8, "alpaca"}, {10, "banana"}
  (void)u;
}

void use_map_swap();
void use_map_swap() {
  std::map<std::string, std::string> m1{{"γ", "gamma"}, {"β", "beta"}, {"α", "alpha"}, {"γ", "gamma"}};
  std::map<std::string, std::string> m2{{"ε", "epsilon"}, {"δ", "delta"}, {"ε", "epsilon"}};
  m1.swap(m2);
  (void)m1;
  (void)m2;
}

void use_insert_or_assign();
void use_insert_or_assign() {
  std::map<std::string, std::string> map1;
  auto const [it1, ec1] = map1.insert_or_assign("c", "cherry");     // pair.second = true -> inserted
  auto const [it2, ec2] = map1.insert_or_assign("c", "clementine"); // pair.second = false -> assigned
                                                                    // pair.first is iter with [key,value]
  (void)map1;
  (void)it1;
  (void)it2;
  (void)ec1;
  (void)ec2;
}

// #include <charconv> // std::from_chars
void use_from_chars();
void use_from_chars() {
  uint32_t cnt;
  std::string_view const valid_num_sv = "1234";
  auto [ptri1, ec1] = std::from_chars(valid_num_sv.begin(), valid_num_sv.end(), cnt);
  assert(ec1 == std::errc{});
  assert(cnt == 1234);

  std::string_view const invalid_num_sv = "zzzaaa";
  auto [ptr2, ec2] = std::from_chars(invalid_num_sv.begin(), invalid_num_sv.end(), cnt);
  assert(ec2 != std::errc{});
  // assert(ec2 == std::errc{});
}

void use_for_each();
void use_for_each() {
  std::map<uint32_t, uint64_t const *> m_indPtrLookup;
  uint64_t const val = 1;
  std::pair<uint32_t, uint64_t const *> const pair1{1, &val};
  auto const [it, success] = m_indPtrLookup.insert(pair1);
  (void)it;
  auto print = [](auto const &pair) {
    fprintf(stdout, "%u, %p\n", pair.first, static_cast<void const *>(pair.second));
  };
  std::for_each(m_indPtrLookup.begin(), m_indPtrLookup.end(), print);
}

#endif // defined(HAS_CPP17)

// idea sort in
// std::uniform_int_distribution<int32_t> Index(0, InclusiveEnd);
// fprintf(stdout, "RandomModulo: %d\n", RandomModulo);

// SHENANIGAN constexpr fn can return stack memory
// * gcc evals constexpr eagerly, llvm medium, msvc lazy
// * must be forced to be comptime via const lhs, static_assert
// => almost always use `static constexpr` to force constant-initialization
// (or `constexpr static`)

// to catch stack locals from constexpr
// run all tests with ASAN
// run both Debug and Release with ASAN with tests

//====code_version_changes

#if defined(HAS_CPP14)
// https://stackoverflow.com/questions/9407367/determine-if-a-type-is-an-stl-container-at-compile-time
// SHENANIGAN core guidelines have nothing on pattern matching std things
// type for STL containers. Reflection on (std) scope elements is not possible.
// clang-format off
namespace is_stl_container_impl {
template<typename T1> struct is_stl_container : std::false_type {};
template<typename T1, std::size_t N> struct is_stl_container<std::array<T1, N>> : std::true_type {};
template<typename... Args>           struct is_stl_container<std::vector<Args...>> : std::true_type {};
template<typename... Args>           struct is_stl_container<std::list<Args...>> : std::true_type {};
template<typename... Args>           struct is_stl_container<std::map<Args...>> : std::true_type {};
template<typename... Args>           struct is_stl_container<std::multimap<Args...>> : std::true_type {};
} // namespace is_stl_container_impl
// clang-format on
// type trait to utilize the implementation type traits as well as decay the type
template<typename T1> struct is_stl_container {
  static constexpr bool const value = is_stl_container_impl::is_stl_container<std::decay_t<T1>>::value;
};
void use_is_stl_container();
void use_is_stl_container() {
  printf("%d\n", static_cast<int>(is_stl_container<std::vector<int>>::value));
  printf("%d\n", static_cast<int>(is_stl_container<std::vector<int> const &>::value));
  printf("%d\n", static_cast<int>(is_stl_container<int>::value));
}
#endif // defined(HAS_CPP14)

// ideidea and add here HAS_CPP17

// SHENANIGAN decltype declval over multiple templates requires to query the
// public type of a child via using, because C++ is unable to infer the type
// from given types.

// keyword friend means
// 1. static
// 2. class can access private members

#if defined(HAS_CPP20)
// * added "constinit" to force static initilaization + offer mutability
// instead of constant `constexpr static`
// * improving readability of templates via concepts
// * std::format

// SHENANIGAN concept may or may not be accepted from constexpr for example in msvc.
// Do not nest concepts to prevent breaking of concept composition rules
// (see co_is_not_integral and addition_nonintegral2).
template<typename T1>
concept c_is_integral = std::is_integral_v<T1>;
template<typename T1>
concept co_is_not_integral = not std::is_integral_v<T1>;
// At least in experiments vvv works, whereas ^^^ does not.
template<typename T1>
requires std::is_integral_v<T1> T1 addition_integral(T1 num1, T1 num2) {
  return num1 + num2;
}

template<typename T1>
requires co_is_not_integral<T1> int addition_nonintegral1(T1 num1, T1 num2) {
  (void)num1;
  (void)num2;
  return 0;
}
// SHENANIGAN Not recommended to use nest concepts due to concept subsumption rules
// in conflict with core guidelines T.11: Whenever possible use standard concepts
template<typename T1>
requires(!std::is_integral_v<T1>) // () - Brackets in generics hint possible ambiguity
int addition_nonintegral2(T1 num1, T1 num2) {
  (void)num1;
  (void)num2;
  return 0;
}

void use_is_integral();
void use_is_integral() {
  int a = 1;
  int b = 1;
  int res = addition_integral(a, b);
  (void)res;

  struct Comp1 {
    int a;
    int b;
  };
  Comp1 comp1 = {1, 2};
  int zero = addition_nonintegral1(comp1, comp1);
  zero = addition_nonintegral2(comp1, comp1);
  (void)zero;
}

constexpr int32_t some_constexpr(int32_t val) { return 2 * val; }
consteval int32_t some_consteval(int32_t val) { return 2 * val; }
// looks like const is optional here
template<auto Value> consteval auto make_comptime() { return Value; }
consteval auto as_constant_orig(auto value) { return value; }

template<typename... Param> consteval decltype(auto) consteval_invoke(Param &&...param) {
  return std::invoke(std::forward<Param>(param)...);
}

// all the ways to force comptime evaluation in C++20
void use_comptime();
void use_comptime() {
  constexpr auto res0 = some_constexpr(42); // const + no comptime guarantee

  // no checks for global exit-time destructors
  constexpr static auto res1 = some_constexpr(42); // const + static
  static constexpr auto res2 = some_constexpr(42); // SHENANIGAN readability

  // allows checks for global exit-time destructors
  constinit static auto res3 = some_constexpr(42); // non-const + static
  static constinit auto res4 = some_constexpr(42);

  auto res5 = some_consteval(42); // comptime evaluated
  // res3 = 4;
  // res5 = 4;

  auto res6 = make_comptime<some_constexpr(42)>(); // comptime evaluated, bad syntax

  // another fn call, otherwise no downsides
  auto res7 = as_constant_orig(some_constexpr(42)); // comptime evaluated,

  auto res8 = consteval_invoke(some_constexpr, 42); // comptime evaluated,

  fprintf(stdout, "%d\n", res0 + res1 + res2 + res3 + res4 + res5 + res6 + res7 + res8);
}

#if !defined(__has_include)
#error "C++20 should have __has_include"
#endif // !defined(__has_include)

// Looks like some header guard is broken in Clang or Zig, which checks for C++23 instead of C++20.
// #include <numbers>
// void use_format();
// void use_format() {
//   std::string fmted = std::format("{}", std::numbers::pi_v<double>);
//   std::cout << fmted;
//   // SHENANIGAN std::print not part of C++20
// }

void use_contains();
void use_contains() {
  std::map<int, int> map1{{1, 0}, {2, 1}, {3, 1}};
  assert(map1.contains(1));
}

void use_try_emplace();
void use_try_emplace() {
  std::map<int, int> map1{{1, 0}, {2, 1}, {3, 1}};
  auto const [it, ec] = map1.try_emplace(1, 1);
  assert(map1.contains(1));
  (void)it;
  (void)ec;
}

// template<typename Ty1>
// IWritableInterface<Ty1>* CreateNewWritableInterface(const std::string& sname) {
//   using ObjInternalTy = typename CRegisterObj<Ty1>::InternalTy;
//   auto * pNextFreeRegSlot = GetNextFreeSlot();
//   return CRegisterObj<_ValueType>::template CreateRegisterObj<CWritableExtRegObj>(
//     sname
//     , reinterpret_cast<ObjInternalTy*>(pNextFreeRegSlot)
//   );
// }

void use_template_template();
void use_template_template() {
  // CreateNewWritableInterface<std::string>("test123");
}

void use_thread();
void use_thread() {
  // idea
}

void use_jthread();
void use_jthread() {
  // idea std::jthread
}

#endif // defined(HAS_CPP20)

// SHENANIGAN msvc custom predicate compiler messages may be horrible, for example if const is missing
// std::multiset

struct use_CustomComparator { // also known as predicate
  int32_t a;
  int32_t b;
  struct CustomComparator {
    bool operator()(int32_t const &lhs, int32_t const &rhs) const { return lhs < rhs; }
  };
  std::multiset<int32_t, CustomComparator> mset1;
  // requires also move assign and move constructor
};

// SHENANIGAN pure virtual method in interface must be used by overridden pure method
// to infer the concrete method implementation or the used object with such method
// must be given as template param effectively replacing need for (pure) virtual method.

// SHENANIGAN MSVC < C++20 is ok with static cast to class with virtual method, but C++20
// (correctly) requires the absence to choose the correct method.

// SHENANIGAN: C++20 uses move to do in-place construction on push_back, if possible,
// in contrast to C++11 emplace()
// Hence, C++20 may choose incorrect function due to
// eliding copies, when given
// fnname(Ty*& var) and fnname(Ty*&& var)
// instead of correct
// fnname(Ty* const& var) and fnname(Ty* && var)
// and inside having to use push_back of the var.

// Tradeoff
// writing binary data to stream only possible via ostream::write() or ostream::put()

// SHENANIGAN implicit type conversion priority
// - char16_t may be used as const char *
//   even if another constructor is available and would match
// => logic something along
//   1. c and literal types
//   2. explicit matching types
//   3. template types before C++20 lazy (what fits for ex. type) after
//      eager (all must fit for ex. type)
//   4. implicit coercion types (ambiguous selection)
// EXCEPT if user-provided function given (conflict or no conflict)

#if defined(HAS_CPP23)
// most of cmath with constexpr except trigonometrics, for those consider to use "gcem"
// has if constexpr
// #include <numeric>
// add_sat/sub_sat/mul_sat/div_sat/saturate_cast
// SHENANIGAN no consistent add_wrap/sub_wrap/mul_wrap/div_wrap/wraparound_cast
// Must use instead C23 ckd_mul(&res_mul, a, b))
// to stay portable.
// std::print, std::format can be used via <fmt/core.h> and fmt::print, fmt::format
#include <print> // 'std::print' can verbatimc replace 'fprintf'
void use_fmt_print();
void use_fmt_print() {
  std::print(stdout, "Hello, world!\n");
  // std::print(stdout, "%s\n", "Hello, world!"); // %s does not substitute "Hello, world!"
  std::string s1 = std::format("The answer is {}.", 42);
  std::print(stdout, "{}\n", s1);

  // clangd being showing wrong diagnostics when using c++23
  // std::vector<int32_t> v1 = {1, 2, 3};
  // std::string s2 = std::format("The other answer is {}.", v1);
  // std::print(stdout, "{}\n", s2);
  // also works for ranges and containers
  // std::print("{::*^5}", std::vector<int>{1, 2, 3});
  // std::vector<int> v2 = {1, 2, 3};
  // std::print("{}\n", v2);
}

// compilation time increasees with using ranges, so better not use it
// void printReverse(auto cont);
// void printReverse(auto cont) {
//   std::ranges::for_each(cont | std::views::reverse,
//                         [i = 0](auto const &elem) mutable { std::cout << i++ << ' ' << elem << '\n'; });
// }

// needs clang 20
// #include <experimental/scope>
// void use_scope_exit();
// void use_scope_exit() {
//   void *pMem1 = malloc(100);
//   memcpy(pMem1, "abcdef", 5);
//   auto guard = std::experimental::scope_exit{[&] { free(pMem1); }};
// }

void use_string_view();
void use_string_view() {
  auto const *str_lit = "The answer is: 42";
  std::string_view str_view{str_lit};
  std::print(stdout, "{}\n", str_view);

  std::string cstr1 = "hello world!";
  std::string_view strview1 = std::string_view(cstr1).substr(6, 5);
  std::cout << strview1;
  std::cout << "\n";

  char arr[] = "Hello";
  static_assert(std::size(arr) == 6);
  std::string_view str_view2(std::begin(arr), std::end(arr));
  std::cout << str_view2 << " -- length: " << str_view2.length() << "\n";

  std::string_view str_view3(arr);
  std::cout << str_view3 << " -- length: " << str_view3.length() << "\n";

  // SHENANIGAN: allocation needed with std::string
  // std::string cstr2 = "hello world!";
  // good: clangd complains with -Wdangling-gsl
  //                        ~~~~v~~~~~~~~~~~~~~
  // std::string_view view2(cstr2.substr(6, 5));
}

//====CPP23string_ops
//* C++ metaprogramming feels like a Rube-Goldberg machine to do meaningful work
constexpr std::string make_string(std::string_view str_view, int32_t const rep) {
  std::string res;
  for (int32_t i = 0; i < rep; i += 1) {
    res += str_view;
  }
  return res;
}

struct oversized_array {
  std::array<char, static_cast<std::size_t>(10 * 1024 * 1024)> data{};
  std::size_t size;
};

consteval auto to_oversizes_array(std::string const &str) {
  oversized_array res;
  std::copy(str.begin(), str.end(), res.data.begin());
  res.size = str.size();
  return res;
}

consteval auto to_correct_sized_array(auto callable) {
  constexpr auto oversized = to_oversizes_array(callable());
  std::array<char, oversized.size> res;
  std::copy(oversized.data.begin(), std::next(oversized.data.begin(), oversized.size), res.begin());
  return res;
}

template<auto Data> consteval auto const &make_static() { return Data; }

consteval auto to_string_view(auto callable) -> std::string_view {
  constexpr auto &static_data = make_static<to_correct_sized_array(callable)>();
  return std::string_view(static_data.begin(), static_data.size());
}

void use_to_string_view();
void use_to_string_view() {
  constexpr std::string_view sv1{"Hello, world!"};
  std::print("{}", sv1);
}

// idea comptime creation of std::string does not work
// constexpr std::string s1 = make_string("Hello World ", 3);
// std::print("{}", s1);
// fprintf(stdout, "%zu: %s\n", s1.size(), s1.c_str());

// constexpr auto const make_data = []() { return make_string("Hello World,", 3); };
// constexpr static auto str_view = to_string_view(make_data);
// (void)str_view;
// std::print("{}", s1);
// fprintf(stdout, "%d: %s\n", str_view.size(), str_view.c_str());
// void use_ckd_mul();
// void use_ckd_mul() {
//   add_sat();
// }

// mingw64 has no <stacktrace> yet
// #include <stacktrace>
// void use_stacktrace();
// void use_stacktrace() {
//   std::stacktrace stacktr = std::stacktrace::current();
//   fprintf(stdout, "%s\n", std::to_string(stacktr).c_str());
// }

#include <optional>
std::optional<std::string> check_empty(bool is_empty) {
  if (is_empty) {
    return "nonempty";
  }
  return {};
}
// std::nullopt can be used to create any (empty) std::optional
auto deriveOptionalReturnType(bool is_empty) {
  return is_empty ? std::optional<std::string>{"nonempty"} : std::nullopt;
}
void use_optional();
void use_optional() {
  // optional<T&> uses nullptr representation for the empty optional since C++26
  std::cout << "create(false) returned " << check_empty(false).value_or("empty") << '\n';
  // optional-returning factory functions are usable as conditions of while and if
  if (auto str = deriveOptionalReturnType(true)) {
    fprintf(stdout, "%s%s\n", "create2(true) returned ", str->c_str());
  }
  auto opt_str = check_empty(true);
  if (opt_str.has_value()) {
    (void)opt_str.value();
  }
  // best to use optional in combination with std::optional<T&> and T&
  // and not use T* to ensure T* can or can not be nullptr
}

// SHENANIGAN function chaining makes code unreadable
void use_function_chaining();
void use_function_chaining() {
  // idea https://www.cppstories.com/2023/monadic-optional-ops-cpp23/
}

// https://johnfarrier.com/the-definitive-guide-to-std-expected-in-c/
// idea
// #include <expected> // std::expected
constexpr std::expected<int32_t, std::errc> check_not_max(int32_t number) {
  if (number == std::numeric_limits<int32_t>::max()) {
    return std::unexpected{std::errc::invalid_argument};
  }
  return number;
}

void use_expected();
void use_expected() {
  // auto [val, ec] = check_not_max(std::numeric_limits<int32_t>::max());
  auto res = check_not_max(std::numeric_limits<int32_t>::max());
  if (res.has_value()) {
    std::cout << "is not max:" << res.value() << "\n";
  } else {
    std::cout << "is max:\n";
    // enum class to string conversion needs c++26
  }
  static_assert(!check_not_max(std::numeric_limits<int32_t>::max()).has_value(), "");
  static_assert(check_not_max(std::numeric_limits<int32_t>::max() - 1).has_value(), "");
  static_assert(check_not_max(std::numeric_limits<int32_t>::min()).has_value(), "");
  static_assert(check_not_max(std::numeric_limits<int32_t>::min() + 1).has_value(), "");
}

// https://learnmoderncpp.com/2024/01/30/exploring-c23s-flat_map/
// purpose: omit conversion to std::vector<std::pair<K,V>> / two std::vector
// related: std::flat_multimap and std::flat_multiset

// flat_map
// * elements stored contiguously in memory instead of linked by ptrs
// * container keeps elements in sorted order
// + cache locality
// + memory efficiency
// + predictable perf
// - slow insertion and deletion O(N) instead of std::map O(log N)
// - iterator,reference invalidation by insertion,deletion
// - costly relocations, when out of capacity
// => small to medium size, where O(N) insertion,deletion ok and/or rare modification
// => read-heavy workloads and/or memory footprint concern
// There is no std::flat_unsorted_map!
void use_flat_map();
void use_flat_map() {
  std::flat_map<std::string, int> config_settings;

  // Initial population (can be done efficiently from sorted data)
  config_settings.insert({"max_retries", 5});
  config_settings.insert({"timeout_ms", 2000});
  config_settings.insert({"log_level", 3});
  config_settings.insert({"buffer_size", 1024});

  // Frequent lookups (benefits from cache locality)
  auto start = std::chrono::high_resolution_clock::now();
  for (int i = 0; i < 100000; ++i) {
    int volatile val = config_settings.at("timeout_ms"); // volatile to prevent optimization
    (void)val;
  }
  auto end = std::chrono::high_resolution_clock::now();
  std::chrono::duration<double, std::milli> duration = end - start;
  std::print("flat_map lookup duration: {} ms\n", duration.count());
}

// flat_set
// * block stored contiguously in memory instead of linked by ptrs
// * container keeps elements in sorted order
// + cache locality
// + memory efficiency
// + predictable perf
// - slow insertion and deletion O(N) instead of std::map O(log N)
// - iterator,reference invalidation by insertion,deletion
// - costly relocations, when out of capacity
// => small to medium size, where O(N) insertion,deletion ok and/or rare modification
// => read-heavy workloads and/or memory footprint concern
// There is no std::flat_unsorted_map!
void use_flat_set();
void use_flat_set() {
  std::flat_set<int> allowed_user_ids;

  // Initial population
  allowed_user_ids.insert(101);
  allowed_user_ids.insert(205);
  allowed_user_ids.insert(312);
  allowed_user_ids.insert(400);

  // Frequent checks for existence
  auto start = std::chrono::high_resolution_clock::now();
  for (int i = 0; i < 100000; ++i) {
    bool volatile val = allowed_user_ids.contains(205); // volatile to prevent optimization
    (void)val;
  }
  auto end = std::chrono::high_resolution_clock::now();
  std::chrono::duration<double, std::milli> duration = end - start;
  std::print("flat_set lookup duration: {} ms\n", duration.count());
}

// Upstream clang libc++ has no <spanstream>, <syncstream>,
// <stdfloat> and misses <ranges>, std::locale improvements.
// Basically spanstream, syncstream and std::locale are garbage, so dont use that stuff.
// Unfortunately C++23 has no allocator-free, non-throwing replacements.

// UNSOLVED
// https://yongweiwu.wordpress.com/2022/06/19/compile-time-strings/
// idea test this
// https://stackoverflow.com/questions/15858141/conveniently-declaring-compile-time-strings-in-c
// https://yongweiwu.wordpress.com/2024/10/11/cxx-compile-time-programming/
// https://adroit-things.com/programming/c-cpp/constructing-compile-time-string-objects/

// SHENANIGAN Looks like C++ wants to only create objects at comptime and make
// object properties usable thereafter, but never fill runtime-known data
// structures at comptime.
// Therefore, one has to template or consteval construct objects with such data.

// So the only very neat thing left is to static_assert constexpr fns to
// force comptime evaluation.

// void comptime_create_string_literal();
// void comptime_create_string_literal(){}

// You can't use std::string_view, you must stick to string literals that expose
// their size in the type. Have your method take in const char(&str)[Size] as
// parameters, declare a basic structure containing a char array of
// Size1 + Size2 - 1 elements and copy both strings into the array. Afterwards
// declare a comparison operator between the structure and a string_view and
// that's it, you can concatenate string literals at compile time.

// struct StringComposer {
// public:
//   StringComposer() {}
//
// private:
// };
//
// consteval std::string concatStrLiterals(char buf[], char const str1[], char const str2[]) {
//   // (void)str1;
//   // (void)str2;
//   return std::string(str1) + std::string(str2);
// }
//
// void use_concatStrLiterals();
// void use_concatStrLiterals() {
//   char buf[100];
//   constexpr char strlit1[] = "abc";
//   constexpr char strlit2[] = "def";
//   std::string concat = concatStrLiterals(buf, strlit1, strlit2);
// }

#endif // defined(HAS_CPP23)

#if defined(HAS_CPP26)
//====keywords as of C++26
// alignas alignof and and_eq asm
// atomic_cancel atomic_commit atomic_noexcept auto bitand
// bitor bool break case catch
// char char8_t char16_t char32_t class
// compl concept const consteval constexpr
// constinit const_cast continue co_await co_return
// co_yield
//
// decltype default delete do double
// dynamic_cast else enum explicit export
// extern false float for friend
// goto if inline int long
// mutable namespace new noexcept not
// not_eq nullptr operator or or_eq
// private protected public
//
// reflexpr register reinterpret_cast requires return
// short signed sizeof static static_assert
// static_cast struct switch synchronized template
// this thread_local throw true try
// typedef typeid typename union unsigned
// using virtual void volatile wchar_t
// while xor xor_eq
// * identifiers with special meaning
// final override transaction_safe transaction_safe_dynamic import
// module
// * macro keywords
// if elif else endif ifdef (better: #if defined(..))
// ifndef (better: #if !defined(..)) elifdef elifndef define undef
// include [NO_EMBED] line error warning pragma
// defined __has_include [NO__has_embed] [NO__HAS_c_attribute] __has_cpp_attribute
// export import module
// * tokens outside of preprocessor
// _Pragma
// * extensions conditionally supported??
// asm fortran
// => 31 + 33 + 33 + 6 + (15+3+3) + 3 = 127

// way too sloppy code.
// #include <inplace_vector>
// template<typename T> inline constexpr int process_data_impl(T &&data) noexcept {
//   (void)data;
//   std::inplace_vector<char, 128> memory_buffer;
//   auto [out_ptr, needed_size] = std::format_to_n(memory_buffer.data(), memory_buffer.capacity(),
//                                                  "Tag Dispatching: {} | Mode: {}", 42, "Production");
//   if (needed_size > memory_buffer.capacity()) {
//     return 1;
//   }
//   memory_buffer.resize(needed_size);
//   std::string_view result(memory_buffer.data(), memory_buffer.size());
//   std::println("[Tag Dispatch] Fast execution on: {}", result);
//   return 0;
// }

// C++26 enum_to_string and string_to_enum
template<typename E>
requires std::is_enum_v<E> constexpr std::string enum_to_string(E value) {
  template for (constexpr auto e : std::meta::enumerators_of(^E)) {
    if (value == [:e:]) {
      return std::string(std::meta::name_of(e));
    }
  }
  return "<unnamed>";
}
template<typename E>
requires std::is_enum_v<E> constexpr std::optional<E> string_to_enum(std::string_view name) {
  template for (constexpr auto e : std::meta::enumerators_of(^E)) {
    if (name == std::meta::name_of(e)) {
      return [:e:];
    }
  }
  return std::nullopt;
}
enum Color { red, green, blue };
static_assert(enum_to_string(Color::red) == "red");
static_assert(enum_to_string(Color(42)) == "<unnamed>");

// idea reflexpr https://en.cppreference.com/w/cpp/keyword/reflexpr
// idea struct of array https://brevzin.github.io/c++/2025/05/02/soa/

// SHENANIGAN iostream bad, successor https://github.com/ned14/llfio
// * use std::print for formatting
// * https://www.reddit.com/r/cpp/comments/g187t6/current_iostream_status_in_c/

// SHENANIGAN not possible to test if a type meets the Container named type requirement
// * there are neither plans nor willingness to change that
// * boils down to resolving circular dependency on type resolving and arcane implementation details

void use_reflection() {
  // idea reflection blog post c++ channel
  // hackernews roasting
}

#endif // defined(HAS_CPP26)

constexpr void appendBlabla(std::string &str) { str.append("blabla"); }

// constexpr function never produces a constant expression [clang-diagnostic-invalid-constexpr]
// constexpr auto sum(std::vector<int> const &v) {
//   int ret = 0;
//   // SHENANIGAN clangd version 18.1.8
//   //non-constexpr function 'operator!=<const int *, std::vector<int>>' cannot be used in a constant expression
//   //          v
//   for (auto i : v) {
//     ret += i;
//   }
//   return ret;
// }

// crash handling for any signal
//   register std::at_quick_exit handler
//   handler: save state, possibly to new file, flush output
//   register sigabrt handler
//   in sigabrt handler: call std::quick_exit
//   maybe also have terminate handler call quick_exit()

// general
// this-> for member access

// https://johnfarrier.com/modern-cpp-firmware-part-02-choosing-cpp20/
// why c++20
// Concepts: compile-time interface contracts, great for hardware abstractions without vtables.
// Improved constexpr and constinit: push validation and initialization to compile time.
// std::span: safer buffer interfaces that still compile to pointer plus size.
// * prefer .at() unless in hot path
// std::array: fixed-capacity containers that make “no allocation” practical.
// Designated initializers: make large tables readable and reviewable.
// [[nodiscard]]: a simple way to make “check the return value” enforceable.
// std::chrono: type-safe time units, fewer “was that milliseconds or ticks” bugs.

// Target builds: exceptions off, RTTI off, warnings are errors.
//   -fno-exceptions, f-no-rtti
// Hot path: no allocation, no virtual dispatch, no std::function.
// Buffers: own with std::array, pass with std::span.
// Error handling: explicit returns with [[nodiscard]].
// Code clarity: this-> for member access, consistent naming for failure and boolean queries.
// CI: a job that fails when any of the above rules are violated.

// A typical deterministic firmware policy that pairs well with choosing C++20
// Disable exceptions and RTTI in target builds.
// Ban dynamic allocation in hot paths (often ban it entirely in target code).
// Ban iostreams and locale-heavy formatting on target.
// Avoid std::function and type-erasure in hot paths.
// Avoid coroutines and modules on target (toolchain maturity and determinism story).

// why c++23
// std::expected for explicit errors without exceptions
// stronger constexpr
// [[assume]] and branch predictions, see ./templates/dod.cpp
// std::mdspan to reduce indexing bugs of multi-dimensional buffers

} // namespace

int main() {
  try {
    // sane output encoding, use additional flag /utf-8
#if defined(_WIN32)
    SetConsoleOutputCP(CP_UTF8); // consoleapi2.h, winnls.h
#endif                           // defined(_WIN32)

#if defined(HAS_CPP23)
    // res1 is allowed to have exit-time destructors for global objects
    static constexpr std::string res1 = []() {
      std::string str = "Hello world!";
      appendBlabla(str);
      return str.substr(0, 5);
    }();
    // res += "noworld!"; does not work
    std::print("{}\n", res1);

    // static means here only "globally initialized", see -Wexit-time-destructors
    // std::string can not be trivially comptime-constructed
    // static constinit std::string res2 = []() {
    //   std::string str = "Hello world!";
    //   as_constant_orig(appendBlabla(str));
    //   return str.substr(0, 5);
    // }();
    // res += "noworld!"; does not work
    // std::print("{}\n", res2);

    // static constexpr auto val_sum = sum({5, 7, 9});
    // std::print("{}\n", val_sum);

    constexpr std::string_view sv1{"Hello, world!"};
    std::print("{}\n", sv1);                                                 // C+23
    size_t written = fwrite(sv1.data(), sizeof(char), sv1.length(), stdout); // C++17 1.
    assert(written == sv1.length());
    written = fwrite("\n", sizeof(char), 1, stdout);
    assert(written == 1);
    static_assert(sv1.length() < std::numeric_limits<int>::max());         // slower C++17 2.
    fprintf(stdout, "%.*s\n", static_cast<int>(sv1.length()), sv1.data()); // 2.

    // SHENANIGAN:
    char const *cstr_lit = "Hello, world!";
    std::print("{}\n", cstr_lit);

    use_string_view();
#endif // defined(HAS_CPP23)
  } catch (const std::exception &e) {
    std::fprintf(stderr, "Error: %s\n", e.what());
    return 1;
  } catch (...) {
    std::fprintf(stderr, "Unknown error\n");
    return 1;
  }
  return 0;
}
#pragma clang diagnostic pop // Wunused
