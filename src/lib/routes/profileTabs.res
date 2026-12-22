type profileTab = [#posts | #replies | #media | #videos | #feeds | #"starter-packs" | #lists]

@val external hasOwnProperty: (dict<'a>, string) => bool = "Object.prototype.hasOwnProperty.call"
@get_index external getIndex: (dict<Null.t<float>>, string) => Nullable.t<float> = ""

/** Resolve a profile tab index, falling back to the posts tab. */
let getProfileTabIndex = (tab: Nullable.t<string>, indexes: dict<Null.t<float>>, defaultIndex) =>
  switch tab {
  | Value(tab) if tab != "" && indexes->hasOwnProperty(tab) =>
    switch indexes->getIndex(tab) {
    | Value(index) => index
    | _ => defaultIndex
    }
  | _ => defaultIndex
  }
