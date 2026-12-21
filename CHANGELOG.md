# Changelog

## 0.1.0

First release, grown from the single-file demo in
[awesome-crush](https://github.com/nixpt/awesome-crush/tree/main/forth).

- A library instead of a demo: `forth`, `exec`, `run`, `run_with`, `eval`, `words`. Nothing prints; zero capabilities.
- Compiled in one pass to a flat code array with resolved jumps (the demo rescanned tokens on every branch).
- New: colon definitions with `recurse` and `exit`, `variable` / `constant` with `@ ! +!`, `?do`, `+loop`, `leave`, `unloop`, `begin ... until / again / while ... repeat`, `j`, comments `( ... )` and `\`, multi-word `." text"`, and a wider wordset (`/mod negate abs min max 1+ 1- 2* 2/ -rot nip tuck 2dup 2drop 2swap 2over ?dup depth pick <= >= 0= 0< 0> 0<> and or xor invert true false emit space spaces`).
- Standard Forth behaviour where the demo differed: `.` prints a trailing space, `.s` prints `<depth> items`, and true is -1.
- A machine keeps its dictionary and data stack across `exec` calls, and a compile error leaves it unchanged, so a REPL can feed it line by line.
- Growable stacks with a depth limit, a step limit, and errors for underflow, division by zero, overflow, unknown words and unbalanced control flow (with line numbers).
