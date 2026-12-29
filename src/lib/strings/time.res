let formatDateTime = (i18n, date, options: Lingui.intlDateOptions) => {
  let uses24hourClock =
    ExpoLocalization.getCalendars()
    ->Array.get(0)
    ->Option.flatMap(Nullable.toOption)
    ->Option.flatMap(calendar => calendar.uses24hourClock->Nullable.toOption)
  let options = switch uses24hourClock {
  | Some(uses24hourClock) => JsObject.copyWithOverrides(options, {Lingui.hour12: !uses24hourClock})
  | None => JsObject.copy(options)
  }
  Lingui.dateWithIntlOptions(i18n, date, options)
}

type dateStyle = [#short | #medium | #long | #full | #"dot separated"]
type timeStyle = [#short | #medium | #long | #full | #none]

let niceDate = (i18n, input, dateStyle: option<dateStyle>, timeStyle: option<timeStyle>) => {
  let timeStyle = switch timeStyle->Option.getOr(#short) {
  | #none => None
  | (#short | #medium | #long | #full) as style => Some(style)
  }
  let date = JsDate.fromTimeInput(input)
  switch dateStyle->Option.getOr(#long) {
  | #"dot separated" =>
    Lingui.translate(
      i18n,
      Lingui.msg({
        context: "date and time formatted like this: [time] · [date]",
        message: Lingui.macroTemplate`${Lingui.Text(
          formatDateTime(i18n, JsDate.DateObject(date), {timeStyle: ?timeStyle}),
        )} · ${Lingui.Text(Lingui.dateWithOptions(i18n, date, {dateStyle: #medium}))}`,
      }),
    )
  | (#short | #medium | #long | #full) as dateStyle =>
    switch timeStyle {
    | Some(timeStyle) => formatDateTime(i18n, JsDate.DateObject(date), {dateStyle, timeStyle})
    | None => Lingui.dateWithOptions(i18n, date, {dateStyle: dateStyle})
    }
  }
}

let getAge = birthDate => {
  let today = Date.make()
  let age = JsDate.getFullYearFloat(today) - JsDate.getFullYearFloat(birthDate)
  let months = JsDate.getMonthFloat(today) - JsDate.getMonthFloat(birthDate)
  if months < 0. || (months == 0. && JsDate.getDateFloat(today) < JsDate.getDateFloat(birthDate)) {
    age - 1.
  } else {
    age
  }
}

let getDateAgo = years => {
  let date = Date.make()
  JsDate.setFullYearFloat(date, JsDate.getFullYearFloat(date) - years)->ignore
  date
}

let simpleAreDatesEqual = (a, b) =>
  JsDate.getFullYearFloat(a) == JsDate.getFullYearFloat(b) &&
  JsDate.getMonthFloat(a) == JsDate.getMonthFloat(b) &&
  JsDate.getDateFloat(a) == JsDate.getDateFloat(b)
