// Tested with
// zig test ./templates/common.zig
const std = @import("std");
const builtin = @import("builtin");
const testing = std.testing;
const process = std.process;

//=tools_common_vs_special
//=tools_zig-specific
//=tools_windows
//=dod
//=cpu_bound_workloads
//=io_bound_workloads

//=cmds
//=packages
//=formatting
//=keywords
//=builtins
//=std_module

// Exclusive Options for handling resource R
// 1. Either R is acquired and released in main
// 2. main allocates N instances of R, the rest of the code explicitly juggles this finite pool of N.
// This juggling typically doesn't involve memory managing at all, as, at this level of precision, so you only code the happy path
// 3. some sort of arena, where a bunch of resources have a single owner, users dont bother cleaning
// up their resources, and instead the owner does it once at the end

//=tools_common_vs_special
// kcov [obsolete] - https://github.com/liyu1981/kcov
// tracy - https://github.com/wolfpld/tracy
// cova(cli args) - https://github.com/00JCIV00/cova
// rizin(reverse engineering) - https://github.com/rizinorg/rizin
// orbit(tracing no annotation) - https://github.com/google/orbit
// rigorous perf - https://github.com/ccurtsinger/stabilizer
// libtree(ldd as tree) - https://github.com/haampie/libtree
// typos-cli - https://github.com/crate-ci/typos
// headless browser - https://github.com/lightpanda-io/browser
// composable finite state machines - https://github.com/sdzx-1/polystate
// xit (simple database git with excellent goodies) - https://github.com/radarroark/xit
// High-Performance Recursive Language Model Framework https://github.com/Open-Model-Initiative/Omni-RLM
// read/write memory from running process and grab basic network information on linux https://codeberg.org/jmatth11/plunder
// fetch and (cross-)compile msvc tools - https://github.com/marler8997/msvcup
// chat application - https://codeberg.org/awebo-chat/awebo
// tool and library for generating minimal ELF shared-object stub files - https://codeberg.org/typedlambda/stubborn-elf
// * stub file is few hundred bytes, contains symbol names, types, sizes extracted from real lib, but no code.
// * linker treats it same as real lib at link time
// * missing: process to fetch or commit header files
// * can use .ifs for source control to create stub .so at build time or directly stub .so
//   ELF: .so used for 1 soname for DT_NEEDED, 2 defined symbols ("undefined reference" link errors),
//   3 symbol types (STT_* values) to know whether to emit PLT entries
//   - can probably just emit PLT entries if/when PLT32 reloaction or on canonical PLT entry PC32 relocation)
// fetch and (cross-)compile msvc tools - https://github.com/marler8997/msvcup
// chat application - https://codeberg.org/awebo-chat/awebo
// Low-overhead native hooking and instrumentation - https://github.com/hookforge
// causal profiler inspired by coz - https://github.com/GiuseppeCesarano/pside
// Issue tracking stored in git, as a Zig library and a drop-in git-issue command. https://github.com/EuroZig/git-native-issuez

//=tools_zig-specific
// dependency as dot file - https://codeberg.org/Der_Teufel/depz
// dependency visual - https://github.com/haze/zigbo
// borrow checker/aliasing checking prototype - https://github.com/ityonemo/clr
// * planned thread-local abstract interpretation, no concept for thread-sync (or process sync)
// ebpf based runtime checks - https://github.com/Sobeston/lifetime-debugger
// Unicode text processing-  https://codeberg.org/atman/zg
// Zig to Nix converter - https://github.com/Cloudef/zig2nix
// Nix parser https://clevor.neocities.org/narser/
// excellent hard realtime allocator - https://github.com/Justus2308/zuballoc
// luajit zig bindings https://github.com/sackosoft/zig-luajit
// type-1 hypervisor in zig https://hv.smallkirby.com/en
// simple file (tree) encryption https://github.com/jedisct1/turbocrypt
// Static + Dynamic analysis tool for Zig projects https://bitbucket.org/rhyoslabs/ephor.git
// Tripwire https://mitchellh.com/writing/tripwire
// * https://github.com/ghostty-org/ghostty/blob/main/src/tripwire.zig
// ZON processor https://codeberg.org/tensorush/zq
// Problem solving for engineering roles (zig leetcode) - https://codeberg.org/saurabh/zigling
// Persistent data structures (for undo/redo) https://github.com/bneb/zimple

// https://github.com/david-vanderson/dvui
// https://codeberg.org/ssmid/zeppelin
// https://github.com/vancluever/z2d
// https://github.com/srmadrid/zml
// https://zsf.zulipchat.com/

// Patterns
// https://nesbitt.io/2025/12/24/package-managers-keep-using-git-as-a-database.html

//=tools_windows
// raddebugger - https://github.com/EpicGames/raddebugger
// windbg - http://windbg.info/doc/1-common-cmds.html
// system analysis tool - https://github.com/winsiderss/systeminformer
// dll dependencies - https://github.com/lucasg/Dependencies
// dumpbin - Developer Command Prompt for VS2015
// ntrace - https://github.com/rogerorr/NtTrace

// common libs
// allocator
// * powerful and simple https://github.com/joadnacer/jdz_allocator
// * decent simple and usable in C https://github.com/mjansson/rpmalloc
// * more complex https://github.com/microsoft/mimalloc
// linker
// * https://gamesbymason.com/blog/2025/statically-linking-pipewire/
//   replacing dynamic linkage with static https://github.com/allyourcodebase/pipewire
// * virtual memory allocator design https://tkammer.de/zisp/notes/260817-release.html

