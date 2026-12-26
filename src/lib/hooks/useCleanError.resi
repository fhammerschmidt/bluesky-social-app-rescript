type cleanedError = {raw: option<string>, clean: option<string>}
let useCleanError: unit => JsPromise.reason => cleanedError

let rawMessage: (JsPromise.reason, cleanedError) => unknown
let cleanMessage: (JsPromise.reason, cleanedError) => unknown
