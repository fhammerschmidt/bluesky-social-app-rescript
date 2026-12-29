module Style = NativeStyle
let cardWidth = 320.0

module PublicationCard = {
  type props = {
    view: AtmosphereContent.publicationView,
    forceMobileLayout: bool,
    onPressCallback: unit => unit,
    focusProps: GenericGallery.itemFocusProps,
    style: Style.t,
  }

  @module("#/components/atmosphere/standardSite/PublicationCard")
  external make: React.component<props> = "PublicationCard"
}

module RecommendedPublication = {
  @react.component
  let make = (~publication, ~focusProps) => {
    let logPress = AtmosphereMetricsContext.useLogContentPress()
    let sendFeedback = AtmosphereFeedback.useAtmosphereFeedback()
    <PublicationCard
      view=publication
      forceMobileLayout=true
      onPressCallback={() => {
        logPress()
        sendFeedback->Option.forEach(send =>
          AtmosphereFeedback.sendEvent(send, None, "app.bsky.feed.defs#clickthroughItem")->ignore
        )
      }}
      focusProps
      style=RescriptUi.flexGrow
    />
  }
}

module PublicationCardSkeleton = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.flexShrink0,
        RescriptUi.overflowHidden,
        RescriptUi.roundedLg,
        RescriptUi.border,
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(dict{"width": JsValue.toUnknown(cardWidth)}),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapMd,
          RescriptUi.pMd,
          Style.Object(theme.atoms.bg_contrast_25),
        ])}
      >
        <Skeleton.Box
          style={Style.Array([
            RescriptUi.roundedSm,
            Style.Object(dict{"width": JsValue.toUnknown(48.0), "height": JsValue.toUnknown(48.0)}),
          ])}
        />
        <Skeleton.Column style={Style.Array([RescriptUi.gap2xs])}>
          <NativeView>
            <Skeleton.TextLine
              style={Style.Array([RescriptUi.textLg, RescriptUi.leadingTight, RescriptUi.wFull])}
            />
            <Skeleton.TextLine
              style={Style.Array([
                RescriptUi.textLg,
                RescriptUi.leadingTight,
                Style.Object(dict{"width": JsValue.toUnknown(100.0)}),
              ])}
            />
          </NativeView>
          <Skeleton.TextLine
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(dict{"width": JsValue.toUnknown(120.0)}),
            ])}
          />
        </Skeleton.Column>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pxMd, RescriptUi.ptMd])}>
        <NativeView>
          <Skeleton.TextLine style={Style.Array([RescriptUi.textSm, RescriptUi.wFull])} />
          <Skeleton.TextLine style={Style.Array([RescriptUi.textSm, RescriptUi.wFull])} />
          <Skeleton.TextLine
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(dict{"width": JsValue.toUnknown(180.0)}),
            ])}
          />
        </NativeView>
        <Skeleton.RowView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapXs])}>
          <Skeleton.Round size=20.0 />
          <Skeleton.TextLine
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(dict{"width": JsValue.toUnknown(120.0)}),
            ])}
          />
        </Skeleton.RowView>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.pxMd, RescriptUi.ptMd, RescriptUi.pbMd])}>
        <Skeleton.Box
          style={Style.Array([
            RescriptUi.roundedFull,
            Style.Object(
              dict{"width": JsValue.toUnknown(110.0), "height": JsValue.toUnknown(33.0)},
            ),
          ])}
        />
      </NativeView>
    </NativeView>
  }
}

module LoadingCarousel = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    <NativeView
      testID="activityFeedRecommendedPublicationsSkeleton"
      accessibilityRole=#progressbar
      accessibilityLabel={translate(Lingui.msgTag`Loading recommended publications`)}
      accessibilityHint=""
      style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm, RescriptUi.overflowHidden])}
    >
      <PublicationCardSkeleton />
      <PublicationCardSkeleton />
    </NativeView>
  }
}

let recommendationSource = context =>
  context
  ->Option.flatMap(context => String.split(context, ":")->Array.get(0))
  ->Option.filter(source => source !== "")

type phase = Loading | Hidden | Ready(array<ActivityRowTypes.recommendedItem>)

@react.component
let make = () => {
  let {translate} = Lingui.useLingui()
  let query = UseRecommendedPublicationsQuery.useRecommendedPublicationsQuery()
  let data = ReactQuery.fullData(query)
  let feedback = UseRecommendationFeedback.useRecommendationFeedback(data)
  let publications = data->Option.mapOr([], data => data.ActivityQueryContext.items)
  let phase = if ReactQuery.fullPendingObserved(query) {
    Loading
  } else if Array.length(publications) === 0 {
    Hidden
  } else {
    Ready(publications)
  }
  switch phase {
  | Hidden => React.null
  | Loading | Ready(_) =>
    <Interstitial.Frame
      testID="activityFeedRecommendedPublications"
      icon=SvgIconNewspaper.\"Newspaper_Stroke2_Corner2_Rounded"
      title={translate(Lingui.msgTag`Recommended publications`)}
      subtitle={translate(
        Lingui.msg({
          message: "Longform writing across many platforms",
          comment: "Under the “Recommended publications” heading in the Activity feed.",
        }),
      )}
    >
      <NativeView style=RescriptUi.pxLg>
        {switch phase {
        | Loading => <LoadingCarousel />
        | Ready(publications) =>
          <GenericGallery.RootView
            stretch=true
            label={translate(Lingui.msgTag`Recommended publications`)}
            testID="activityFeedPublicationsGallery"
          >
            {publications
            ->Array.filterMapWithIndex((item, index) =>
              switch item.ActivityRowTypes.content {
              | AtmosphereContent.Publication({view: publication}) =>
                Some(
                  <GenericGallery.ItemView
                    key={ActivityContentFields.publicationUri(publication)} label=publication.title
                  >
                    {ReactElements.RenderChild.renderer(focusProps =>
                      <NativeView
                        style={Style.Array([
                          RescriptUi.flexGrow,
                          Style.Object(dict{"width": JsValue.toUnknown(cardWidth)}),
                        ])}
                      >
                        <AtmosphereMetricsContext.ContentItem
                          item={AtmosphereContentMetric.getContentMetric(
                            item.content,
                            {
                              interstitial: #recommendedPublications,
                              position: index,
                              recommendationSource: ?recommendationSource(item.feedContext),
                            },
                          )}
                        >
                          <AtmosphereFeedback.Provider value={feedback.forItem(item)}>
                            <RecommendedPublication publication focusProps />
                          </AtmosphereFeedback.Provider>
                        </AtmosphereMetricsContext.ContentItem>
                      </NativeView>
                    )}
                  </GenericGallery.ItemView>,
                )
              | _ => None
              }
            )
            ->React.array}
          </GenericGallery.RootView>
        | Hidden => React.null
        }}
      </NativeView>
    </Interstitial.Frame>
  }
}

let \"RecommendedPublicationsInterstitial" = make