//=dod
// * DOD means cache-effective computing techniques
// * how to compress and operate on compressed data and when not
// * memory-bound code (most code execution-bound) aka CPU-bound workloads.
// - CppCon 2014: Mike Acton "Data-Oriented Design and C++"
// - Andrew Kelley: A Practical Guide to Applying Data Oriented Design (DoD)
// - Data-Oriented Design Revisited: Type Safety in the Zig Compiler
// - Programming without pointers
// - idea once done: dod based type reification examples
// - idea once done: build system explanation (comptime type safe dod)

//=cpu_bound_workloads
// * parallel processing, multi-threading, SIMD
// * efficient algos and data structures
// * offload to hardware (GPU etc)
// * optimize loops and repititive tasks
// * vertical scaling can be effective and/or parallelization across machines

//=io_bound_workloads
// * async I/O, caching, batching, connection pooling, minimize network latency, etc
// * horizontal scaling can be effective
// * domains: networking, databases, HFT
// * latency vs throughput vs bandwidth vs memory usage optimizations
// based on schedule of execution and io
//   - C++ design patterns for low-latency applications including high-frequency trading

// typesafe version of (u16*)codepoint with codepoint type u8*
// codepoint created from Utf8View which is [_]u8
// const char = std.mem.bytesAsValue(u16, codepoint[0..2]); // U+0080...U+07FF
// const char2 = @bitCast(u16, arr[idx..][0..2].*);

// String shorthand conversions => &. and &[_][]const u8
// builder.pathJoin(&[_][]const u8 { "foo", "bar", "baz"})
// builder.pathJoin(&.{ "foo", "bar", "baz"})

// Crosscompiling: templates/crosscompiling_zig.sh
// decentish intro: https://pedropark99.github.io/zig-book/
// regex https://github.com/mnemnion/mvzr
// network perf https://www.openmymind.net/

// excellent VM memory handling
// https://github.com/Syndica/sig/blob/79ea0a9f9b4bfb77b5c021b426819ee272a3b85f/src/vm/memory.zig#L25

test "beware_endianness" {
    // const content_len: [4]u8 = .{ 0, 0, 0, 4 }; // wrong for little endian 4
    // const content = "\x00\x00\x00\x04"; // also wrong
    const content_len: [4]u8 = .{ 4, 0, 0, 0 }; // correct little endian 4
    const ptr_content_len = std.mem.bytesAsValue(u32, content_len[0..content_len.len]);
    try std.testing.expectEqual(ptr_content_len.*, @as(u32, 4));
}

test "testing.allocator" {
    // usage like std.heap.GeneralPurposeAllocator, but without gpa.deinit()
    // because thats automatic on test block end
    const ally = std.testing.allocator;
    const mem = try ally.alloc(u8, 20);
    defer ally.free(mem);
}

const TypeTag = enum {
    ok,
    not_ok,
};
const OkType = union(TypeTag) {
    ok: u8,
    not_ok: void,
};

test "switch on tagged union" {
    const c = OkType{ .ok = 42 };
    try std.testing.expectEqual(@as(TypeTag, c), TypeTag.ok);
    try std.testing.expectEqual(std.meta.activeTag(c), TypeTag.ok);

    switch (c) {
        .ok => |value| try std.testing.expectEqual(value, 42),
        .not_ok => unreachable,
    }
}

const factorial_lookup_table = createFactorialLookupTable(u128, 25);
pub fn createFactorialLookupTable(comptime Int: type, comptime num_terms: comptime_int) [num_terms]Int {
    if (@typeInfo(Int) != .Int) {
        @compileError("Data type of terms must be of an integer type. Got '" ++ @typeName(Int) ++ "'.");
    }
    var table: [num_terms]Int = undefined;
    table[0] = 1;
    for (table[1..], 0..) |*entry, i| {
        entry.* = std.math.mul(Int, table[i], i + 1) catch {
            @compileError("Int type too small for the number of factorial terms specified.");
        };
    }
    return table;
}
// usage: std.debug.print("{any}\n", .{factorial_lookup_table});

fn CreateStructType(comptime T: type) type {
    if (@sizeOf(T) == 64) {
        return struct {
            t1: T,
        };
    } else {
        return struct {
            t1: T,
            t2: T,
        };
    }
}

pub fn main(init: process.Init.Minimal) !void {
    var path_buffer: [1000]u8 = undefined;
    var n_pbuf: u64 = 0; // next free position
    var arena_instance = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena_instance.deinit();
    const arena = arena_instance.allocator();
    const args = try init.args.toSlice(arena);
    defer arena.free(args);
    for (args) |arg| {
        std.debug.print("{s}\n", .{arg});
    }
    std.mem.copyForwards(u8, path_buffer[n_pbuf..], args[1]);
    n_pbuf += args[1].len;

    // alternative:
    var it = try std.process.Args.iterateAllocator(init.args, arena);
    defer it.deinit(); // no-op unless WASI or Windows
    _ = it.next(); // ignore binary name
    const str_ip = it.next().?;
    const str_port = it.next().?;
    try std.testing.expect(!it.skip());
    _ = str_ip;
    _ = str_port;
}

fn maxAsciiDigits(comptime UT: type) u64 {
    return std.fmt.count("{d}", .{std.math.maxInt(UT)});
}
// ie for struct CtrlMsg with field testnr we can get the type with:
//const maxsize_testnr: u64 = maxAsciiDigits(std.meta.fieldInfo(CtrlMsg, .testnr).field_type);

