type profileTab = [#posts | #replies | #media | #videos | #feeds | #"starter-packs" | #lists]

let getProfileTabIndex: (Nullable.t<string>, dict<Null.t<float>>, float) => float
