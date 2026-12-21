# forth-crush

A small [Forth](https://en.wikipedia.org/wiki/Forth_(programming_language))
written in pure [Crush](https://github.com/nixpt/crush-ast), as a library
capsule. Zero capabilities: it never prints, reads files or touches the host,
so a program that imports it needs no grants for it.

It grew out of the single-file demo in
[awesome-crush](https://github.com/nixpt/awesome-crush/tree/main/forth),
which predates working imports and growable arrays and had no colon
definitions.

## Use

```toml
[[dependencies]]
name = "forth"
git = "https://github.com/nixpt/forth-crush"
tag = "v0.1.0"
```

```crush
import forth { forth, exec, run, eval }

print(eval(": sq dup * ; 7 sq ."))                    // 49

let r = run(": fact dup 1 > if dup 1- recurse * then ; 10 fact")
// r["stack"] == [3628800]

// A machine keeps its words and its stack between calls, for a REPL:
let vm = forth()
exec(vm, ": double 2 * ;")
exec(vm, "21 double")                                 // stack [42]
print(exec(vm, ".")["output"])                        // "42 "
```

## API

- `eval(src)` -- the output of `src` on a fresh machine. Throws on any error.
- `run(src)` -- `exec(forth(), src)`.
- `run_with(src, opts)` -- `run` with options: `max_steps` (default
  1000000 interpreter steps) and `max_depth` (default 1024, for the data stack
  and the return stack).
- `forth()` -- a new machine.
- `exec(vm, src)` -- compile and run `src` on `vm`. Returns
  `{ok, output, stack, error, steps}`. The dictionary and the data stack carry
  over to the next `exec`; a compile error leaves `vm` as it was. On a run-time
  error, `output` holds what was printed before it.
- `words(vm)` -- every word `vm` knows: built-ins, compiler words, then user
  definitions in the order they were made.

## The language

- **Numbers:** Crush Ints (64-bit, overflow is an error). `/` and `mod`
  truncate toward zero; `2/` is a floor shift.
- **Arithmetic:** `+ - * / mod /mod negate abs min max 1+ 1- 2* 2/`
- **Stack:** `dup drop swap over rot -rot nip tuck 2dup 2drop 2swap 2over ?dup depth pick`
- **Comparison and logic:** `= <> < > <= >= 0= 0< 0> 0<> and or xor invert true false`
  (true is -1; `and or xor` are bitwise).
- **Output:** `. .s cr emit space spaces ." text"` (`.` prints a trailing
  space; `.s` prints `<depth> items`). The demo's one-word `."text"` form also
  works.
- **Definitions:** `: name ... ;`, `recurse`, `exit`. A name becomes visible at
  its `;`, so a redefinition can call the word it replaces. A definition can
  shadow a built-in.
- **Control flow:** `if else then`, `do ?do loop +loop leave unloop i j`,
  `begin until`, `begin again`, `begin while repeat`. These also work outside
  a definition.
- **Data:** `variable name` with `@ ! +!`, and `value constant name`.
- **Comments:** `( ... )` and `\` to the end of the line.
- Words are case-insensitive.

Errors name the line for compile problems (`line 3: unknown word: frob`,
`then without if`, `unfinished definition of sq (missing ;)`) and the word for
run-time ones (`stack underflow in +`, `division by zero in /`).

## Step quota

The Crush VM has its own step quota (1,000,000 by default), and one Forth step
costs many VM steps. Run programs that use this library with a higher
`--max-steps` (the tests use `--max-steps unlimited`).

## Tests

```sh
./run-tests.sh
```

Checks that `src/forth.crush` needs no capabilities, runs the unit tests (the
demo's five programs, every word, definitions and recursion, each loop form,
variables and constants, a machine across several `exec` calls, rollback on a
compile error, every error message, overflow and the limits) and
`crush-pkg check`. CI runs the same script on Crush 0.13.0.

## License

MIT OR Apache-2.0, at your option. See LICENSE-MIT and LICENSE-APACHE.
