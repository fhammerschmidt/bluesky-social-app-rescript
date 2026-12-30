// One event per saved addition or removal; edits undone before save don't count.
let logProfileLinkChanges = (ax, before, after) => {
  let beforeUrls =
    before->Array.map((link: ProfileLinkTypes.profileLink) => link.url)->Set.fromArray
  let afterUrls = after->Array.map((link: ProfileLinkTypes.profileLink) => link.url)->Set.fromArray
  after->Array.forEach((link: ProfileLinkTypes.profileLink) => {
    if !(beforeUrls->Set.has(link.url)) {
      ax->PostUi.metricEvent(
        MetricEvent.profileLinksAdd,
        {
          linkUri: link.uri,
          domain: ProfileLinkProviders.getLinkHost(link.url),
          supportProvider: ProfileLinkProviders.getSupportProvider(link.url)->Option.map(provider =>
            provider.name
          ),
        },
      )
    }
  })
  before->Array.forEach((link: ProfileLinkTypes.profileLink) => {
    if !(afterUrls->Set.has(link.url)) {
      ax->PostUi.metricEvent(
        MetricEvent.profileLinksRemove,
        {
          linkUri: link.uri,
          domain: ProfileLinkProviders.getLinkHost(link.url),
          supportProvider: ProfileLinkProviders.getSupportProvider(link.url)->Option.map(provider =>
            provider.name
          ),
        },
      )
    }
  })
}
