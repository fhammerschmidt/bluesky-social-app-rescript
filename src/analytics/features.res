let logger = Logger.create(Some(#growthbook), None)
let cache = MmkvStorage.make({id: "bsky_features_cache"})
let betaUserAttribute = "isBetaUser"

GrowthBook.setPolyfills({
  localStorage: {
    getItem: key =>
      switch MmkvStorage.getString(cache, key) {
      | Some(value) => Null.make(value)
      | None => Null.null
      },
    setItem: (key, value) => MmkvStorage.set(cache, key, value),
  },
})

@module("#/env") external apiHost: string = "GROWTHBOOK_API_HOST"
@module("#/env") external clientKey: string = "GROWTHBOOK_CLIENT_KEY"
@module("#/env") external isInternal: bool = "IS_INTERNAL"
let sdkOptions: GrowthBook.options = {apiHost, clientKey, enableDevMode: isInternal}
let bootstrap = FeatureBootstrap.readFeatureBootstrap(sdkOptions :> FeatureBootstrap.options)
let features = GrowthBookClient.createGrowthBook(sdkOptions, bootstrap)
let \"Features" = FeatureKeys.all

type initFailure = {source: string, safeMessage: option<string>}

let init = switch bootstrap {
| Some(_) => GrowthBookClient.refreshGrowthBook(features, Some({timeout: 2000.0}))
| None =>
  GrowthBook.init(features, {timeout: 2000.0})->JsPromise.thenDo(result => {
    if !result.GrowthBook.success {
      logger.warn(
        "GrowthBook initialization failed or timed out",
        Some({
          source: result.source,
          safeMessage: result.error->Option.map(JsPromise.errorToString),
        }),
      )
    }
  })
}

type fetchStrategy = [#"prefer-low-latency" | #"prefer-fresh-gates"]
type refreshOptions = {strategy: fetchStrategy}

let refresh = async ({strategy}: refreshOptions) => {
  let timeout = switch strategy {
  | #"prefer-low-latency" => 250.0
  | #"prefer-fresh-gates" => 1500.0
  }
  let options: GrowthBook.refreshOptions = {timeout: timeout}
  await (
    switch bootstrap {
    | Some(_) => GrowthBookClient.refreshGrowthBook(features, Some(options))
    | None => GrowthBook.refreshFeatures(features, options)
    }
  )
}

let getFeatures = () => GrowthBook.getFeatures(features)
type featureDescription = {key: string, name: string, description?: string}

let getFeatureDescription = (feature, i18n) => {
  let describe = (name, description) =>
    Null.make({
      key: feature,
      name: Lingui.translate(i18n, name),
      description: Lingui.translate(i18n, description),
    })
  switch feature {
  | "atmosphere_screen:enable" =>
    describe(
      Lingui.msg({message: "Atmosphere Screen", comment: "Name for a feature flag"}),
      Lingui.msg({
        message: "Explore apps and activity from across the Atmosphere.",
        comment: "Description of a feature flag (Atmosphere Screen)",
      }),
    )
  | "post_feed:known_likers:enable" =>
    describe(
      Lingui.msg({message: "Social proofing on posts", comment: "Name for a feature flag"}),
      Lingui.msg({
        message: "Spot posts your friends and follows have liked.",
        comment: "Description of a feature flag (Social proofing on posts)",
      }),
    )
  | "following_v2:enable" if !AppEnv.isWeb =>
    describe(
      Lingui.msg({
        message: "Keep your place in the Following feed",
        comment: "Name for a feature flag",
      }),
      Lingui.msg({
        message: "Save your position in the Following feed between sessions. New posts wait above you until you’re ready to view them.",
        comment: "Description of a feature flag (Keep your place in the Following feed)",
      }),
    )
  | "post_view_counts:enable" =>
    describe(
      Lingui.msg({message: "Post view counts", comment: "Name for a feature flag"}),
      Lingui.msg({
        message: "See how often your posts were seen. No one else can see this number and it can be disabled from your content and media settings.",
        comment: "Description of a feature flag (Post view counts)",
      }),
    )
  | "web_list:virtualization:enable" if AppEnv.isWeb =>
    describe(
      Lingui.msg({message: "Feed rendering improvements", comment: "Name for a feature flag"}),
      Lingui.msg({
        message: "Feeds and lists keep only nearby posts in the page, so performance stays steady however far you scroll.",
        comment: "Description of a feature flag (Feed rendering improvements)",
      }),
    )
  | "native_menus:enable" if !AppEnv.isWeb =>
    describe(
      Lingui.msg({message: "Native menus", comment: "Name for a feature flag"}),
      Lingui.msg({
        message: "Some menus open as your phone’s own menus, right next to the button you tapped, instead of sliding up from the bottom of the screen.",
        comment: "Description of a feature flag (Native menus)",
      }),
    )
  | _ => Null.null
  }
}

// GrowthBook targeting conditions may nest logical operators and dot-notation paths.
let rec conditionTargetsAttribute = (condition: JSON.t, attribute) => {
  switch condition {
  | JSON.Object(fields) =>
    let matched = ref(false)
    for entry of Array.asIterable(Dict.toArray(fields)) {
      let (key, value) = entry
      matched.contents =
        key === attribute ||
        String.startsWith(key, `${attribute}.`) ||
        switch (key, value) {
        | ("$and" | "$or" | "$nor", JSON.Array(conditions)) =>
          Array.some(conditions, sub => conditionTargetsAttribute(sub, attribute))
        | ("$not", value) => conditionTargetsAttribute(value, attribute)
        | _ => false
        }
      if matched.contents {
        break
      }
    }
    matched.contents
  | _ => false
  }
}

let targetsBeta = rule =>
  rule.GrowthBook.condition->Option.mapOr(false, condition =>
    conditionTargetsAttribute(condition, betaUserAttribute)
  )

let getTargetedFeatures = i18n => {
  let targeted = []
  for entry of Array.asIterable(Dict.toArray(getFeatures())) {
    let (key, feature) = entry
    switch feature.GrowthBook.rules {
    | Some(rules) if Array.some(rules, targetsBeta) =>
      switch getFeatureDescription(key, i18n) {
      | Null.Value(description) => Array.push(targeted, description)->ignore
      | _ => ()
      }
    | _ => ()
    }
  }
  targeted
}

let isOnForBetaUser = (feature: FeatureKeys.key) => {
  let feature = (feature :> string)
  let result = GrowthBook.evalFeature(features, feature)
  if !result.on {
    false
  } else {
    switch result.ruleId {
    | Some(id) if id !== "" =>
      getFeatures()
      ->Dict.get(feature)
      ->Option.flatMap(feature => feature.rules)
      ->Option.flatMap(rules => Array.find(rules, rule => rule.id === Some(id)))
      ->Option.mapOr(false, targetsBeta)
    | _ => false
    }
  }
}

type attributes = {
  deviceId: string,
  platform: string,
  appVersion: string,
  countryCode: option<string>,
  regionCode: option<string>,
  did: option<string>,
  isBskyPds: option<bool>,
  appLanguage: option<string>,
  contentLanguages: option<array<string>>,
  currentScreen: option<string>,
  isBetaUser: option<bool>,
}

// Explicitly enumerate the dashboard's attributes. Analytics session IDs intentionally do not affect bucketing.
let setAttributes = ({base, geolocation, ?session, ?preferences}: Metadata.metadata) => {
  GrowthBook.setAttributes(
    features,
    {
      deviceId: base.deviceId,
      platform: base.platform,
      appVersion: base.appVersion,
      countryCode: geolocation.countryCode,
      regionCode: geolocation.regionCode,
      did: session->Option.map(value => value.did),
      isBskyPds: session->Option.map(value => value.isBskyPds),
      appLanguage: preferences->Option.map(value => value.appLanguage),
      contentLanguages: preferences->Option.map(value => value.contentLanguages),
      currentScreen: Metadata.getNavigationMetadata()->Option.flatMap(value => value.currentScreen),
      isBetaUser: base.isBetaUser,
    },
  )->ignore
}
