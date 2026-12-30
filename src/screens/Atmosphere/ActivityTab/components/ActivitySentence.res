module Types = ActivityRowTypes
module Style = NativeStyle

module InlineLinkText = {
  type props = {
    testID?: string,
    to: string,
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module ContentCount = {
  @react.component
  let make = (~row, ~position, ~children) => {
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let analytics = PostUi.useAnalytics()
    let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
    switch row {
    | Types.Card({grouping: #actorGroup, collection, subjectUris: ?Some(subjectUris)})
      if Array.length(subjectUris) >= 2 =>
      <InlineLinkText
        testID="activityGroupLink"
        to={ActivityListLinks.makeActivityListLink(subjectUris)}
        label={translate(Lingui.msgTag`View all activity`)}
        onPress={() =>
          metricContext->Option.forEach(context =>
            PostUi.metricEvent(
              analytics,
              MetricEvent.atmosphereActivityGroupViewAll,
              {
                tab: ?context.tab,
                surface: context.surface,
                subjectCount: Array.length(subjectUris),
                position,
                activityCollection: (collection :> string),
                source: #sentence,
              },
            )
          )}
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {children}
      </InlineLinkText>
    | _ => children
    }
  }
}

@inline(never)
let recommendPair = (actor, secondActor, others) =>
  if others > 0.0 {
    Lingui.trans(
      Lingui.msg({
        message: Lingui.macroElementTemplate`${Lingui.Element(actor)}, ${Lingui.Element(
          secondActor,
        )}, and ${Lingui.Element(
          React.string(Lingui.pluralText(others, {one: "# other", other: "# others"})),
        )} recommended an article`,
        comment: "Two people and a count of others recommended an article, e.g. \"Eric, Dan, and 2 others recommended an article\". {actor} and {secondActor} are names.",
      }),
    )
  } else {
    Lingui.trans(
      Lingui.msg({
        message: Lingui.macroElementTemplate`${Lingui.Element(actor)} and ${Lingui.Element(
          secondActor,
        )} recommended an article`,
        comment: "Two people recommended an article, e.g. \"Eric and Dan recommended an article\". {actor} and {secondActor} are names.",
      }),
    )
  }

@inline(never)
let subscribePair = (actor, secondActor, others) =>
  if others > 0.0 {
    Lingui.trans(
      Lingui.msg({
        message: Lingui.macroElementTemplate`${Lingui.Element(actor)}, ${Lingui.Element(
          secondActor,
        )}, and ${Lingui.Element(
          React.string(Lingui.pluralText(others, {one: "# other", other: "# others"})),
        )} subscribed to a publication`,
        comment: "Two people and a count of others subscribed to a publication, e.g. \"Eric, Dan, and 2 others subscribed to a publication\". {actor} and {secondActor} are names.",
      }),
    )
  } else {
    Lingui.trans(
      Lingui.msg({
        message: Lingui.macroElementTemplate`${Lingui.Element(actor)} and ${Lingui.Element(
          secondActor,
        )} subscribed to a publication`,
        comment: "Two people subscribed to a publication, e.g. \"Eric and Dan subscribed to a publication\". {actor} and {secondActor} are names.",
      }),
    )
  }

@inline(never)
let describe = (row, position, actor, secondActor, collection, count, otherActorCount) => {
  let others = Int.toFloat(otherActorCount - (JsValue.isTruthy(secondActor) ? 1 : 0))
  let components = () => dict{"0": <ContentCount row position>{React.null}</ContentCount>}
  switch collection {
  | #"site.standard.document" =>
    if count > 1.0 {
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(
            actor,
          )} published <0>${Lingui.Element(
            React.string(Lingui.pluralText(count, {one: "# article", other: "# articles"})),
          )}</0>`,
        }),
        components(),
      )
    } else {
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(actor)} published an article`,
        }),
      )
    }
  | #"site.standard.graph.recommend" =>
    switch secondActor {
    | Some(secondActor) if JsValue.isTruthy(secondActor) =>
      recommendPair(actor, secondActor, others)
    | _ if others > 0.0 =>
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(actor)} and ${Lingui.Element(
            React.string(Lingui.pluralText(others, {one: "# other", other: "# others"})),
          )} recommended an article`,
        }),
      )
    | _ if count > 1.0 =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(
            actor,
          )} recommended <0>${Lingui.Element(
            React.string(Lingui.pluralText(count, {one: "# article", other: "# articles"})),
          )}</0>`,
        }),
        components(),
      )
    | _ =>
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(actor)} recommended an article`,
        }),
      )
    }
  | #"site.standard.graph.subscription" =>
    switch secondActor {
    | Some(secondActor) if JsValue.isTruthy(secondActor) =>
      subscribePair(actor, secondActor, others)
    | _ if others > 0.0 =>
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(actor)} and ${Lingui.Element(
            React.string(Lingui.pluralText(others, {one: "# other", other: "# others"})),
          )} subscribed to a publication`,
        }),
      )
    | _ if count > 1.0 =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(
            actor,
          )} subscribed to <0>${Lingui.Element(
            React.string(Lingui.pluralText(count, {one: "# publication", other: "# publications"})),
          )}</0>`,
        }),
        components(),
      )
    | _ =>
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(
            actor,
          )} subscribed to a publication`,
        }),
      )
    }
  | #"social.grain.gallery" =>
    if count > 1.0 {
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(actor)} posted <0>${Lingui.Element(
            React.string(Lingui.pluralText(count, {one: "# gallery", other: "# galleries"})),
          )}</0>`,
        }),
        components(),
      )
    } else {
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(actor)} posted a gallery`,
        }),
      )
    }
  | #"place.stream.livestream" => React.null
  }
}

// Each case remains a complete sentence for translation.
@react.component
let make = (~row, ~position, ~actor, ~secondActor=?) =>
  switch row {
  | Types.Card({collection, activityCount, otherActorCount}) =>
    describe(
      row,
      position,
      actor,
      secondActor,
      collection,
      Int.toFloat(activityCount),
      otherActorCount,
    )
  | Warning(_) => React.null
  }