fn masking() !void {
    var sigabrtmask = std.bit_set.ArrayBitSet(u32, @typeInfo(std.os.sigset_t).Array.len);
    comptime sigabrtmask.initEmpty();
    comptime sigabrtmask.set(std.os.SIG.ABRT);
    std.os.sigprocmask(std.os.SIG.UNBLOCK, &sigabrtmask, null);
}

//const unidirect = std.meta.activeTag(extra.parent) != std.meta.activeTag(extra.child);

fn arraybitset() void {
    comptime var sigabrtmask_bitset = std.bit_set.ArrayBitSet(u32, @typeInfo(std.os.sigset_t).Array.len).initEmpty();
    var sigabrtmask: std.os.system.sigset_t = undefined;
    comptime sigabrtmask_bitset.set(std.os.SIG.ABRT);
    inline for (sigabrtmask_bitset.masks, 0..) |mask, i|
        sigabrtmask[i] = mask;
    std.os.sigprocmask(std.os.SIG.UNBLOCK, &sigabrtmask, null);
}

// std.sort.sort(TokenRange, skiplist.items, {}, sortTokenRange);
//pub fn sortTokenRange(context: void, a: TokenRange, b: TokenRange) bool {
//    _ = context;
//    return a.start < b.start;
//}

// using artefact without installing
pub fn buildCommon(b: *std.build.Builder) void {
    const mode = b.standardReleaseOptions();
    const child = b.addExecutable("child", "child.zig");
    child.setBuildMode(mode);
    const main_exec = b.addExecutable("main", "main.zig");
    main_exec.setBuildMode(mode);
    const run = main_exec.run();
    // addArtifactArg
    run.addArtifactArg(child);
    const test_step = b.step("test", "Test it");
    test_step.dependOn(&run.step);
}

// combine file paths into buffer
fn usageCombinePaths() !void {
    var path_buffer: [1000]u8 = undefined;
    const input1 = "/tmp";
    const number: usize = 15;
    const input2 = "file.zig";
    _ = try std.fmt.bufPrint(&path_buffer, "{s}{d}{s}", .{ input1, number, input2 });
}

// sort items with context
const TokenRange = struct {
    start: usize,
};
pub fn sortTokenRange(context: *std.ArrayList(TokenRange), a: usize, b: usize) bool {
    return context.items[a].start < context.items[b].start;
}
fn usageSortContext() void {
    var general_purpose_allocator = std.heap.GeneralPurposeAllocator(.{}){};
    defer std.debug.assert(!general_purpose_allocator.deinit());
    const gpa = general_purpose_allocator.allocator();

    var skiplist = std.ArrayList(TokenRange).initCapacity(gpa, 1);
    defer skiplist.deinit();
    var skipl_index = try std.ArrayList(usize).initCapacity(gpa, 1);
    defer skipl_index.deinit();
    std.sort.sort(usize, skipl_index.items, &skiplist, sortTokenRange);
}

fn usageFBA() void {
    var cmdline_buffer: [4096]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&cmdline_buffer);
    const args = std.process.argsAlloc(fba.allocator()) catch
        @panic("unable to parse command line args");
    _ = args;
}

// explicit error set
fn somefunction() error{ErrName}!void {}

const reserved_size = 4 * std.mem.page_size;
var testblock_buffer: [reserved_size]u8 = undefined;
var fixedbuf_decl = std.heap.FixedBufferAllocator.init(&testblock_buffer);
const testblock_alloc = fixedbuf_decl.allocator();

const Cli = struct {
    test_runner_exe_path: []u8,
};

fn processArgs(static_alloc: std.mem.Allocator) Cli {
    const args = std.process.argsAlloc(static_alloc) catch {
        @panic("Too many bytes passed over the CLI to Test Runner/Control.");
    };
    return .{
        .test_runner_exe_path = args[0],
    };
}

fn debugCwd(alloc: std.mem.Allocator) void {
    const cwdstr = std.process.getCwdAlloc(alloc) catch unreachable;
    defer alloc.free(cwdstr);
    std.log.debug("cwd: '{s}'", .{cwdstr});
}

// conditional emitting of global symbol
const VarT = if (!builtin.is_test) u32 else void;
threadlocal var v1: VarT = if (!builtin.is_test) 0 else void;

//=cmds
// in build.zig use -D (as described in zig build -h)
// Typical flags: -fwasmtime -fqemu -freference-trace -lc -Dtarget=x86_64-windows-gnu
// zig build test-standalone -Dtest-filter=childprocess_extrapipe --zig-lib-dir lib
// zig build test-std -Dtest-filter="getDefaultPageSize smoke test" -fqemu --zig-lib-dir lib
// Otherwise for libstd tests, use
// zig test lib/std/fmt.zig --zig-lib-dir lib --main-pkg-path lib/std
// zig test C:\cygwin64\home\kcbanner\kit\zig\lib\std\std.zig -target x86_64-windows-gnu -mcpu x86_64 -I C:\cygwin64\home\kcbanner\kit\zig\test --zig-lib-dir C:\cygwin64\home\kcbanner\kit\zig\lib --test-filter "DWARF expressions"
// zig test .\lib\std\std.zig -target x86_64-windows-gnu -mcpu x86_64 -I .\test --zig-lib-dir .\lib --test-filter "DWARF expressions"
// zig test ./lib/std/std.zig -target x86_64-windows-gnu -mcpu x86_64 -I ./test --zig-lib-dir ./lib --test-filter "DWARF expressions"
// zig test ./lib/std/std.zig  -I ./test --zig-lib-dir ./lib --test-filter "getPageSize smoke test"
// zig test lib/std/std.zig --zig-lib-dir lib --main-pkg-path lib/std --test-filter "your test name"
// zig test lib/std/std.zig --test-filter "your test name"
// Run tests within valgrind via:
// zig test valgrind.zig -lc --test-cmd valgrind --test-cmd '-s' --test-cmd-bin
// Run tests within qemu:
// zig test qemu.zig -target aarch64-linux-none --test-cmd qemu-aarch64 --test-cmd-bin
// Run tests within qemu + debugger:
// zig test lib/compiler_rt/udivmoddi4_test.zig -target arm-linux --test-cmd qemu-arm --test-cmd -g --test-cmd 4242 --test-cmd-bin
// time zig test lib/std/std.zig -fno-lld -fno-llvm --zig-lib-dir lib --test-filter "tls client and server handshake"
// time zig test lib/std/std.zig -fno-lld -fno-llvm --zig-lib-dir lib --test-filter "tls client and server handshake" --test-cmd 'gdb' --test-cmd-bin
// macos workaround docker run -it --rm -v "$(pwd)":/work zig-riscv zig build -Dtarget=riscv32-linux -fqemu test
// zig build --build-file test/behavior/x86_64/build.zig --cache-dir .zig-cache --summary all
// Testing with wasm+wasmtime:
// WASMTIME_BACKTRACE_DETAILS=1 ./deb/bin/zig test ./lib/std/std.zig -target wasm32-wasi -I ./test --zig-lib-dir lib/  --test-cmd wasmtime --test-cmd --dir=. --test-cmd-bin
// zig cache-cat .zig-cache/h/*

