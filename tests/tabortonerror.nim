import ../unittest2
import std/[compilesettings, os, osproc, strutils]

const nimCmd = quoteShell(getCurrentCompilerExe()) & " " & querySetting(backend)

suite "abortOnError":
  test "require failure is printed on early exit":
    let (output, exitCode) = execCmdEx(nimCmd & " -r tests/abortonerror.nim --output-level=VERBOSE")

    check exitCode != 0
    check "Check failed: 1 + 1 == 3" in output
    check "[FAILED " in output
    check "never reached" notin output

  test "require failure is printed on early exit in collect mode":
    let (output, exitCode) = execCmdEx(nimCmd & " -d:unittest2Compat=false -r tests/abortonerror.nim --output-level=COMPACT")

    check exitCode != 0
    check "Check failed: 1 + 1 == 3" in output
    check "[FAILED " in output
    check count(output, "[Summary] 2 tests run") == 1

  test "require failure is printed once in isolated mode":
    let (output, _) = execCmdEx(nimCmd & " -d:unittest2PreviewIsolate -r tests/abortonerror.nim --output-level=COMPACT")

    check count(output, "Check failed: 1 + 1 == 3") == 1
    check count(output, "[Summary]") == 1

  test "require failure outside of a suite is printed on early exit":
    let (output, exitCode) = execCmdEx(nimCmd & " -r tests/abortonerroroutside.nim --output-level=COMPACT")

    check exitCode != 0
    check "Check failed: 1 + 1 == 3" in output
    check "[FAILED " in output

  test "failure is printed on early exit with global abortOnError":
    let (output, exitCode) = execCmdEx(nimCmd & " -d:nimUnittestAbortOnError=on -r tests/abortonerrorglobal.nim --output-level=VERBOSE")

    check exitCode != 0
    check "Check failed: 1 + 1 == 3" in output
    check "[FAILED " in output
    check "never reached" notin output
