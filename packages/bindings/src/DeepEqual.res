// Native comparison from the app's already pinned fast-deep-equal dependency.
@module("fast-deep-equal") external equal: ('a, 'a) => bool = "default"
