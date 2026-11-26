const std = @import("std");
const zine = @import("zine");
const ResolvedTarget = std.Build.ResolvedTarget;
const OptimizeMode = std.builtin.OptimizeMode;

// zig build test --summary all
// zig build test -Dno_opt_deps -Dno_cross --summary all
pub fn build(b: *std.Build) !void {
    const optimize: std.builtin.OptimizeMode = b.standardOptimizeOption(.{});
    // lang |fmt|lint|anal|build|test
    // C    | y | y  | y  |  y  | n
    // Cmake| - | -  | -  |  -  | -
    // Cpp  | y | y  | y  |  y  | n
    // Cs   | - | -  | -  |  -  | -
    // Css  | - | -  | -  |  -  | -
    // Fish | - | -  | -  |  -  | -
    // Java | - | -  | -  |  -  | -
    // Js   | - | -  | -  |  -  | -
    // Lua  | y | y  | n  |  n  | n
    // Nix  | - | -  | -  |  -  | -
    // Php  | - | -  | -  |  -  | -
    // Ps1  | - | -  | -  |  -  | -
    // Py   | - | -  | -  |  -  | -
    // Rs   | - | -  | -  |  -  | -
    // Sh   | n | y  | n  |  n  | n
    // Tex  | n | n  | n  |  y  | n
    // Zig  | y | y  | n  |  y  | y

    // unplanned dependencies in $PATH
    // * go (shfmt)

    // optionally dependencies in $PATH
    // * cargo (stylua)
    // * haskell (shellcheck)
    // * llvm-tools (clang-format, clang-tidy)
    // * emmylua-rust
    const no_opt_deps = b.option(bool, "no_opt_deps", "Exclude optional dependencies") orelse false; // -Dno_opt_deps
    const no_cross = b.option(bool, "no_cross", "No cross-compiling to common targets") orelse false; // -Dno_cross

    // mandatory dependencies in $PATH
    // * zig
    const run_step = b.step("test", "Test with mandatory dependencies");

    if (!no_opt_deps) fmtC(b, run_step);
    if (!no_opt_deps) fmtCpp(b, run_step);
    if (!no_opt_deps) fmtLua(b, run_step);
    if (!no_opt_deps) fmtSh(b, run_step);
    fmtZig(b, run_step);

    // compiler and linter error "unsafe buffer access" horrible to use.
    // clang-tidy version in CI too old, so disable it to prevent errors
    // and use local clang-tidy without "unsafe buffer access" errors.

    // Linter errors are too verbose or config wrongly escaped.
    // TODO provide generated config file as input instead.
    // if (!no_opt_deps) lintC(b, run_step);
    // if (!no_opt_deps) lintCpp(b, run_step);
    // lua-language-server, emmylua_check need VIMRUNTIME, which zig build can not
    // set and isolates from host system. Thus omit lua linting for now.
    // Additionally, I'm relying on neovim master (newer than nix).
    // scr/checks/nvim.sh is the workaround.
    // if (!no_opt_deps) lintLua(b, run_step);
    if (!no_opt_deps) lintSh(b, run_step);
    lintZig(b, run_step);

    { // native target
        const native_target_query: std.Target.Query = .{};
        const native_target = b.resolveTargetQuery(native_target_query);
        buildC(b, native_target, optimize, run_step);
        buildCpp(b, native_target, optimize, run_step);
        if (!no_opt_deps) buildTex(b, run_step);
        buildZig(b, native_target, optimize, run_step);

        if (!no_opt_deps) testLua(b, run_step);
        testZig(b, native_target, optimize, run_step);
    }

    if (!no_cross) { // cross targets
        for (cross_target_queries) |cross_target_query| {
            const cross_target = b.resolveTargetQuery(cross_target_query);
            buildC(b, cross_target, optimize, run_step);
            buildCpp(b, cross_target, optimize, run_step);
            buildZig(b, cross_target, optimize, run_step);
        }
    }
}

