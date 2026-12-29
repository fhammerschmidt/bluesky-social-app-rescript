let saveToDevice: (string, string, string) => promise<bool>

@module("#/lib/strings/errors")
external isCancelledError: JsPromise.reason => bool = "isCancelledError"
