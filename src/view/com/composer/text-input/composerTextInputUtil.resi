type linkFacetMatch = {rt: Bindings.RichText.t, facet: Bindings.RichText.facet}

let suggestLinkCardUri: (
  bool,
  Map.t<string, linkFacetMatch>,
  Map.t<string, linkFacetMatch>,
  Set.t<string>,
) => option<string>
