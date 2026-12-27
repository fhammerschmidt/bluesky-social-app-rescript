module ProfileGrid = {
  let make = FeedInterstitials.\"ProfileGrid"
}

type props = {isExpanded: bool, actorDid: string, onRequestHide: unit => unit}

let make = React.component(({isExpanded, actorDid, onRequestHide}: props) => {
  let {
    profiles,
    onDismiss,
    isLoading,
    error,
  } = SuggestedFollowsQueries.useSuggestedFollowsByActorWithDismiss({did: actorDid})
  <AccordionAnimation isExpanded>
    <ProfileGrid
      isSuggestionsLoading=isLoading
      profiles
      totalProfileCount={profiles->Array.length}
      error
      viewContext=#profileHeader
      onDismiss
      isVisible=isExpanded
      onRequestHide
    />
  </AccordionAnimation>
})

let \"ProfileHeaderSuggestedFollows" = make
