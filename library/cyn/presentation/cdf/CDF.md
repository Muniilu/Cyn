# CDF Documentation

CDF stands for "Cyn Data Format", it's a direct port of Cynlib itself made to work standalone on thlib using the lstg interface.

To parse CDF files, load `init.lua` and `parser.lua` from the CDF library. The writer API is provided by `writer.lua`. `path.lua` is also required by the library modules.
In core.lua you will need to include this code:
```lua
require("lib.cdf")
require("i18n")
```
Only include the i18n if you want to use the i18n layer.

In CDF, indentation doesn't matter

## Capabilities of CDF
### Blocks
Main building block of CDF.

They're built like this: `Type:name (`...`)`. They can be nested.

Blocks can also be the values of properties, like so: `key: Type:name (`...`)`. Property keys containing blocks must start with a lowercase letter or underscore.

The `:name` part is an optional id for this block.

The parser also recognizes function blocks of the form `function name(arg1, arg2) (`...`)`. Non-empty body lines are trimmed and stored as text; they are not parsed as CDF properties.

### Properties

Simple enough, properties are simple values you can put at the root of a file or inside a block.

They're built like so: `key: value`. Property keys may contain letters, digits, underscores, and dots, and must start with a letter or underscore.

### Value types
 
A property's value is cast automatically based on its shape:
 
- booleans (`true`/`false`) and numbers (anything `tonumber()` accepts).
- quoted strings (`"quoted text"`). The parser removes the surrounding quotes; it does not interpret escape sequences.
- arrays (`[item, item, item]`), split on commas outside quotes and cast item by item. Empty arrays are supported.
- multiline strings, starting with `"""` after the property colon and ending at a later line containing `"""`. The intervening lines are joined with `\n`.
- Lua call expressions shaped like `identifier(...)` or `identifier.path(...)`. These are kept as `{ __lua_expr = "..." }`; the parser does not evaluate them.

Anything else not specified here is parsed as a raw string. References inside strings are resolved after parsing. interpolated values are converted to strings.

The parser is available through `cyn.presentation.cdf.parser`. `parser.parse_string(content, current_path, import_cache)` parses text; `current_path` is used to resolve imports. `parser.parse_file(file_path, import_cache)` reads and parses a file. Parse and import errors raise Lua errors. `parse_file` returns `nil, error` if the file cannot be opened.

### Comments

Comments are written using `//` or `--`. Can either be on their own lines or at the end of an expression/line. Comment markers inside quoted strings are ignored by the parser.

There is currently no multiline comments.

### References

Inside string values (and full properties values), you can reference other values.

References are resolved after the whole file is parsed (not during), so order in which you define your referenced values is not important.

These are the different types of references:
- `{key}`. The current block's own properties.
- `{.key}`. One level up the ancestor chain. `{..key}` two levels up and so on (based on the number of dots. N dots is N ancestors up).
- `{#id.key}`. Looks up a block anywhere in the file by it's `:name` id then reads its key.
- `{Alias.Type.key}`. Looks up `key` in a block imported through `@import ... as Alias`.

References can also be used as an entire property value. A whole-value `#id.key` or `Alias.Type.key` reference can resolve to the referenced value directly; references interpolated into a string are converted to text.

Exemple: `key: #someId.someKey`.

If a reference can't be resolved, it's left in place as `{unresolved:...}` instead of erroring.

### Imports

```
@import <path/to/file> as Alias
```

