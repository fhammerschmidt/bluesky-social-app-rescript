type suggestion = {actor: Bindings.ProfileModeration.view, recId?: string}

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
  type props = {
    isSuggestionsLoading: bool,
    profiles: array<suggestion>,
    totalProfileCount: int,
    error: Null.t<JsError.t>,
    viewContext: [#profileHeader],
    onDismiss: string => unit,
    isVisible: bool,
    onRequestHide: unit => unit,
  }

  @module("#/components/FeedInterstitials") external make: React.component<props> = "ProfileGrid"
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
