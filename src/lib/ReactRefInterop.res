// The app's existing ref merger returns a React 19 cleanup-capable callback.
@module("#/lib/merge-refs")
external mergeRefs: array<Bindings.ReactRef.t<'a>> => Bindings.ReactRef.callback<'a> = "mergeRefs"