const cross_target_queries = [_]std.Target.Query{
    .{ .cpu_arch = .aarch64, .os_tag = .linux },
    .{ .cpu_arch = .aarch64, .os_tag = .linux, .abi = .musl },
    .{ .cpu_arch = .aarch64, .os_tag = .macos },
    .{ .cpu_arch = .aarch64, .os_tag = .windows },
    .{ .cpu_arch = .x86_64, .os_tag = .linux },
    .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .musl },
    .{ .cpu_arch = .x86_64, .os_tag = .macos },
    .{ .cpu_arch = .x86_64, .os_tag = .windows },
};

fn fmtC(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleCFiles[0..]) |cfile| {
        const run_clang_format_check = b.addSystemCommand(&.{ "clang-format", "--dry-run", "--Werror" });
        run_clang_format_check.addFileArg(b.path(cfile));
        run_clang_format_check.expectExitCode(0);
        run_step.dependOn(&run_clang_format_check.step);
    }
}

fn lintC(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleCFiles[0..]) |cfile| {
        // clang-tidy clang-tidy_flags file -- clang_flags
        // somehow "--warnings-as-errors='*'" is incorrectly escaped as "--warnings-as-errors='*'"
        // run_clang_tidy_check also works with "-config={Checks: '*'}"
        const run_clang_tidy_check = b.addSystemCommand(&.{ "clang-tidy", "--quiet", "--checks=*", "--warnings-as-errors=*" });
        run_clang_tidy_check.addFileArg(b.path(cfile));
        run_clang_tidy_check.addArg("--");
        run_clang_tidy_check.addArgs(&c99_flags);
        run_clang_tidy_check.expectExitCode(0);
        run_step.dependOn(&run_clang_tidy_check.step);
    }
}

fn buildC(
    b: *std.Build,
    target: ResolvedTarget,
    optimize: OptimizeMode,
    run_step: *std.Build.Step,
) void {
    // Workaround musl detection being broken when using nix.
    const c89flags: []const []const u8 = &(c89_flags ++ cmusl_flag);
    const c99flags: []const []const u8 = &(c99_flags ++ cmusl_flag);
    const c11flags: []const []const u8 = &(c11_flags ++ cmusl_flag);
    const c17flags: []const []const u8 = &(c17_flags ++ cmusl_flag);
    const c23flags: []const []const u8 = &(c23_flags ++ cmusl_flag);
    // if (target.result.abi.isMusl()) {
    //     c89flags = &(c89_flags ++ cmusl_flag);
    //     c99flags = &(c99_flags ++ cmusl_flag);
    //     c11flags = &(c11_flags ++ cmusl_flag);
    //     c17flags = &(c17_flags ++ cmusl_flag);
    //     c23flags = &(c23_flags ++ cmusl_flag);
    // }
    const exe_c89_mod = b.createModule(.{
        // C files have root_source_file = null
        .target = target,
        .link_libc = true,
        .optimize = optimize,
    });
    exe_c89_mod.addCSourceFile(.{ .file = b.path("templates/common_c89.c"), .flags = c89flags });

    const exe_c89 = b.addExecutable(.{
        .root_module = exe_c89_mod,
        .name = "common_c89",
    });
    run_step.dependOn(&exe_c89.step);

    for (SingleCFiles[0..]) |cfile| {
        const exe_cdefault_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        });
        exe_cdefault_mod.addCSourceFile(.{ .file = b.path(cfile) });
        const exe_cdefault = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cfile)),
            .root_module = exe_cdefault_mod,
        });
        run_step.dependOn(&exe_cdefault.step);

        const exe_c99_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        });
        exe_c99_mod.addCSourceFile(.{ .file = b.path(cfile), .flags = c99flags });
        const exe_c99 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cfile)),
            .root_module = exe_c99_mod,
        });
        run_step.dependOn(&exe_c99.step);

        const exe_c11_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        });
        exe_c11_mod.addCSourceFile(.{ .file = b.path(cfile), .flags = c11flags });
        const exe_c11 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cfile)),
            .root_module = exe_c11_mod,
        });
        run_step.dependOn(&exe_c11.step);

        const exe_c17_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        });
        exe_c17_mod.addCSourceFile(.{ .file = b.path(cfile), .flags = c17flags });
        const exe_c17 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cfile)),
            .root_module = exe_c17_mod,
        });
        run_step.dependOn(&exe_c17.step);

        const exe_c23_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        });
        exe_c23_mod.addCSourceFile(.{ .file = b.path(cfile), .flags = c23flags });
        const exe_c23 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cfile)),
            .root_module = exe_c23_mod,
        });
        run_step.dependOn(&exe_c23.step);
    }
}

