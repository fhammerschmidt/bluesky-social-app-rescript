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
@module("@lingui/core/macro") external plural: (float, pluralOptions) => descriptor = "plural"
@module("@lingui/core/macro") external pluralText: (float, pluralOptions) => string = "plural"
@send external date: (i18n, Date.t) => string = "date"

@unboxed
type interpolation = Number(float) | Text(string)

// For a literal Lingui descriptor's message property, this tag preserves raw
// numeric placeholder expressions. The narrowly scoped Babel adapter unwraps
// it into the ordinary template literal that Lingui's macro expects.
@val @scope("String") external macroTemplate: taggedTemplate<interpolation, string> = "raw"