// SHENANIGAN Bootstrapping and checking methods is very time consuming
// -DCMAKE_C_LINKER_DEPFILE_SUPPORTED=false
// -DCMAKE_CXX_LINKER_DEPFILE_SUPPORTED=false
// cmake .. -G "Ninja" -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out-win/host/" -DCMAKE_BUILD_TYPE=Release -DZIG_STATIC=ON -DZIG_STATIC_ZSTD=OFF -DZIG_TARGET_TRIPLE="x86_64-windows"
// cmake .. -G "Ninja" -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out-win/host/" -DCMAKE_BUILD_TYPE=Release -DZIG_STATIC=ON -DZIG_STATIC_ZSTD=OFF -DZIG_TARGET_TRIPLE="x86_64-windows" -DZIG_TARGET_MCPU=baseline
// cmake .. -G "Ninja" -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out-win/host/" -DCMAKE_BUILD_TYPE=Release -DZIG_STATIC=ON -DZIG_STATIC_ZSTD=OFF -DZIG_TARGET_TRIPLE="x86_64-windows-gnu"
// cmake .. -G "Ninja" -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out-win/host/" -DCMAKE_BUILD_TYPE=Release -DZIG_STATIC=ON -DZIG_STATIC_ZSTD=OFF -DZIG_TARGET_TRIPLE="x86_64-windows-gnu" -DZIG_TARGET_MCPU=baseline
// cmake .. -G "Ninja" -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out-win/host/" -DCMAKE_BUILD_TYPE=Release -DZIG_STATIC=ON -DZIG_STATIC_ZSTD=OFF -DZIG_TARGET_TRIPLE="x86_64-windows-msvc"
// cmake .. -G "Ninja" -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out-win/host/" -DCMAKE_BUILD_TYPE=Release -DZIG_STATIC=ON -DZIG_STATIC_ZSTD=OFF -DZIG_TARGET_TRIPLE="x86_64-windows-msvc" -DZIG_TARGET_MCPU=baseline
// cmake --build . --target install

// Common targets:
// native-native-musl
// aarch64-linux-gnu
// aarch64-linux-musl
// aarch64-linux-none
// x86_64-linux-gnu
// x86_64-linux-musl
// x86_64-linux-none
// aarch64-macos
// aarch64-macos-none
// x86_64-macos
// x86_64-macos-none
// aarch64-windows
// aarch64-windows-gnu
// aarch64-windows-none
// x86_64-windows
// x86_64-windows-gnu
// x86_64-windows-none
// wasm32-wasi

// How to get debug session in Zig from build system
// idea: configure vs build separation should allow this
// qemu-arm -g 1234 ./b.out
// gdb-multiarch ./b.out
// target remote localhost:1234
// tui reg general
// advance pmain

// WASMTIME_BACKTRACE_DETAILS=1 ./deb/bin/zig test ./lib/std/std.zig -target wasm32-wasi -I ./test --zig-lib-dir lib/  --test-cmd wasmtime --test-cmd --dir=. --test-cmd-bin
// Emit assembly or llvm ir
// zig build-exe -OReleaseSmall -femit-asm=min.s min.zig
// zig build-exe -OReleaseSmall -femit-llvm=min.ll min.zig
fn simpleCAS() !void {
    const Available = enum(u8) {
        NotStarted,
        Started,
        Finished,
    };
    var available: Available = .NotStarted;
    // type, ptr_checked, expect .NotStarted, new_value .Started
    // if expect satisfied => apply new value + return null
    //           otherwise => no value applied, return old value in available
    const state = @cmpxchgStrong(Available, &available, .NotStarted, .Started, .SeqCst, .SeqCst) orelse return null;
    switch (state) {
        .NotStarted => unreachable, // can not be .Notstarted
        .Started => std.log.debug("ok"),
        .Finished => std.log.debug("no need to start again"),
    }
}

// SHENANIGAN PERF: array assignments work with =
test "perf array assignment" {
    const x: u8 = 100;
    const a: [1_000_000]u8 = @splat(x);
    var b: [1_000_000]u8 = undefined;

    // a pile of code

    b = a; // spot the performance issue

    // a pile of code
}

