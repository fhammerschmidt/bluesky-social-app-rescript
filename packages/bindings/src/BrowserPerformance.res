type memory = {usedJSHeapSize: float, jsHeapSizeLimit: float}
@val @scope("performance") external memory: Nullable.t<memory> = "memory"
@val external globalObject: unknown = "globalThis"
let supportsObserver = () => globalObject->JsObject.hasProperty("PerformanceObserver")
type observer
type entry = {duration: float}
type entryList
@new external makeObserver: (entryList => unit) => observer = "PerformanceObserver"
@send external entries: entryList => array<entry> = "getEntries"
type options = {@as("type") kind: [#longtask]}
@send external observe: (observer, options) => unit = "observe"
@send external disconnect: observer => unit = "disconnect"
