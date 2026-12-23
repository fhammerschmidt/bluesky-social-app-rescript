module Lingui = Bindings.Lingui

@unboxed
type dateInput = Number(float) | Text(string) | Date(Date.t)

@new external makeDate: dateInput => Date.t = "Date"
@module("date-fns") external differenceInSeconds: (Date.t, Date.t) => float = "differenceInSeconds"

type dateDiffFormat = [#long | #short]
type dateDiffUnit = [#now | #second | #minute | #hour | #day | #month]
type rounding = [#up | #down]
type dateDiff = {value: float, unit: dateDiffUnit, earlier: Date.t, later: Date.t}
type futureOptions = {future?: bool}
type callbackOptions = {format?: dateDiffFormat}
type formatOptions = {diff: dateDiff, format?: dateDiffFormat, i18n: Lingui.i18n}

let now = 5.0
let minute = 60.0
let hour = minute *. 60.0
let day = hour *. 24.0
let month30 = day *. 30.0

/**
 * Returns the difference between earlier and later dates.
 *
 * Months are exactly 30 days, reversed dates return now,
 * and values round down unless explicitly requested otherwise.
 */
let dateDiff = (earlier, later, rounding) => {
  let round = rounding->Option.getOr(#down) == #up ? Math.ceil : Math.floor
  let e = makeDate(earlier)
  let l = makeDate(later)
  let diffSeconds = differenceInSeconds(l, e)
  let (value, unit) = if diffSeconds < now {
    (0.0, #now)
  } else if diffSeconds < minute {
    (diffSeconds, #second)
  } else if diffSeconds < hour {
    (round(diffSeconds /. minute), #minute)
  } else if diffSeconds < day {
    (round(diffSeconds /. hour), #hour)
  } else if diffSeconds < month30 {
    (round(diffSeconds /. day), #day)
  } else {
    (round(diffSeconds /. month30), #month)
  }
  {value, unit, earlier: e, later: l}
}

/** Formats the date difference as a natural language string. */
let formatDateDiff = options => {
  let diff = options.diff
  let format = options.format
  let i18n = options.i18n
  let long = format->Option.getOr(#short) == #long
  switch diff.unit {
  | #now => i18n->Lingui.translate(Lingui.msg({message: "now"}))
  | #second =>
    long
      ? i18n->Lingui.translate(Lingui.plural(diff.value, {one: "# second", other: "# seconds"}))
      : i18n->Lingui.translate(
          Lingui.defineMessage({
            message: Lingui.macroTemplate`${Lingui.Number(diff.value)}s`,
            comment: "How many seconds have passed, displayed in a narrow form",
          }),
        )
  | #minute =>
    long
      ? i18n->Lingui.translate(Lingui.plural(diff.value, {one: "# minute", other: "# minutes"}))
      : i18n->Lingui.translate(
          Lingui.defineMessage({
            message: Lingui.macroTemplate`${Lingui.Number(diff.value)}m`,
            comment: "How many minutes have passed, displayed in a narrow form",
          }),
        )
  | #hour =>
    long
      ? i18n->Lingui.translate(Lingui.plural(diff.value, {one: "# hour", other: "# hours"}))
      : i18n->Lingui.translate(
          Lingui.defineMessage({
            message: Lingui.macroTemplate`${Lingui.Number(diff.value)}h`,
            comment: "How many hours have passed, displayed in a narrow form",
          }),
        )
  | #day =>
    long
      ? i18n->Lingui.translate(Lingui.plural(diff.value, {one: "# day", other: "# days"}))
      : i18n->Lingui.translate(
          Lingui.defineMessage({
            message: Lingui.macroTemplate`${Lingui.Number(diff.value)}d`,
            comment: "How many days have passed, displayed in a narrow form",
          }),
        )
  | #month =>
    if diff.value < 12.0 {
      long
        ? i18n->Lingui.translate(Lingui.plural(diff.value, {one: "# month", other: "# months"}))
        : i18n->Lingui.translate(
            Lingui.defineMessage({
              message: Lingui.pluralText(diff.value, {one: "#mo", other: "#mo"}),
              comment: "How many months have passed, displayed in a narrow form",
            }),
          )
    } else {
      i18n->Lingui.date(makeDate(Date(diff.earlier)))
    }
  }
}

let useGetTimeAgo = (options: option<futureOptions>) => {
  let future = options->Option.flatMap(option => option.future)->Option.getOr(false)
  let i18n = Lingui.useLingui().i18n
  React.useCallback2((earlier, later, options: Nullable.t<callbackOptions>) => {
    let diff = dateDiff(earlier, later, Some(future ? #up : #down))
    formatDateDiff({
      diff,
      i18n,
      format: ?(options->Nullable.toOption->Option.flatMap(option => option.format)),
    })
  }, (i18n, future))
}

/** Formats the time since a timestamp as a phrase, e.g. "7m ago". */
let formatTimeAgo = (i18n, timestamp) => {
  let diff = dateDiff(Text(timestamp), Number(Date.now()), None)
  let formatted = formatDateDiff({diff, i18n})
  if diff.unit == #now || (diff.unit == #month && diff.value >= 12.0) {
    formatted
  } else {
    i18n->Lingui.translate(
      Lingui.defineMessage({
        message: `${formatted} ago`,
        comment: "How long ago something happened, e.g. \"7m ago\". The time is already abbreviated and translated.",
      }),
    )
  }
}
