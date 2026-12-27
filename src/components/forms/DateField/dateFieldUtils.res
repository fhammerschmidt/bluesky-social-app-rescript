// Date-only selections represent UTC calendar dates.
let toSimpleDateString = (date: JsDate.value) => {
  let date = switch date {
  | Text(value) => Date.fromString(value)
  | Date(value) => value
  }
  Date.toISOString(date)->String.split("T")->Array.getUnsafe(0)
}

// Native selectable ranges use local calendar days, not UTC timestamps.
let toLocalMidnight = date => {
  let parts = toSimpleDateString(date)->String.split("-")->Array.map(JsValue.toNumber)
  JsDate.makeWithYMDNumeric(
    parts->Array.getUnsafe(0),
    parts->Array.getUnsafe(1) - 1.0,
    parts->Array.getUnsafe(2),
  )
}

// SwiftUI expects underscore-separated Locale identifiers.
let toAppleLocale = locale => locale->String.replaceRegExp(/-/g, "_")

let isEmpty = (value: JsDate.value) =>
  switch value {
  | Text("") => true
  | _ => false
  }

let nonempty = value => value->Option.filter(value => !isEmpty(value))

type utilities = {
  toSimpleDateString: JsDate.value => string,
  toLocalMidnight: JsDate.value => Date.t,
  toAppleLocale: string => string,
}

let utilities = {toSimpleDateString, toLocalMidnight, toAppleLocale}
