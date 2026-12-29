type metric = {
  appProfileDid: option<string>,
  appUrl: option<string>,
  appCategory: option<string>,
  position: int,
  hasSocialProof: bool,
  selectedCategory: option<string>,
}

type input<'id, 'title> = {
  app: UseAtmosphereAppsQuery.card<'id, 'title>,
  position: int,
  selectedCategory?: string,
}

let getAppMetric = ({app, position, ?selectedCategory}: input<'id, 'title>) => {
  let profile = app.profile->Nullable.toOption
  let knownFollowers =
    profile
    ->Option.flatMap(profile => ProfileModeration.viewer(profile)->Nullable.toOption)
    ->Option.flatMap(viewer => ProfileModeration.knownFollowers(viewer)->Nullable.toOption)
  {
    appProfileDid: profile->Option.map(ProfileModeration.did),
    appUrl: app.url,
    appCategory: app.category,
    position,
    hasSocialProof: JsValue.isTruthy(
      KnownFollowers.shouldShowKnownFollowers(Nullable.fromOption(knownFollowers)),
    ),
    selectedCategory,
  }
}
