// English interest labels are title case; keep acronyms in their original case.
let toInlineInterest = (name, locale) =>
  if RegExp.test(/^en\b/, locale) {
    String.replaceRegExpBy0Unsafe(name, /\S+/g, (~match as word, ~offset as _, ~input as _) =>
      word === String.toUpperCase(word) ? word : String.toLowerCase(word)
    )
  } else {
    name
  }

let useRecommendationReason = feedContext => {
  let {translate, i18n} = Lingui.useLingui()
  let interests = Interests.useInterestsDisplayNames()
  let fields = feedContext->Option.mapOr([], context => String.split(context, ":"))
  switch fields->Array.get(0) {
  | Some("atmosphere_following") =>
    Some(
      translate(
        Lingui.msg({
          message: "Based on people you follow",
          comment: "Recommendation reason in the Activity feed: the content was posted by someone the viewer follows.",
        }),
      ),
    )
  | Some("atmosphere_friends") =>
    Some(
      translate(
        Lingui.msg({
          message: "Based on people you interact with",
          comment: "Recommendation reason: the content was posted by someone the viewer interacts with, not necessarily someone they follow.",
        }),
      ),
    )
  | Some("atmosphere_popfriends") =>
    Some(
      translate(
        Lingui.msg({
          message: "Popular with people you interact with",
          comment: "Recommendation reason: people the viewer interacts with engaged with this content.",
        }),
      ),
    )
  | Some("atmosphere_like_neighbors") =>
    Some(
      translate(
        Lingui.msg({
          message: "Popular with people who like what you like",
          comment: "Recommendation reason: people with similar tastes to the viewer engaged with this content.",
        }),
      ),
    )
  | Some("standard_site_topics") =>
    let topic = switch fields->Array.get(2) {
    | Some(key) if key !== "" && JsObject.hasOwn(interests, key) =>
      Some(toInlineInterest(Dict.getUnsafe(interests, key), Lingui.locale(i18n)))
    | _ => None
    }
    Some(
      switch topic {
      | Some(topic) if topic !== "" =>
        translate(
          Lingui.msg({
            message: `Based on your interest in ${topic}`,
            comment: "Recommendation reason. The topic is an already translated interest name, such as Photography or Video Games, lowercased in English.",
          }),
        )
      | _ =>
        translate(
          Lingui.msg({
            message: "Based on your interests",
            comment: "Recommendation reason for a topic-based recommendation when its topic has no known translated label.",
          }),
        )
      },
    )
  | Some("standard_site" | "grain") =>
    Some(
      translate(
        Lingui.msg({
          message: "Popular in the Atmosphere",
          comment: "Recommendation reason: this content is popular across the Atmosphere, the ecosystem of apps built on the AT Protocol.",
        }),
      ),
    )
  | _ => None
  }
}

@react.component
let make = (~contentType: AtmosphereRecordIdentity.kind, ~feedContext=?) => {
  let reason = useRecommendationReason(feedContext)
  <Eyebrow
    testID="recommendedEyebrow"
    icon=SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded_Filled"
    titleText={switch contentType {
    | #article =>
      Lingui.trans(
        Lingui.msg({
          message: "Recommended article",
          comment: "Eyebrow introducing an individual article recommendation in the Activity feed. A reason may appear on the line below.",
        }),
      )
    | #gallery =>
      Lingui.trans(
        Lingui.msg({
          message: "Recommended gallery",
          comment: "Eyebrow introducing an individual photo gallery recommendation in the Activity feed. A reason may appear on the line below.",
        }),
      )
    | _ =>
      Lingui.trans(
        Lingui.msg({
          message: "Recommended for you",
          comment: "Eyebrow introducing an individual recommendation in the Activity feed. A reason may appear on the line below.",
        }),
      )
    }}
    subtitleText=?{reason->Option.map(React.string)}
  />
}

let \"RecommendedEyebrow" = make