// fn checkCmake() void {} // nofmt nolint nobuild noproj

fn fmtCpp(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleCppFiles[0..]) |cppfile| {
        const run_clang_format_check = b.addSystemCommand(&.{ "clang-format", "--dry-run", "--Werror" });
        run_clang_format_check.addFileArg(b.path(cppfile));
        run_clang_format_check.expectExitCode(0);
        run_step.dependOn(&run_clang_format_check.step);
    }
}

// see also lintC
fn lintCpp(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleCppFiles[0..]) |cfile| {
        // clang-tidy clang-tidy_flags file -- clang_flags
        // run_clang_tidy_check also works with "-config={Checks: '*'}"
        const run_clang_tidy_check = b.addSystemCommand(&.{ "clang-tidy", "--quiet", "--checks=*", "--warnings-as-errors=*" });
        run_clang_tidy_check.addArg(cfile);
        run_clang_tidy_check.addArg("--");
        run_clang_tidy_check.addArgs(&cpp14_flags);
        run_step.dependOn(&run_clang_tidy_check.step);
    }
}

fn buildCpp(
    b: *std.Build,
    target: ResolvedTarget,
    optimize: OptimizeMode,
    run_step: *std.Build.Step,
) void {
    // Workaround musl detection being broken when using nix.
    const cpp14flags: []const []const u8 = &(cpp14_flags ++ cppmusl_flag);
    const cpp17flags: []const []const u8 = &(cpp17_flags ++ cppmusl_flag);
    const cpp20flags: []const []const u8 = &(cpp20_flags ++ cppmusl_flag);
    const cpp23flags: []const []const u8 = &(cpp23_flags ++ cppmusl_flag);
    const cpp26flags: []const []const u8 = &(cpp26_flags ++ cppmusl_flag);
    // if (target.result.abi.isMusl()) {
    //     cpp14flags = &(cpp14_flags ++ cppmusl_flag);
    //     cpp17flags = &(cpp17_flags ++ cppmusl_flag);
    //     cpp20flags = &(cpp20_flags ++ cppmusl_flag);
    //     cpp23flags = &(cpp23_flags ++ cppmusl_flag);
    //     cpp26flags = &(cpp26_flags ++ cppmusl_flag);
    // }
    for (SingleCppFiles[0..]) |cppfile| {
        const exe_cppdefault_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libcpp = true,
        });
        exe_cppdefault_mod.addCSourceFile(.{ .file = b.path(cppfile) });
        const exe_cppdefault = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cppfile)),
            .root_module = exe_cppdefault_mod,
        });
        run_step.dependOn(&exe_cppdefault.step);

        const exe_cpp14_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libcpp = true,
        });
        exe_cpp14_mod.addCSourceFile(.{ .file = b.path(cppfile), .flags = cpp14flags });
        const exe_cpp14 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cppfile)),
            .root_module = exe_cpp14_mod,
        });
        run_step.dependOn(&exe_cpp14.step);

        const exe_cpp17_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libcpp = true,
        });
        exe_cpp17_mod.addCSourceFile(.{ .file = b.path(cppfile), .flags = cpp17flags });
        const exe_cpp17 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cppfile)),
            .root_module = exe_cpp17_mod,
        });
        run_step.dependOn(&exe_cpp17.step);

        const exe_cpp20_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libcpp = true,
        });
        exe_cpp20_mod.addCSourceFile(.{ .file = b.path(cppfile), .flags = cpp20flags });
        const exe_cpp20 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cppfile)),
            .root_module = exe_cpp20_mod,
        });
        run_step.dependOn(&exe_cpp20.step);

        const exe_cpp23_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libcpp = true,
        });
        exe_cpp23_mod.addCSourceFile(.{ .file = b.path(cppfile), .flags = cpp23flags });
        const exe_cpp23 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cppfile)),
            .root_module = exe_cpp23_mod,
        });
        run_step.dependOn(&exe_cpp23.step);

        const exe_cpp26_mod = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libcpp = true,
        });
        exe_cpp26_mod.addCSourceFile(.{ .file = b.path(cppfile), .flags = cpp26flags });
        const exe_cpp26 = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(cppfile)),
            .root_module = exe_cpp26_mod,
        });
        run_step.dependOn(&exe_cpp26.step);
    }
}