Loads another CDF file (relative to the current file's directory) and indexes its top-level blocks by their `Type` under `Alias` so they can be referenced as `Alias.Type.key` or used as extensions targets.

The alias is optional and defaults to the last path segment of the import path.

The parser appends `.cdf` to the import path, so omit the extension.

Circular imports are detected and raise errors.

### Inheritance (`extends`)

A block can inherit fields from another block by adding `| target` after its header. Targets can be a same-file id (`#id`) or an imported block (`Alias.Type`).

Example:
```
Type:name | #otherId (...)
```
or
```
Type:name | Alias.Type (...)
```

When the block closes, public fields present on the target but missing on the block are copied over. Underscore-prefixed fields and `extends` are not copied.

Shorthand: a block type without a `:name`, such as `Alias.Type (...)`, extends the matching imported block when used inside another block or as a property value.

### Shadow blocks

An unnamed, non-extending, dotted-type block placed at the root of a file (`Alias.Type (...)`) doesn't create a new block.

Instead, it patches the imported block of that type in the `Alias` namespace, overriding or adding the fields it defines. Later references to that namespace see the patched block.

### Functions

The parser accepts `function name(args) (` followed by body lines and a closing `)`. It records the function name, whitespace- or comma-separated argument names, and non-empty trimmed body lines; it does not execute or parse the body. The writer does not serialize function blocks.

### Errors

The parser will raise lua errors with line numbers for:
- Malformed block header
- Malformed property
- Duplicate block id (`:name`), including the line where it was first defined
- A file that ends before all open blocks are closed
- An unmatched closing `)`
- Circular imports
- An `extends` target that cannot be found

---

## CDF writer

`cyn.presentation.cdf.writer.write(blocks)` serializes either one block table or an array of top-level block tables to CDF text. A block table uses `_type` for its type, optional `_name` for its id, optional `_extends` for its inheritance target, numeric entries for child blocks, and other non-underscore keys for properties. Underscore-prefixed metadata is not written.

Properties are emitted in the order listed by optional `_order`, followed by remaining property keys in alphabetical order. Child blocks are emitted before properties. The writer validates block types, names, keys, and supported value shapes and raises an error when the input cannot be represented in CDF. Underscore-prefixed keys are reserved for writer metadata and are omitted.

Supported property values are strings, numbers, booleans, dense arrays, nested block tables, and the reference/raw-expression sentinels below. Arrays can contain strings, numbers, booleans, and sentinel values, but not nested arrays or blocks. The parser does not resolve `#id.key` or `Alias.Type.key` references inside arrays; those are read as strings. Strings containing a newline or a double quote are written as multiline strings, except inside arrays where they are rejected. A multiline string containing `"""` is also rejected because it would close the CDF value early.

Use the constructors to write values that need special CDF syntax:

```lua
local block = {
    _type = "Example",
    expression = writer.raw("lstg.Color(255, 255, 255, 255)"),
    reference = writer.idref("someId", "someKey"),
    imported = writer.nsref("Alias", "Type", "someKey"),
}
local text = writer.write(block)
```

`writer.write_file(relative_path, blocks)` writes the serialized text to `relative_path .. ".cdf"`. It returns `true` on success, or `nil, error` if serialization or file opening fails.

---

## `lstg.cdf` API

The layer that loads and queries CDF files.

### `lstg.cdf.load_file(relative_path)`

Parses `relative_path .. ".cdf"` and caches the result in `lstg.cdf.loaded_files`. Repeated calls with the same path return the cached table.
 
Returns a file container:
```lua
{
    data = <parsed root array>,
    _map = <name -> block, for every named block in the file, recursive>,
}
```
 
If the file fails to parse, and error happens but doesn't crash. It prints the error and returns an empty container.

### `lstg.cdf.get_block(relative_path, id_or_index)`

Fetches a single block from a loaded file. `id_or_index` can be:
- A **table** of indices. Walks `data` step by step, numeric index at a time. Effectively pathing.
- A **number**. `data[n]`
- A **string**. First checked against `_map`. If not found, split on `/` and navigate segment by segment. Matching each segment with a block's `_name` or `Type`/`Type:name`

Returns `nil` if nothing matches.

### `lstg.cdf.get_path(relative_path, type_path)`

Same as the string form of `get_block`. `type_path` is a `/`-separated string.

### `lstg.cdf.cast(block, class_or_obj)`

Copies every non-underscore-prefixed keys from `block` on a target:
- If `class_or_obj` is a function, it's called to instantiate the target (exemple: init functions)
- If it's a table, fields are **copied** on it directly.
- If it's `nil`, a new table is created.

You can use this for lstg.Color() with `lstg.cdf.cast(block, lstg.Color)` and an array of ARGB values for example.

### `lstg.cdf.cache_key(relative_path, block_id, key)`
 
Builds the string key used by `lstg.cdf.cached_strings`. Formatted as `"path|block_id|key"`.
 
> Note: `block_id` is passed through `tostring`. If you cache using a table path, two different table instances with the same contents will **not** produce the same cache key.

---

## i18n layer

Global i18n interface is a thin wrapper around `lstg.cdf` for localization purposed.

Every path passed in gets prefixed with `data/i18n/<current_lang>` before hitting the CDF loader/parser.

So, localized files should live under that folder structure, one subfolder per lang.

> Note: i18n should **NOT** live in the `lib/` folder. It should be at the same level.

### `i18n.supported_langs`

White-list of supported language codes. You need to fill this yourself for your game.

It's a safety system that avoids misusing the rest of the API.

### `i18n.set_lang(lang_code)`

Switches the active language.

- Errors if `lang_code` is not supported in `supported_langs`.
- No-ops if it's already the current language
- Otherwise, sets `current_lang`, clears every cached file and cached strings whose key starts with `data/i18n/` then forces a lua vm garbage collection step.

> Note: Called once at the bottom of the module with `"en"` as the default. Be aware that this will crash if you don't have a `"en"` folder defined in your i18n folder.

### `i18n.load_file(relative_path)`
 
Loads `data/i18n/<current_lang>/<relative_path>.cdf` through `lstg.cdf.load_file`.

### `i18n.get(relative_path, block_id, key, ...)`

Main entry point for pulling localized strings. This is the function you'll want to use.

1. Looks up `(prefixed path, block_id, key)` in `i18n.cdf.cached_strings`
2. On a cache issue or miss, loads the block via `lstg.cdf.get_block` and reads `key` off it. Then caches the raw unformatted string.
3. If a block or key is missing, returns a placeholder string: `"[path -> block_id.key missing]"` instead of raising an error.
4. If extra arguments are passed, the string is run through `string.format(str, ...)` on every call. The formatted result is NOT cached, only the raw string is.

`block_id` follows the same rules as `lstg.cdf.get_block`: a name, a numeric index, or an index-path table.

### `i18n.get_path(relative_path, block_id)`

Same as `lstg.cdf.get_path` but passes the language-prefixed path.