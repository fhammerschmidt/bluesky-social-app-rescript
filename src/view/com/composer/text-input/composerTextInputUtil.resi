type linkFacetMatch = {rt: SdkRichText.t, facet: SdkRichText.facet}

let suggestLinkCardUri: (
  bool,
  Map.t<string, linkFacetMatch>,
  Map.t<string, linkFacetMatch>,
  Set.t<string>,
) => option<string>