// Parameter Reference Optimization was a problem
// examples from @SpexGuy's talk
// https://www.youtube.com/watch?v=dEIsJPpCZYg
// * Parameter Referene Optimization is default disabled with opt-in planned
// based on pure fn annotations.

const BigStruct = struct {
    vals: [4]u128,
};

fn total(
    b: BigStruct, // implicit: b: *const BigStruct
) u128 {
    return b.vals[0] + b.vals[1] + b.vals[2] + b.vals[3];
}

fn totalAll(structs: []const BigStruct) u128 {
    var sum: u128 = 0;
    for (structs) |*s| {
        sum += total(s.*); // implicit: total(&(s.*));
    }
    return sum;
}

// fn debug_backtrace_stacktrace() {
// {
//     std.debug.print("putting '{s}'\n", .{dylib.id.?.name});
//     std.debug.dumpCurrentStackTrace(null);
// }

// idea Discuss general value initialization from Spex talk
// const List = struct {
//     items: []T,
//     capacity: usize,
//     fn add(self: *List,
//         item: T, // implicit: item: *const T
//         ) void {
//         if (self.isFull()) {
//             self.grow();
//         }
//         self.items.len += 1;
//         slef.items[self.items.len-1] = item; // implicit: item.*
//     }
// };
// test {
//     list.add(list.items[0]); // implicit: list.add(&list.items[0]);
// }

// Parameter Reference Optimization and RLS (Result location semantics) is implicit
// are mostly solved besides of unclear SIMD semantics.
// They will be opt-in for pure functions on annotation for more aggressive
// optimization, because they can leads to surprising and potentially unwanted behavior.

// SHENANIGAN
// Test runner allows no signaling to qemu -g 4242 (debugger mode)

// NaN means 'x != x', usable via isNan

pub const SafetyLock = struct {
    pub const State = if (builtin.is_test) enum { unlocked, locked } else enum { unlocked };
    // pub const State = if (builtin.mode == .Debug or builtin.mode == .ReleaseSafe) enum { unlocked, locked } else enum { unlocked };
    state: State = .unlocked,
    // An enum with only 1 tag is a 0-bit type just like void
};

fn print_align() void {
    const some_num: u8 = 20;
    const some_num2: u8 = 120;
    std.debug.print("{d:4} ", .{some_num});
    std.debug.print("{d:4} ", .{some_num2});
}

const windows_utf16_string_literal = struct {
    const L = std.unicode.utf8ToUtf16LeStringLiteral;
};

// do not use files from absolute path
// test "append slice" {
//     var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
//     defer arena.deinit();
//     const allocator = arena.allocator();
//
//     var argv = std.ArrayList([]const u8).init(allocator);
//     defer argv.deinit();
//     try argv.append("/usr/bin/sleep");
//     try argv.appendSlice(&[_][]const u8{ "--help", "'not read anymore'" });
//
//     const res0 = std.process.run(.{
//         .allocator = allocator,
//         .argv = argv.items,
//     }) catch {
//         return error.CouldNotRunClang;
//     };
//     _ = res0;
//
//     const res1 = std.process.run(.{
//         .allocator = allocator,
//         .argv = &[_][]const u8{ "/usr/bin/sleep", "1" },
//     }) catch {
//         return error.CouldNotRunSleep;
//     };
//     _ = res1;
//
//     const res2 = std.process.run(.{
//         .allocator = allocator,
//         .argv = &[_][]const u8{ "/usr/bin/bash", "-c", "'sleep 1'" },
//     }) catch {
//         return error.CouldNotRunShellExplicit;
//     };
//     _ = res2;
// }

test "100 clients connect to server" {
    if (builtin.os.tag == .wasi) return error.SkipZigTest;
    const io = std.testing.io;
    const localhost: std.Io.net.IpAddress = try .parseIp4("127.0.0.1", 0);

    var server = try localhost.listen(io, .{});
    defer server.deinit(io);

    var client_streams: [100]std.Io.net.Stream = undefined;
    for (&client_streams, 0..) |*stream, i| {
        errdefer for (client_streams[0..i]) |s| s.close(io);
        stream.* = try server.socket.address.connect(io, .{ .mode = .stream });
    }
    defer for (client_streams) |s| s.close(io);

    var server_streams: [100]std.Io.net.Stream = undefined;
    for (&server_streams, 0..) |*stream, i| {
        errdefer for (server_streams[0..i]) |s| s.close(io);
        stream.* = try server.accept(io);
    }
    defer for (server_streams) |s| s.close(io);
}

// test "coercion to return type example" {
//     var gpa_state = std.heap.GeneralPurposeAllocator(.{ .safety = true }){};
//     defer if (gpa_state.deinit() != .ok) {
//         @panic("found memory leaks");
//     };
//     const gpa = gpa_state.allocator();
//     var child = std.process.init(&.{ "/usr/bin/sleep", "1" }, gpa);
//     child.stdin_behavior = .Close;
//     child.stdout_behavior = .Pipe;
//     child.stderr_behavior = .Pipe;
//     // child.uid = 10_000;
//     try child.spawn();
//
//     var test_error = false;
//     const stderr = std.io.getStdErr().writer();
//
//     const wait_res = child.wait() catch |err| {
//         try stderr.print("child failure with error during waiting: {};\n", .{err});
//         test_error = true;
//         // forgetting this yields in error: incompatible types
//         return error.TestError;
//     };
//     switch (wait_res) {
//         .Exited => |code| {
//             if (code != 0) {
//                 try stderr.print("child exit code: {d}; want 0\n", .{code});
//                 test_error = true;
//             }
//         },
//         else => |term| {
//             try stderr.print("child abnormal term: {}; want 0\n", .{term});
//             test_error = true;
//         },
//     }
//     return if (test_error) error.TestError else {};
// }

