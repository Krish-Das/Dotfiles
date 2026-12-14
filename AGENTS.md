# AGENTS.md

## Object keys: do NOT wrap in quotes

This is QML/JavaScript, not JSON. Write object keys as bare identifiers:

```qml
// correct
list.unshift({
  id: o.hash,
  type: o.type,
  text: o.text || "",
  time: Date.now()
})

// wrong
list.unshift({
  "id": o.hash,
  "type": o.type,
  "text": o.text || "",
  "time": Date.now()
})
```

Same for property values that are identifiers/enums, e.g. `k: "Type"` (key `k`, not `"k"`).

Only quote a key when it is a **syntax error** otherwise — i.e. it is not a
valid identifier (contains spaces, dashes, starts with a digit, or is a
reserved word). In that case quoting is required.

Do not reformat existing code to add quotes. When editing, keep keys bare.

## Formatting

- Format QML with `qmlformat -i <files>` (config in `.qmlformat.ini`).
- 2-space indent, no tabs.