// fn checkCs() void {} // nofmt nolint nobuild noproj
// fn checkCss() void {} // nofmt nolint nobuild noproj
// fn checkFish() void {} // nofmt nolint nobuild noproj
// fn checkJava() void {} // nofmt nolint nobuild noproj
// fn checkJs() void {} // nofmt nolint nobuild noproj

fn fmtLua(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleLuaFiles[0..]) |luafile| {
        const run_stylua_check = b.addSystemCommand(&.{ "stylua", "--check" });
        run_stylua_check.addFileArg(b.path(luafile));
        run_stylua_check.expectExitCode(0);
        run_step.dependOn(&run_stylua_check.step);
    }
}

fn lintLua(b: *std.Build, run_step: *std.Build.Step) void {
    _ = b; // autofix
    _ = run_step; // autofix
    // for (SingleLuaFiles[0..]) |luafile| {
    //     const run_luacheck = b.addSystemCommand(&.{ "luacheck", "--no-color", "-q" });
    //     run_luacheck.addArg(luafile);
    //     const expected_msg =
    //         \\Total: 0 warnings / 0 errors in 1 file
    //         \\
    //     ;
    //     run_luacheck.expectStdOutEqual(expected_msg);
    //     run_step.dependOn(&run_luacheck.step);
    // }
    // var env_map = std.process.getEnvMap(b.allocator) catch @panic("OOM");
    // defer env_map.deinit();
    // env VIMRUNTIME=(nvim --headless -c 'echo $VIMRUNTIME' -c 'qa' 2>&1) emmylua_check --warnings-as-errors .
    // env VIMRUNTIME=(nvim --headless -c 'echo $VIMRUNTIME' -c 'qa' 2>&1)
    // Workaround missing env variable setting from LazyPath https://github.com/ziglang/zig/issues/19482
    // const vim_runtime_raw = b.run(&.{ "nvim", "--headless", "-c", "echo $VIMRUNTIME", "-c", "qa" });
    // const vim_runtime_raw = b.runWithEnv(&.{ "nvim", "--headless", "-c", "echo $VIMRUNTIME", "-c", "qa" }, &env_map) catch |err| {
    //     std.debug.print("Failed to run nvim setup: {}\n", .{err});
    //     return;
    // };
    // const vim_runtime_path = std.mem.trim(u8, vim_runtime_raw, &std.ascii.whitespace);
    // // with $VIMRUNTIME: emmylua_check --warnings-as-errors -f text .
    // const run_emmylua_check = b.addSystemCommand(&.{ "emmylua_check", "--warnings-as-errors", "-f", "text", "." });
    // run_emmylua_check.setEnvironmentVariable("VIMRUNTIME", vim_runtime_path);
    // const expected_msg =
    //     \\Diagnosis completed, no problems found
    //     \\
    // ;
    // run_emmylua_check.expectStdOutEqual(expected_msg);
    // run_step.dependOn(&run_emmylua_check.step);
}

fn testLua(
    b: *std.Build,
    run_step: *std.Build.Step,
) void {
    const nvim_run = b.addSystemCommand(&.{ "nvim", "--headless", "--clean", "-l" });
    nvim_run.addFileArg(b.path("nvim_test_runner.lua"));
    nvim_run.expectExitCode(0);
    run_step.dependOn(&nvim_run.step);
}

// fn checkNix() void {} // nofmt nolint nobuild noproj
// fn checkPhp() void {} // nofmt nolint nobuild noproj
// fn checkPs1() void {} // nofmt nolint nobuild noproj
// fn checkPy() void {} // nofmt nolint nobuild noproj
// fn checkRs() void {} // nofmt nolint nobuild noproj

fn fmtSh(b: *std.Build, run_step: *std.Build.Step) void {
    // go bad
    // shfmt has no way to disable fmt / has no check mode, so it is not enabled
    _ = b;
    _ = run_step;
    // for (SingleShFiles[0..]) |shfile| {
    //         const run_shfmt_check = b.addSystemCommand(&.{"shfmt"});
    //         run_shfmt_check.addArg(shfile);
    //         run_step.dependOn(&run_shfmt_check.step);
    // }
}

