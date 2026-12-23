@unboxed
type dateInput = Number(float) | Text(string) | Date(Date.t)

type dateDiffFormat = [#long | #short]
type dateDiffUnit = [#now | #second | #minute | #hour | #day | #month]
type rounding = [#up | #down]
type dateDiff = {value: float, unit: dateDiffUnit, earlier: Date.t, later: Date.t}
type futureOptions = {future?: bool}
type callbackOptions = {format?: dateDiffFormat}
type formatOptions = {diff: dateDiff, format?: dateDiffFormat, i18n: Bindings.Lingui.i18n}
let dateDiff: (dateInput, dateInput, option<rounding>) => dateDiff
let formatDateDiff: formatOptions => string

let useGetTimeAgo: option<futureOptions> => (
  dateInput,
  dateInput,
  Nullable.t<callbackOptions>,
) => string

let formatTimeAgo: (Bindings.Lingui.i18n, string) => string
