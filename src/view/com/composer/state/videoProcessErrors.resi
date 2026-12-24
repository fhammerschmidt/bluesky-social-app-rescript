let getCompressErrorMessage: (Bindings.JsPromise.reason, Bindings.Lingui.i18n) => Null.t<string>
let getUploadErrorMessage: (Bindings.JsPromise.reason, Bindings.Lingui.i18n) => Null.t<string>

let getProcessingErrorMessage: (
  Nullable.t<string>,
  Nullable.t<string>,
  Bindings.Lingui.i18n,
) => string