//=packages
// Zig Package System Usage:
// * 1. Option
//   * Add url and below hash with correct length, but incorrect content
//   * Run zig build --fetch
// * 2. Option
//   * Run zig fetch --save URL

// build.zig.zon (myapp)
//   .{
//       .name = "myapp",
//       .version = "0.1.0",
//       .dependencies = .{
//           .mylib = .{
//               .url = "https://github.com/username/mylib/archive/[tag/commit-hash].tar.gz",
//               // "[multihash - sha256-2]",
//               .hash = "12345678911234567892123456789312345678941234567895123456789612345678",
//           },
//       },
//   }
// build.zig.zon (mylib)
//   .{
//       .name = "mylib",
//       .version = "0.0.1",
//       .dependencies = .{},
//       .paths = .{
//           "LICENSE",
//           "build.zig",
//           "build.zig.zon",
//           "src/"
//       },
//   }
// build.zig (map)
//   pub fn build(b: *b.Build) void {
//       const target = b.standardTargetOptions(.{});
//       const optimize = b.standardOptimizeOption(.{});
//
//       const exe = b.addExecutable(.{
//           .name = "myapp",
//           .root_source_file = .{ .path = "src/main.zig" },
//           .optimize = optimize,
//           .target = target,
//       });
//       const mylib_dep = b.dependency("mylib", .{ .target = target, .optimize = optimize });
//       exe.root_module.addImport("testlib", mylib_dep.module("mylib"));
//   }
//
// build.zig (mylib adds public package "mylib" via build.zig)
//   pub fn build(b: *b.Build) void {
//       _ = b.addModule("mylib", .{
//           .root_source_file = .{ .path = "src/main.zig" },
//       });
//   }

// Options to install headers (untested)
//   exe.installLibraryHeaders(mylib); // <== C/C++ projects/
//   mylib.installHeader("foo.h", "foo.h"); // copy single-header file to zig-out/include (rename is optional)
//   mylib.installHeadersDirectory("include", ""); // <== copy all headers (inc. subdir) to zig-out/include
//   // or
//   mylib.installHeadersDirectoryOptions(.{
//       .source_dir = "src",
//       .install_dir = .header,
//       .install_subdir = "",
//       .exclude_extensions = &.{
//           "am",
//           "gitignore",
//       },
//   });

// Private and internal module not usable outside of build.zig
//   const mylib_module = b.createModule(.{
//       .source_file = .{
//           .path = "src/mylib.zig",
//       },
//       // optional
//       .dependencies = &.{
//           .{ .name = "foo", .module = foo.module(b) },
//           .{ .name = "bar", .module = bar.module(b) },
//           .{ .name = "baz", .module = baz.module(b) },
//       },
//   });
//   mylib.addModule("mylib", mylib_module);
//   exe.addModule("mylib", mylib.module("mylib")); // <== for zig project only

// get slice from multi pointer => std.mem.span

// SHENANIGAN
// source locations of missing tuple for printing dont work properly

// SHENANIGAN
// for loops don't want to give pointers to elements of an array
// https://github.com/ziglang/zig/issues/14734

fn run_test_fn(t1: u8) !void {
    if (t1 < 20) {
        return error.Small;
    } else if (t1 < 200) {
        return error.Medium;
    } else {
        return error.Big;
    }
}
const FnError = @typeInfo(@typeInfo(@TypeOf(run_test_fn)).@"fn".return_type.?).error_union.error_set;
const FnAndOtherFnError = error{Other} || FnError;
fn other_fn(t2: u8) FnAndOtherFnError!void {
    if (t2 == 555) {
        return error.Other;
    } else {
        return run_test_fn(t2);
    }
}

test "comptime infer error set" {
    other_fn(42) catch |err| {
        try std.testing.expectEqual(error.Medium, err);
    };
}

// buffer partitioner via vtable
// https://zigbin.io/cc3b39

// https://maskray.me/blog/2022-08-28-march-mcpu-mtune
//-mcpu= deprecated since 2003
//-march= specifies cpu-type as arch name (ie skylake), arch level (x86-64-v2) or baseline, native
// x86-64, x86-64-v2, x86-64-v3 (before avx512), x86-64-v4 (avx512)
//-mtune= defines builtin macros ie gcc/config/i386/i386-c.cc:ix86_target_macros_internal

const AddError = error{BadNumber};

// flexible error payloads
// opts with optional field err_pl to set a pointer to static memory
// for the error message
fn compute_with_error(num: u32, opts: anytype) AddError!u32 {
    if (num == 42) {
        if (@hasField(@TypeOf(opts), "err_pl")) {
            opts.err_pl.* = "input bad number 42!";
        }
        return error.BadNumber;
    }
    return num + 1;
}

test compute_with_error {
    var num: u32 = 41;
    var err_pl: []const u8 = undefined; // static payload given by callee
    num = try compute_with_error(num, .{ .err_pl = &err_pl });
    // num = 42;
}