fn lintSh(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleShFiles[0..]) |shfile| {
        const run_shellcheck = b.addSystemCommand(&.{"shellcheck"});
        run_shellcheck.addFileArg(b.path(shfile));
        run_shellcheck.expectExitCode(0);
        run_step.dependOn(&run_shellcheck.step);
    }
}

// latexmk -pvc -pdflatex='lualatex --file-line-error --synctex=1' -pdf -outdir=build src/smartcv_example.tex
// latexmk -interaction=batchmode   -Werror -pdflatex='lualatex -halt-on-error --file-line-error --synctex=1' -pdf -outdir=build src/smartcv_example.tex
// alternative: -interaction=nonstopmode
// mkdir -p build/ && lualatex --file-line-error --synctex=1 --output-directory=build src/smartcv_example.tex
fn buildTex(b: *std.Build, run_step: *std.Build.Step) void {
    const write_files = b.addWriteFiles();
    const output_dir = write_files.getDirectory();
    const cls_basename = std.fs.path.basename("src/smartcv.cls");
    _ = write_files.addCopyFile(b.path("src/smartcv.cls"), cls_basename);
    for (SingleTexFiles[0..]) |texfile| {
        const run_lualatex = b.addSystemCommand(&.{ "lualatex", "--interaction=batchmode", "--file-line-error", "--synctex=1" });
        run_lualatex.setCwd(output_dir);
        run_lualatex.addArg("--output-directory=.");
        const file_basename = std.fs.path.basename(texfile);
        _ = write_files.addCopyFile(b.path(texfile), file_basename);
        run_lualatex.addArg(file_basename);

        run_lualatex.expectExitCode(0);
        _ = run_lualatex.captureStdOut(.{});
        run_step.dependOn(&run_lualatex.step);
        run_lualatex.step.dependOn(&write_files.step); // first create files
    }
}

fn fmtZig(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleZigFiles[0..]) |zigfile| {
        const run_zigfmt = b.addSystemCommand(&.{ "zig", "fmt", "--check" });
        run_zigfmt.addFileArg(b.path(zigfile));
        run_zigfmt.expectExitCode(0);
        run_step.dependOn(&run_zigfmt.step);
    }
}

fn lintZig(b: *std.Build, run_step: *std.Build.Step) void {
    for (SingleZigFiles[0..]) |zigfile| {
        const run_zigastcheck = b.addSystemCommand(&.{ "zig", "ast-check" });
        run_zigastcheck.addFileArg(b.path(zigfile));
        run_zigastcheck.expectExitCode(0);
        run_step.dependOn(&run_zigastcheck.step);
    }
}

fn buildZig(
    b: *std.Build,
    target: ResolvedTarget,
    optimize: OptimizeMode,
    run_step: *std.Build.Step,
) void {
    for (SingleZigFiles[0..]) |zigfile| {
        const exe_zigfile_mod = b.createModule(.{
            .root_source_file = b.path(zigfile),
            .target = target,
            .optimize = optimize,
        });
        const exe_zigfile = b.addExecutable(.{
            .name = std.fs.path.stem(std.fs.path.basename(zigfile)),
            .root_module = exe_zigfile_mod,
        });
        run_step.dependOn(&exe_zigfile.step);
    }
    for (ProjectZigPaths[0..]) |proj_path| {
        const run_sub_build = b.addSystemCommand(&.{
            b.graph.zig_exe,
            "build",
            "test",
        });
        run_sub_build.setCwd(b.path(proj_path));
        run_step.dependOn(&run_sub_build.step);
    }
}

fn testZig(
    b: *std.Build,
    target: ResolvedTarget,
    optimize: OptimizeMode,
    run_step: *std.Build.Step,
) void {
    for (SingleZigFiles[0..]) |zigfile| {
        const zigfile_unit_tests_mod = b.createModule(.{
            .root_source_file = b.path(zigfile),
            .target = target,
            .optimize = optimize,
        });
        const zigfile_unit_tests = b.addTest(.{
            .root_module = zigfile_unit_tests_mod,
        });
        const run_zigfile_unit_tests = b.addRunArtifact(zigfile_unit_tests);
        run_step.dependOn(&run_zigfile_unit_tests.step);
    }
}

