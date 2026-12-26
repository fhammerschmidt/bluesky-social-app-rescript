type step = [
  | #notInstalled
  | #checkInstalled
  | #clipboard
  | #openUrl
  | #shareToPackage
  | #unsupported
  | #unknown
]

type errorConstructor
let \"OpenSharePlatformError": errorConstructor
type result = {copiedLink: bool}
type options = {paste: Nullable.t<bool>}
let needsPaste: ShareCatalogUi.id => bool
let hasPasteFallback: ShareCatalogUi.id => bool
let redactLink: (string, string) => string

let openSharePlatform: (
  ShareCatalogUi.id,
  ShareCatalogUi.content,
  Nullable.t<options>,
) => promise<result>

let errorStep: JsPromise.reason => step
