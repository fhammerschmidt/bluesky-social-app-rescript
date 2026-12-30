@module("#/storage") @scope("device") external getRaw: array<string> => option<string> = "getRaw"
// Read through; MMKV only notifies local writes, not another tab.
let readRawSessionRecord = () => getRaw(["analyticsSession"])