// Fetch and workaround Macos not setting executable bit.
// Use 'zig fetch' to download and unpack the specified URL and verify the checksum.
// TODO use this for clang-format, clang-tidy
fn fetch(b: *std.Build, options: struct {
    url: []const u8,
    file_name: []const u8,
    hash: ?[]const u8,
}) std.Build.LazyPath {
    const copy_from_cache = b.addRunArtifact(b.addExecutable(.{
        .name = "copy-from-cache",
        .root_source_file = b.addWriteFiles().add("main.zig",
            \\const builtin = @import("builtin");
            \\const std = @import("std");
            \\const assert = std.debug.assert;
            \\
            \\pub fn main() !void {
            \\    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
            \\    const allocator = arena.allocator();
            \\    const args = try std.process.argsAlloc(allocator);
            \\    assert(args.len == 6);
            \\
            \\    const hash_and_newline = try std.fs.cwd().readFileAlloc(allocator, args[2], 128);
            \\    assert(hash_and_newline[hash_and_newline.len - 1] == '\n');
            \\    const hash = hash_and_newline[0 .. hash_and_newline.len - 1];
            \\    if (!std.mem.eql(u8, args[5], hash)) {
            \\        std.debug.panic(
            \\            \\bad hash
            \\            \\specified:  {s}
            \\            \\downloaded: {s}
            \\            \\
            \\        , .{ args[5], hash });
            \\    }
            \\
            \\    const source_path = try std.fs.path.join(allocator, &.{ args[1], hash, args[3] });
            \\    try std.fs.cwd().copyFile(
            \\        source_path,
            \\        std.fs.cwd(),
            \\        args[4],
            \\        .{ .override_mode = null },
            \\    );
            \\}
        ),
        .target = b.graph.host,
    }));
    copy_from_cache.addArg(
        b.graph.global_cache_root.join(b.allocator, &.{"p"}) catch @panic("OOM"),
    );
    copy_from_cache.addFileArg(
        b.addSystemCommand(&.{ b.graph.zig_exe, "fetch", options.url }).captureStdOut(.{}),
    );
    copy_from_cache.addArg(options.file_name);
    const result = copy_from_cache.addOutputFileArg(options.file_name);
    if (options.hash) |hash| {
        copy_from_cache.addArg(hash);
    }
    return result;
}

// zig cc flags
const cmusl_flag = [_][]const u8{"-Wno-disabled-macro-expansion"};
const c89_flags = [_][]const u8{ "-std=c89", "-Werror", "-Weverything" };
const c99_flags = [_][]const u8{ "-std=c99", "-Werror", "-Weverything", "-Wno-c++-compat", "-Wno-unsafe-buffer-usage", "-Wno-declaration-after-statement", "-Wno-switch-default" };
const c11_flags = [_][]const u8{ "-std=c11", "-Werror", "-Weverything", "-Wno-c++-compat", "-Wno-unsafe-buffer-usage", "-Wno-declaration-after-statement", "-Wno-switch-default", "-Wno-pre-c11-compat" };
const c17_flags = [_][]const u8{ "-std=c17", "-Werror", "-Weverything", "-Wno-c++-compat", "-Wno-unsafe-buffer-usage", "-Wno-declaration-after-statement", "-Wno-switch-default", "-Wno-pre-c11-compat" };
const c23_flags = [_][]const u8{ "-std=c23", "-Werror", "-Weverything", "-Wno-c++-compat", "-Wno-unsafe-buffer-usage", "-Wno-declaration-after-statement", "-Wno-switch-default", "-Wno-c++98-compat", "-Wno-pre-c11-compat", "-Wno-pre-c23-compat" };

