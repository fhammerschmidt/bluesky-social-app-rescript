// The current application mutation queue owns native Promise/abort ordering.
type options<'state> = {
  initialState: 'state,
  runMutation: ('state, bool) => promise<'state>,
  onSuccess: 'state => unit,
}

@module("#/lib/hooks/useToggleMutationQueue")
external useToggleMutationQueue: options<'state> => bool => promise<'state> =
  "useToggleMutationQueue"
