type i18n
type descriptor
type message = {message: string, context?: string, comment?: string, id?: string}

@module("@lingui/core") external global: i18n = "i18n"
@send external translate: (i18n, descriptor) => string = "_"

// The app's Babel adapter and Lingui extractor expand these direct macro
// invocations at build time, preserving Lingui's established message IDs.
@module("@lingui/core/macro") external msg: message => descriptor = "msg"
@module("@lingui/core/macro") external t: taggedTemplate<string, string> = "t"

type hookResult = {i18n: i18n, @as("_") translate: descriptor => string}
@module("@lingui/react") external useLingui: unit => hookResult = "useLingui"

@module("@lingui/core/macro") external defineMessage: message => descriptor = "defineMessage"
type pluralOptions = {one: string, other: string}

@unboxed type pluralInput = NumericCount(float) | StringCount(string)

@module("@lingui/core/macro")
external pluralCount: (pluralInput, pluralOptions) => string = "plural"

@module("@lingui/core/macro") external plural: (float, pluralOptions) => descriptor = "plural"
@module("@lingui/core/macro") external pluralText: (float, pluralOptions) => string = "plural"
@send external date: (i18n, Date.t) => string = "date"

@unboxed
type interpolation = Number(float) | Text(string)

// For a literal Lingui descriptor's message property, this tag preserves raw
// numeric placeholder expressions. The narrowly scoped Babel adapter unwraps
// it into the ordinary template literal that Lingui's macro expects.
@val @scope("String") external macroTemplate: taggedTemplate<interpolation, string> = "raw"

@module("@lingui/core/macro") external msgTag: taggedTemplate<interpolation, descriptor> = "msg"

@module("@lingui/core/macro")
external optionalTextMsgTag: taggedTemplate<option<string>, descriptor> = "msg"

// The descriptor macros emit the same id/message/values that the JSX
// macro passes to Lingui's runtime Trans component.
@module("@lingui/react") external transComponent: React.component<descriptor> = "Trans"
let trans = descriptor => React.jsx(transComponent, descriptor)

@get external id: descriptor => string = "id"
@get external message: descriptor => option<string> = "message"
@get external values: descriptor => option<dict<unknown>> = "values"

type transProps = {
  id: string,
  message?: string,
  values?: dict<unknown>,
  components: dict<React.element>,
}

@module("@lingui/react") external richTransComponent: React.component<transProps> = "Trans"

let transWithComponents = (descriptor, components) =>
  React.jsx(
    richTransComponent,
    {
      id: id(descriptor),
      message: ?message(descriptor),
      values: ?values(descriptor),
      components,
    },
  )

// Like macroTemplate, this preserves JSX-valued interpolation expressions for
// the existing macro adapter instead of coercing React elements to strings.
@unboxed
type elementInterpolation = Element(React.element)

@val @scope("String")
external macroElementTemplate: taggedTemplate<elementInterpolation, string> = "raw"

// Some plural descriptors intentionally specify only the fallback category.
type pluralOther = {other: string}

@module("@lingui/core/macro")
external pluralOtherText: (float, pluralOther) => string = "plural"

@send external number: (i18n, float) => string = "number"

type compactUnitOptions = {notation: [#compact], style: [#unit], unit: string}
@send external numberWithUnit: (i18n, float, compactUnitOptions) => string = "number"

@get external locale: i18n => string = "locale"

type dateOptions = {dateStyle: [#short | #medium | #long | #full]}
@send external dateWithOptions: (i18n, Date.t, dateOptions) => string = "date"

type dateTimeOptions = {
  dateStyle: [#short | #medium | #long | #full],
  timeStyle: [#short | #medium | #long | #full],
}

@send external dateTimeWithOptions: (i18n, Date.t, dateTimeOptions) => string = "date"

type percentOptions = {style: [#percent]}
@send external numberPercent: (i18n, float, percentOptions) => string = "number"

// Native optional numeric interpolation, including an absent count, inside literal macro messages.
@val @scope("String")
external optionalNumericMacroTemplate: taggedTemplate<option<float>, string> = "raw"

@module("@lingui/core/macro")
external nullableTextMsgTag: taggedTemplate<Nullable.t<string>, descriptor> = "msg"

type datePartsOptions = {month: [#short | #long], day: [#numeric], year: option<[#numeric]>}
@send external dateWithParts: (i18n, Date.t, datePartsOptions) => string = "date"

// Post counters truncate compact values instead of rounding up.
type compactTruncOptions = {
  notation: [#compact],
  maximumFractionDigits: int,
  roundingMode: [#trunc],
}

@send external numberCompactTrunc: (i18n, float, compactTruncOptions) => string = "number"

type timezoneOptions = {timeZone: [#UTC]}
@send external dateInTimezone: (i18n, JsDate.value, timezoneOptions) => string = "date"

type zeroPluralOptions = {@as("=0") zero: string, one: string, other: string}

@module("@lingui/core/macro")
external pluralWithZero: (float, zeroPluralOptions) => string = "plural"

// Compiled catalog data is opaque to the application.
type messages
type activation = {locale: string, messages: messages}
@send external loadAndActivate: (i18n, activation) => unit = "loadAndActivate"
@send external load: (i18n, string, messages) => unit = "load"
@send external activate: (i18n, string) => unit = "activate"

module Provider = {
  type props = {i18n: i18n, children: React.element}
  @module("@lingui/react") external make: React.component<props> = "I18nProvider"
}

type formatStyle = [#short | #medium | #long | #full]
type formatField = [#numeric | #"2-digit"]

// Native Intl.DateTimeFormatOptions. Unknown future fields survive the
// shallow native copy at the actual formatting boundary.
type intlDateOptions = {
  dateStyle?: formatStyle,
  timeStyle?: formatStyle,
  hour?: formatField,
  minute?: formatField,
  second?: formatField,
  year?: formatField,
  day?: formatField,
  month?: [#numeric | #"2-digit" | #long | #short | #narrow],
  weekday?: [#long | #short | #narrow],
  era?: [#long | #short | #narrow],
  hour12?: bool,
  hourCycle?: [#h11 | #h12 | #h23 | #h24],
  timeZone?: string,
  timeZoneName?: [#short | #long | #shortOffset | #longOffset | #shortGeneric | #longGeneric],
  calendar?: string,
  numberingSystem?: string,
  localeMatcher?: [#lookup | #"best fit"],
  formatMatcher?: [#basic | #"best fit"],
  dayPeriod?: [#narrow | #short | #long],
  fractionalSecondDigits?: int,
}

@send external dateWithIntlOptions: (i18n, JsDate.timeInput, intlDateOptions) => string = "date"
