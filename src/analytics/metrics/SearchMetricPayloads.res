type searchQuery = {source: [#typed | #history | #autocomplete], filterCount: float}

type searchResultsLoaded = {
  tab: [#top | #latest | #people | #feeds | #starterPacks],
  initialCount: float,
}

type searchResultPress = {
  tab?: [#top | #latest | #people | #feeds | #starterPacks],
  resultType: [#post | #profile | #feed | #starterPack],
  position: float,
  uri: string,
}

type searchRecentPress = {profileDid: string, position: float}

type searchRecentClearAll = {termCount: float, profileCount: float}

type searchAdvancedPress = {filterCount: float}
