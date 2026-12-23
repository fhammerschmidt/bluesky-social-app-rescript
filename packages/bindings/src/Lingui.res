type i18n
type descriptor
type message = {message: string, context?: string, comment?: string, id?: string}

@module("@lingui/core") external global: i18n = "i18n"
@send external translate: (i18n, descriptor) => string = "_"

// The app's Babel adapter and Lingui extractor expand these direct macro
// invocations at build time, preserving Lingui's established message IDs.
@module("@lingui/core/macro") external msg: message => descriptor = "msg"
@module("@lingui/core/macro") external t: taggedTemplate<string, string> = "t"