const SingleCFiles = [_][]const u8{
    "example/colors.c",
    // "example/gdb/adv/catch.c",
    // "example/gdb/adv/dll_injection_unix.c",
    // "example/gdb/adv/dll_injection_win.c",
    // "example/gdb/adv/fn_instrumentation.c",
    // "example/gdb/adv/fn_runtime_patching.c",
    // "example/gdb/adv/ld_preload.c",
    // "example/gdb/adv/ld_preload_replacements.c", // gdb project
    "example/gdb/inf_loop.c",
    // "example/link/main.c",
    // "example/link/memcpy.c", // custom link example
    // "example/memcpy_avx.c", // unsafe pointer arithmetic
    "example/opaque.c",
    // "example/openssl_aes.c", // requires -Wpadded to workaround upstream openssl
    "example/operator_precedence.c",
    "example/portable_printf.c",
    // "example/provenance_miscompilation/extern.c",
    // "example/provenance_miscompilation/ptr_provenance_miscompilation.c",
    "example/sequence_points.c",
    "example/server.c",
    // "example/util_string.c", // clang-diagnostics security failure
    "example/why_clang_tidy.c",
    "templates/common.c",
    // "templates/common_c89.c", // separately tested
    // "templates/flags.c", // no usable code
    "templates/hacks.c",
};

// zig c++ flags
const cppmusl_flag = [_][]const u8{"-Wno-disabled-macro-expansion"};
const cpp14_flags = [_][]const u8{ "-std=c++14", "-Werror", "-Weverything", "-Wno-c++98-compat-pedantic", "-Wno-unsafe-buffer-usage", "-Wno-switch-default" };
const cpp17_flags = [_][]const u8{ "-std=c++17", "-Werror", "-Weverything", "-Wno-c++98-compat-pedantic", "-Wno-unsafe-buffer-usage", "-Wno-switch-default" };
const cpp20_flags = [_][]const u8{ "-std=c++20", "-Werror", "-Weverything", "-Wno-c++98-compat-pedantic", "-Wno-c++20-compat", "-Wno-unsafe-buffer-usage", "-Wno-switch-default" };
const cpp23_flags = [_][]const u8{ "-std=c++23", "-Werror", "-Weverything", "-Wno-c++98-compat-pedantic", "-Wno-c++20-compat", "-Wno-unsafe-buffer-usage", "-Wno-switch-default" };
const cpp26_flags = [_][]const u8{ "-std=c++26", "-Werror", "-Weverything", "-Wno-c++98-compat-pedantic", "-Wno-c++20-compat", "-Wno-unsafe-buffer-usage", "-Wno-switch-default" };

const SingleCppFiles = [_][]const u8{
    "example/allocator.cpp",
    "example/common.cpp",
    // "example/cpp23_modules/main_clang.cpp", // >=C++23
    // "example/cpp23_modules/main_msvc.cpp", // >=C++23
    // "example/implicit_string_conversion.cpp", // additional flags show problem
    "example/minimal_cpp.cpp",
    "example/msvc.cpp",
    "example/utf8/stringable.cpp",
    // "example/utf8/tests.cpp", // >=C++20, windows-only
    "templates/common.cpp",
    // "templates/dod.cpp", // >=C++26 std::print, std::underlying_type
    // "templates/flags.cpp", flag collection, no code
    "templates/hacks.cpp",
};

