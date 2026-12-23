// A direct setter for an optional string-valued polymorphic variant.
// Unlike a general value setter, this cannot mistake a function for an updater.
@module("react")
external useOptionalVariantState: option<[> ] as 'a> => (option<'a>, option<'a> => unit) =
  "useState"