//=formatting
// test "horizontal without a trailing comma" {
//     std.debug.print("{any}\n", .{.{ 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1 }});
// }
//
// test "vertical with a trailing comma" {
//     std.debug.print("{any}\n", .{.{
//         0,
//         10,
//         100,
//     }});
// }
//
// test "aligned matrix with width set by first row (needs trailing comma)" {
//     std.debug.print("{any}\n", .{.{
//         0,   0,   0,   0,
//         1,   1,   1,   1,
//         10,  10,  10,  10,
//         100, 100, 100, 100,
//     }});
// }
//
// test "manually formatted with trailing comments" {
//     std.debug.print("{any}\n", .{.{
//         0, //
//         1, 1, //
//         10, 10, 10, //
//         100, 100, 100, 100, //
//     }});
//     // without a trailing comma this formats weirdly.
//     // you also can't manually align the comments.
// }
//
// test "disabling the formatter (bug)" {
//     // 'zig fmt: off' inside decl array broken, see https://github.com/ziglang/zig/issues/10418
//     // zig fmt: off // < remove this line to reproduce the bug
//     std.debug.print("{any}\n", .{.{
//         // zig fmt: off
//         0,
//         1,               1,
//         10,   10,       10,
//         100, 100, 100, 100,
//         // zig fmt: on
//     }});
//     // zig fmt: on // < without this line below block, if commented in, does not format
// }

// test "formatter is still off" {
//     const
// x = 1;
//         _ = x;
// }
// // zig fmt: on

// test "indented chains" {
//     const msg =
//         \\ like so.
//         \\
//     ;
//
//     const stdout =
//         std
//         .io
//         .getStdOut()
//         .writer();
//     try stdout
//         .print(msg, .{});
// }

test "linebreaks preserved after operators" {
    if (true and true and true and true) {}
    if (true and
        true and
        true and true and
        true)
    {}
    const sum = 1 +
        2 +
        3 + 4 + 5;
    _ = sum;
}

test "switch details" {
    switch (0) {
        0 => {},

        1, 2 => {},

        3,
        4,
        => {},

        inline 5,
        6,
        => {},

        inline //
        7,
        8,
        => {},

        else => {},
    }
}

const Foo = struct {
    nope1: i32,
    nope2: @TypeOf(struct {}),
    const nope3 = 1;
    fn nope4() void {}
    const nope5 = struct {};

    pub var yup1 = "y";
    pub var yup2 = struct {};
    pub const yup3 = "x";
    pub fn yup4() void {}
    pub const yup5 = struct {};
};

test "@hasDecl" {
    // @hasDecl is for pub decls and fields
    try std.testing.expect(!@hasDecl(Foo, "nope1"));
    try std.testing.expect(!@hasDecl(Foo, "nope2"));
    try std.testing.expect(!@hasDecl(Foo, "nope3"));
    try std.testing.expect(!@hasDecl(Foo, "nope4"));
    try std.testing.expect(!@hasDecl(Foo, "nope5"));

    try std.testing.expect(@hasDecl(Foo, "yup1"));
    try std.testing.expect(@hasDecl(Foo, "yup2"));
    try std.testing.expect(@hasDecl(Foo, "yup3"));
    try std.testing.expect(@hasDecl(Foo, "yup4"));
    try std.testing.expect(@hasDecl(Foo, "yup5"));
}

// SHENANIGAN one can create trivially dependency loops without type dependency
// -pub const BuiltinFunction = *const fn (*Vm, u64, u64, u64, u64, u64) void;
// -
//  pub const BuiltinProgram = struct {
// -    functions: Registry(BuiltinFunction) = .{},
// +    functions: Registry(*const fn (*Vm, u64, u64, u64, u64, u64) void) = .{},
//  };

// setup https://kristoff.it/blog/improving-your-zls-experience/

//=keywords as of 0.16.0-dev.11462+c857fce05
// addrspace align allowzero and anyframe
// anytype asm async break callconv
// catch comptime const continue defer
// else enum errdefer error export
// extern fn for if inline
// noalias noinline opaque or orelse
// (bit)packed pub return linksection struct
// suspend switch test threadlocal try
// union unreachable usingnamespace var volatile
// while
// => 51 keywords; async keywords (await, nosuspend, resume) removed for now

//=builtins as of 0.14.0-dev.6323+862266514
// @addrSpaceCast @addWithOverflow @alignCast @alignOf @as
// @atomicLoad @atomicRmw @atomicStore @bitCast @bitOffsetOf
// @bitSizeOf @branchHint @breakpoint @mulAdd @byteSwap
// @bitReverse @offsetOf @call @cDefine @cImport
// @cInclude @clz @cmpxchgStrong @cmpxchgWeak @compileError
// @compileLog @constCast @ctz @cUndef @cVaArg
// @cVaCopy @cVaEnd @cVaStart @divExact @divFloor
// @divTrunc @embedFile @enumFromInt @errorFromInt @errorName
// @errorReturnTrace @errorCast @export @extern @field
// @fieldParentPtr @FieldType @floatCast @floatFromInt @frameAddress
// @hasDecl @hasField @import @inComptime @intCast
// @intFromBool @intFromEnum @intFromError @intFromFloat @intFromPtr
// @max @memcpy @memset @min @wasmMemorySize
// @wasmMemoryGrow @mod @mulWithOverflow @panic @popCount
// @prefetch @ptrCast @ptrFromInt @rem @returnAddress
// @select @setEvalBranchQuota @setFloatMode @setRuntimeSafety @shlExact
// @shlWithOverflow @shrExact @shuffle @sizeOf @splat
// @reduce @src @sqrt @sin @cos
// @tan @exp @exp2 @log @log2
// @log10 @abs @floor @ceil @trunc
// @round @subWithOverflow @tagName @This @trap
// @truncate @EnumLiteral @Int @Tuple @Pointer
// @Fn @Struct @Union @Enum @typeInfo
// @typeName @TypeOf @unionInit @Vector @volatileCast
// @workGroupId @workGroupSize @workItemId
// 24*5+3 => 123 builtins; async maybe gets
//   @asyncFrame @asyncInit @asyncResume @asyncSuspend

