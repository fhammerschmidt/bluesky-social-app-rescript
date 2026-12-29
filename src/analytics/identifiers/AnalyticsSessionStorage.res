type subscription = {remove: unit => unit}
@module("#/storage") @scope("device") external getRaw: array<string> => option<string> = "getRaw"

@module("#/storage") @scope("device")
external subscribe: (array<string>, unit => unit) => subscription = "addOnValueChangedListener"

let cachedRaw = ref(None)
let needsRead = ref(true)
// MMKV synchronously invalidates local writes, deletes and clears. Keep this listener for the life of the module.
subscribe(["analyticsSession"], () => needsRead.contents = true)->ignore

let readRawSessionRecord = () => {
  if needsRead.contents {
    cachedRaw.contents = getRaw(["analyticsSession"])
    needsRead.contents = false
  }
  cachedRaw.contents
}