const SingleLuaFiles = [_][]const u8{
    ".config/nvim/init.lua",
    ".config/nvim/lua/buf0_state.lua",
    ".config/nvim/lua/buf1_ops.lua",
    ".config/nvim/lua/buf2_proj.lua",
    ".config/nvim/lua/buf3_payload.lua",
    ".config/nvim/lua/buf4_interpret.lua",
    ".config/nvim/lua/buf5_keys.lua",
    ".config/nvim/lua/dap/my_dap.lua",
    ".config/nvim/lua/dap/my_dap_pickers.lua",
    ".config/nvim/lua/my_aerial.lua",
    ".config/nvim/lua/my_buf.lua",
    ".config/nvim/lua/my_cmds.lua",
    ".config/nvim/lua/my_dap.lua",
    ".config/nvim/lua/my_fmt.lua",
    ".config/nvim/lua/my_gdb.lua",
    ".config/nvim/lua/my_gitsign.lua",
    ".config/nvim/lua/my_harpoon.lua",
    ".config/nvim/lua/my_hydra.lua",
    ".config/nvim/lua/my_jfind.lua",
    ".config/nvim/lua/my_keymaps.lua",
    ".config/nvim/lua/my_lint.lua",
    ".config/nvim/lua/my_lsp.lua",
    ".config/nvim/lua/my_oil.lua",
    ".config/nvim/lua/my_opts.lua",
    ".config/nvim/lua/my_over.lua",
    ".config/nvim/lua/my_plugins.lua",
    ".config/nvim/lua/my_statusline.lua",
    // ".config/nvim/lua/my_surround.lua",",
    ".config/nvim/lua/my_telesc.lua",
    ".config/nvim/lua/my_treesitter.lua",
    ".config/nvim/lua/my_utils.lua",
    ".config/nvim/lua/my_visits.lua",
    ".config/nvim/lua/overseer/component/validate.lua",
    ".config/nvim/lua/overseer/template/user/cpp_build.lua",
    ".config/nvim/lua/overseer/template/user/run_script.lua",
    ".config/nvim/lua/types.lua",
    "nvim_test_runner.lua",
    "templates/callback.lua",
    "templates/common.lua",
    "templates/min_gitsigns.lua",
    "templates/min_init.lua",
    "templates/nvim.lua",
    "templates/profile.lua",
    "windows/.config/wezterm/wezterm.lua",
};

const SingleShFiles = [_][]const u8{
    "checkHealth.sh",
    "ci/aarch64-macos.sh",
    "ci/x86_64-linux.sh",
    "crosscompiling/entr.sh",
    "crosscompiling/watchFileTouchRm.sh",
    "crosscompiling/zcc.sh",
    "crosscompiling/zcpp.sh",
    // "example/attacks/test.sh", // idea: make fix attacks to be shellcheck conformant
    // "example/bracketsChecking.sh", // shell piping is cursed
    "example/link/link1.sh",
    "example/makeWorkTree.sh",
    "example/nixsudo_workaround/test.sh",
    "example/provenance_miscompilation/cerberus_install.sh",
    "fileBackup.sh",
    "fileRemove.sh",
    "fileRestore.sh",
    "mustcopy/cpfiles.sh",
    "scr/bLLVM.sh",
    "scr/bWSLZigWinDevKit.sh",
    "scr/bare_git/exec_from_other_worktree.sh",
    "scr/bare_git/getFiles.sh",
    "scr/bare_git/min_ctags.sh",
    "scr/bare_git/prepareBuild.sh",
    "scr/bare_git/setupWorktree.sh",
    "scr/basic_ctags.sh",
    "scr/bench_linux.sh",
    "scr/bisect.sh",
    "scr/checks/nvim.sh",
    "scr/checkup_git.sh",
    "scr/clKernels.sh",
    "scr/ctags.sh",
    "scr/deploy.sh",
    "scr/disk_ids/backupLocal.sh",
    "scr/fZigWinDevKit.sh",
    "scr/fetchZig.sh",
    "scr/gen_ssh.sh",
    "scr/installNixFlakes.sh",
    "scr/installOverlays.sh",
    "scr/linux_test_setup.sh",
    "scr/merge_compilercommands.sh",
    "scr/mkVid.sh",
    "scr/restart_pulseaudio.sh",
    "scr/scan.sh",
    "scr/setupOverlays.sh",
    "scr/uninstallNixMultiUser.sh",
    "scr/unlock_screen.sh",
    "scr/updateOverlays.sh",
    "symlinkInstall.sh",
    "symlinkUninstall.sh",
    "templates/common.sh",
    "templates/crosscompiling_zig.sh",
    "templates/distributed_systems/nginx/nginx_repl/test.sh",
    "templates/gdbinit.sh",
    "templates/update_nix_nixos.sh",
};

const SingleTexFiles = [_][]const u8{
    "src/smartcv_example.tex",
};

const SingleZigFiles = [_][]const u8{
    // "build.zig", // build file
    // "example/comptime_allocator.zig", regressed on 0.16.0-dev.11078+53ebfde6b
    // "example/copyhound.zig", // missing dep
    "example/sudo/sudo_shell.zig",
    "example/twoway_typeid.zig",
    "scr/sh.zig",
    "templates/common.zig",
    "templates/hacks.zig",
};

const ProjectZigPaths = [_][]const u8{
    "example/nix_project_deps",
};
