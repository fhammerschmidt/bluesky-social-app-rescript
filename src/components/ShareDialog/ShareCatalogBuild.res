// This Node-only build command is never imported by the application.
@module("node:fs") external readUtf8: (string, @as("utf8") _) => string = "readFileSync"
@module("node:fs") external exists: string => bool = "existsSync"
@module("node:fs") external writeUtf8: (string, string) => unit = "writeFileSync"
@module("node:process") external argv: array<string> = "argv"
let path = "src/components/ShareDialog/native-queries.json"
let generated = JsObject.stringifyPretty(Catalog.getNativeQueries(), 2) ++ "\n"

if argv->Array.includes("--write") {
  writeUtf8(path, generated)
} else if !exists(path) || readUtf8(path) != generated {
  JsExn.throw(
    JsError.make(
      "Share platform native queries are stale. Run pnpm share-catalog:generate and commit the updated JSON.",
    ),
  )
}