//=std_module
// zig std module rationale
// * generally, if something can be written once, perfectly, and then be completed
//   forever, it's a good candidate for std as long as it is reasonable or ubiquitous.
//   - This is why most crypto belongs in std, including md5 which is unreasonable
//     (e.g. insecure) but ubiquitous (one might still need to use it regardless).
//   - this is why math foundational data structures are good candidates for std.
//   - another way to put it is that code with high danger of churn should be
//     pushed out of std and into the wider ecosystem

// cpu model detection as of 0.14.0-dev.3388+e0a955afb
//           | freestanding | Linux | Darwin  | Windows  | Wasi
// --------- | -----------  | ------| ------- | -------- | ----
// x86_64    |     ?        |   ?   |    ?    |    ?     |  ?
// x86       |     ?        |   ?   |    ?    |    ?     |  ?
// aarch64   |     ?        |   ?   |    ?    |    ?     |  ?
// arm       |     ?        |   ?   |    ?    |    ?     |  ?
// mips64    |     ?        |   ?   |    ?    |    ?     |  ?
// mips      |     ?        |   ?   |    ?    |    ?     |  ?
// risc64    |     ?        |   ?   |    ?    |    ?     |  ?
// powerpc32 |     ?        |   ?   |    ?    |    ?     |  ?
// powerpc64 |     ?        |   ?   |    ?    |    ?     |  ?
// wasm32    |     ?        |   ?   |    ?    |    ?     |  ?

// unreachable can be anything
// test {
//    unreachable[0..5];
//    unreachable(1, true, "foo");
//    unreachable(1, true, "foo")[0..5];
//    try unreachable(1, true, "foo");
//    unreachable.*;
//    unreachable.?;
//    !unreachable;
//    unreachable.enumField;
//    unreachable.method();
//    unreachable.field.method();
//    for (unreachable) |_| {}
//    while (unreachable) {}
//    if (unreachable) {}
//    switch (unreachable) {}
//    defer unreachable;
//    unreachable;
// }

// https://github.com/CTSRD-CHERI/qemu/tree/qemu-cheri
// nice comptime usage https://bur.gy/2024/08/31/why-not-zig.html

// SHENANIGAN
// std.Io too high-level for optimizations
// * 1 generic implementation has high limits on the (in most cases) target-specific
//   implementation for no reason, for example std.Io.Mutex can store only usize,
//   which makes it basically impossible to have efficient implementation in RTOS
//   - minimum is pointer to the owner task and linked list of locked task
//   - better: no heap-allocated state for mutex, just store it in the type
// std.Io too low-level for optimizations
// * 2 not having(deriving or constructing) the explicit state machine for
//   (async) IO is one of the problems (think of Rust sans-io)
//   - implicit async state automaton becomes (similar to threading) complex
//   without necessity
//   - better: Rust sans-io like debugging infra and API to derive the state automaton
//   via static and dynamic analysis (kinda like a special IR for the user)
//   - best: Rust sans-io like debugging infra + taint analysis similar for
//   memory regions, see for inspiration https://wallabyjs.com/ + Rust sans-io
// * 3 yet unclear configuration and debugging concept
//   - buffer misconfiguration/incorrect usage possible https://www.openmymind.net/Is-Zigs-New-Io-Unsafe/
//   - no guides on how to debug inter-component perf (under hostile kernel) etc

// SHENANIGAN `errdefer` in this code indeed doesn't get executed.
// Avoid duplicating error logging attatched runtime context
// My intuition was that errdefer is associated with leaving the lexical scope
// due to an error. However, break :blk error.X merely produces an error value
// for the block rather than propagating an error from the function, so the
// errdefer is skipped.
// Rationale so far: Extra complexity not worth it.
pub const PacketHeader = extern struct {
    packet_id: u32,
    payload_len: u32,
};
pub fn errdefer_leak_readPacket(allocator: std.mem.Allocator, r: *std.Io.Reader) ![]u8 {
    const header = try r.takeStruct(PacketHeader, .big);
    const result = (blk: {
        const payload = allocator.alloc(u8, header.payload_len) catch |e| break :blk e;
        errdefer {
            std.log.info("errdefer triggered", .{});
            allocator.free(payload);
        }
        r.readSliceAll(payload) catch |e| break :blk e;
        if (header.payload_len > 0 and payload[0] == 0xff) break :blk error.InvalidPayloadFormat;
        break :blk payload;
    }) catch |e| {
        std.log.err("Failed to process packet_id: {d} (len: {d}). Error: {any}", .{
            header.packet_id,
            header.payload_len,
            e,
        });
        return e;
    };
    return result;
}

// bug
// jan@chimera ~/d/e/create_appimage (master) [1]> zig cc -target x86_64-linux-musl --static hello
// -world.c -o ./hello_world.exe
// hello-world.c:1:1: error: CacheCheckFailed
// jan@chimera ~/d/e/create_appimage (master) [1]> clang -target x86_64-linux-musl --static hello-
// world.c -o ./hello_world.exe
// clang: error: no such file or directory: 'hello-world.c'
// clang: error: no input files

pub fn static_function_overloading(comptime T: type, comptime buffer_capacity: usize) type {
    return struct {
        const Self = @This();
        buffer: [buffer_capacity]T = undefined,
        len: usize = 0,
        pub fn slice(self: anytype) switch (@TypeOf(&self.buffer)) {
            *[buffer_capacity]T => []T,
            *const [buffer_capacity]T => []const T,
            else => unreachable,
        } {
            return self.buffer[0..self.len];
        }
    };
}
