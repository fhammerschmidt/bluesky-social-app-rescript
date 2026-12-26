// Native Set accepts a nullish iterable as an empty collection.
@new external fromNullableArray: Nullable.t<array<'a>> => Set.t<'a> = "Set"

@send external addReturningSet: (Set.t<'a>, 'a) => Set.t<'a> = "add"
@new external copy: Set.t<'a> => Set.t<'a> = "Set"
