# Shell and integration test sheet

Run with:

    make clean && make
    make run-curses

Exit QEMU curses mode with `Ctrl+A`, then `X`.

## Person B shell tests

| Command / action | Expected result |
|---|---|
| `help` | Lists all 12 registered commands and descriptions. |
| `HELP` or `HeLp` | Same listing as `help`. |
| `clear` | Clears the display and leaves only the prompt at the top. |
| `echo` | Prints a blank line. |
| `echo Hello World` | Prints `Hello World`. |
| `echo MiXeD Case` | Prints `MiXeD Case` unchanged. |
| `   echo    one   two  ` | Prints `one   two` with internal and trailing spacing. |
| Empty line | Returns to a new prompt without an error. |
| Spaces only | Returns to a new prompt without an error. |
| `frobnicate` | Prints `Unknown command. Type 'help'.` |
| Backspace | Erases one character and never moves before the first character. |
| Up arrow | Recalls older history entries; at the oldest entry remains oldest. |
| Down arrow | Moves toward the current/newest line and returns to a blank line after newest. |
| 70 characters after `echo ` | Stops storing at 63 characters total; the extra characters are ignored. |
| `reboot` | Restarts through the CPU reset vector and boots the shell again. |

History stores four complete non-empty lines. It does not store an empty or
spaces-only line. Entering a recalled line executes it and stores it as a new
history entry.

## Person A hardware tests

| Command / action | Expected result |
|---|---|
| `uptime` | Prints elapsed seconds; repeated calls increase the value. The counter starts on the first uptime invocation, not at shell boot. |
| `vidtest` | Writes a test message directly to `B800:0000`; the shell remains responsive afterward. |
| `keytest`, press ordinary keys, then Esc | Displays make/break scan codes and exits on non-extended Esc make code `01h`. |

## Person C utility tests

The utility names are registered, but the current files remain stubs:

| Command | Current result |
|---|---|
| `calc 12 + 5` | `Not implemented yet.` |
| `date` | `Not implemented yet.` |
| `mem` | `Not implemented yet.` |
| `memdump` | `Not implemented yet.` |
| `conv 255` | `Not implemented yet.` |

## Cross-integration sequence

1. Run `help`.
2. Run `echo MiXeD Case`.
3. Run `uptime`.
4. Use Up and Down history.
5. Run `vidtest`.
6. Run `keytest`, then press Esc.
7. Run uppercase `HELP`.
8. Run `calc`, `date`, `mem`, `memdump`, or `conv`; each currently reports its stub.
9. Run `uptime` again.
10. Verify ordinary shell input remains functional.

## Implementation notes

- Case-insensitivity applies only to the command word.
- Echo and string helper routines preserve argument case and internal spacing.
- The test sheet distinguishes implemented shell behavior from planned utility
  behavior and does not report Person C stubs as passing implementations.
