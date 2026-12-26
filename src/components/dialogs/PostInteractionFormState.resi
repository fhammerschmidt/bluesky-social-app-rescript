type result = {
  quotesEnabled: bool,
  onChangeQuotesEnabled: bool => unit,
  noOneCanReply: bool,
  everyoneCanReply: bool,
  numberOfListsSelected: float,
  toggleGroupValues: array<string>,
  toggleGroupOnChange: array<string> => unit,
}

let useFormState: (
  PostgatePolicy.record,
  PostgatePolicy.record => unit,
  array<ThreadgateTypes.setting>,
  array<ThreadgateTypes.setting> => unit,
) => result
