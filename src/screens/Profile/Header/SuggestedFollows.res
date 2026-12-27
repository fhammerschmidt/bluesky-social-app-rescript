type suggestion = FeedInterstitials.suggestion

type query = {
  profiles: array<suggestion>,
  onDismiss: string => unit,
  isLoading: bool,
  error: Null.t<JsError.t>,
}

type queryOptions = {did: string}

@module("#/state/queries/suggested-follows")
external useSuggestedFollows: queryOptions => query = "useSuggestedFollowsByActorWithDismiss"

module ProfileGrid = {
  let make = FeedInterstitials.\"ProfileGrid"
}

type props = {isExpanded: bool, actorDid: string, onRequestHide: unit => unit}

let make = React.component(({isExpanded, actorDid, onRequestHide}: props) => {
  let {profiles, onDismiss, isLoading, error} = useSuggestedFollows({did: actorDid})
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
