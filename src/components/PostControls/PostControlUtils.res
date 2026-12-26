@get
external quotedAuthor: LexiconBindings.quotedRecord => Nullable.t<ProfileModeration.view> = "author"

let isPostLoggedInOnly = post => {
  // Match the eager pair: retrieving the quoted record is not conditional on
  // the first author's label, though label traversal itself short circuits.
  let author = PostModeration.author(post)
  let quotedAuthor = switch UseCanSharePostImage.getQuotedRecord(post) {
  | Nullable.Value(record) => quotedAuthor(record)
  | _ => Nullable.undefined
  }
  [Nullable.make(author), quotedAuthor]->Array.some(author =>
    switch author {
    | Nullable.Value(author) =>
      switch ProfileModeration.labels(author) {
      | Nullable.Value(labels) =>
        JsArray.some(labels, label => label.ProfileModeration.value == "!no-unauthenticated")
      | _ => false
      }
    | _ => false
    }
  )
}

let useFormatPostStatCount = () => {
  let {i18n} = Lingui.useLingui()
  React.useCallback1(postStatCount =>
    Lingui.numberCompactTrunc(
      i18n,
      postStatCount,
      {
        notation: #compact,
        maximumFractionDigits: postStatCount >= 10000.0 ? 0 : 1,
        roundingMode: #trunc,
      },
    )
  , [i18n])
}
