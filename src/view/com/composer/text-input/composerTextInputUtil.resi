type linkFacetMatch = {rt: RichText.t, facet: RichText.facet}

let suggestLinkCardUri: (
  bool,
  Map.t<string, linkFacetMatch>,
  Map.t<string, linkFacetMatch>,
  Set.t<string>,
) => option<string>
