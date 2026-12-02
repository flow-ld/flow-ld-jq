# flow-ld-jq

Standard jq library for Flow-LD.

A [jq](https://jqlang.github.io/jq/) library for writing the jq filters of
[Flow-LD](https://github.com/flow-ld/flow-ld-spec) flows, and for writing flows
in jq. It resolves paths against the filter's directory, reads named inputs of
any size, and provides constructors for flows.

It works with any Flow-LD engine implementing the specification from version
0.4, because it only relies on the **filter context** that the specification
defines: `$ARGS.named.__flow_ld`, holding the filter's base directory and all
the named inputs.

## Installation and use

With [jqpm](https://github.com/miguel76/jqpm), in the project that holds your
flows:

```bash
jqpm add flow-ld/flow-ld-jq@^0.4.0
```

Filters then import it as:

```jq
import "flow-ld/flow-ld-jq" as fl;
```

and the engine must have `jq_modules` on the jq search path of the filters,
e.g. with [`flow-ld-shell`](https://github.com/flow-ld/flow-ld-shell):

```bash
jqpm exec flow-ld flow.json          # jqpm sets JQ_LIBRARY_PATH to jq_modules
flow-ld -L jq_modules flow.json      # or explicitly
```

Importing it (rather than including it) is recommended, so that the uses of
its functions are visible as such (`fl::shell(...)`), and so that the
constructor `error(e)` doesn't shadow jq's builtin `error/1`.

## Functions

### Paths and named inputs

| Function | Result |
|---|---|
| `resolve_file`, `resolve_file(path)` | the absolute path of `path` (or of the input), relative to the directory of the filter's file (or the base of the Jq, for a `filter_code`) |
| `named_input(name)` | the value of the named input `name`; an error if there is none |

### Flow constructors

Functions returning flows, for filters that compute flows to run with Exec.
Their arguments are flows, values or paths; the paths they put in the flows
are resolved with `resolve_file`, so that the flows can be executed anywhere.

| Function | Flow |
|---|---|
| `constant(data)` | `{"type": "Constant", "data": data}` |
| `identity` | `{"type": "Identity"}` |
| `get(id)` | `{"type": "Get", "input_id": id}` |
| `error(e)` | `{"type": "Error", "error": e}` |
| `cascade(flows)` | `{"type": "Cascade", "subflows": flows}` |
| `sequence(flows)` | `{"type": "Sequence", "subflows": flows}` |
| `parallel(flows)`, `parallel(flows; preserve_order)` | `{"type": "Parallel", ...}` |
| `let(assign; flow)` | `{"type": "Let", "assign": assign, "subflow": flow}` |
| `if_then_else(c; t; e)`, `if_then(c; t)` | `{"type": "If", ...}` |
| `switch(cases; default)`, `switch(cases)` | `{"type": "Switch", ...}`, `cases` being an array of `{when, do}` |
| `try_catch(flow; handler)` | `{"type": "Try", ...}` |
| `for_each(flow)`, `for_each(flow; parallel; preserve_order)` | `{"type": "ForEach", ...}` |
| `loop(condition; flow)` | `{"type": "Loop", ...}` |
| `shell(cmd)`, `shell(cmd; options)` | `{"type": "Shell", "cmd": cmd}`, plus the fields in `options` (`input_format`, `format`) |
| `fetch`, `fetch(path)`, `fetch(path; options)` | `{"type": "Fetch", ...}` |
| `make_file`, `make_file(path)`, `make_file(path; options)` | `{"type": "MakeFile", ...}` |
| `jq_ref(path)` | `{"type": "Jq", "filter_ref": path}` |
| `jq_code(code)` | `{"type": "Jq", "filter_code": code}` |
| `exec`, `exec_ref(path)`, `exec_flow(flow)` | `{"type": "Exec", ...}` |

(`if`, `try` and `foreach` are jq keywords, hence the names `if_then_else`,
`try_catch` and `for_each`.)

## Example

A filter computing a flow, to be run with an `Exec`:

```jq
import "flow-ld/flow-ld-jq" as fl;
fl::cascade([
    fl::fetch("./data.json"),          # paths are made absolute
    fl::for_each(fl::jq_ref("./item.jq"); true; true)
])
```

## Tests

The tests (`tests/cases.json`) run flows whose filters use the library, with
the conformance runner of [`flow-ld-spec`](https://github.com/flow-ld/flow-ld-spec)
and an engine. The library must be on the search path as `flow-ld/flow-ld-jq`:

```bash
mkdir -p ../jq_modules/flow-ld && ln -s "$PWD" ../jq_modules/flow-ld/flow-ld-jq
FLOW_LD=/path/to/flow-ld JQ_LIBRARY_PATH="$PWD/../jq_modules" FLOW_LD_CASES="$PWD/tests" \
    /path/to/flow-ld-spec/tests/run.sh
```

CI does the same with `flow-ld-spec` at `SPEC_VERSION` and the `main` branch
of `flow-ld-shell`.

## Versions

The library's minor version follows the specification version it targets
(0.4.x for Flow-LD 0.4). Flow-LD is at 0.x versions: until 1.0, any version
may change incompatibly.

## History

The library was part of the specification and of the engine (as `"async-jq"`,
then `"flow-ld"`) up to version 0.3. In 0.4 it moved here, with its history,
and is imported as `"flow-ld/flow-ld-jq"`.

## License

MIT, see [`LICENSE`](LICENSE).
