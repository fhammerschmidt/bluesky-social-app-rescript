module Style = NativeStyle

let itemWidth = 340.0
let thumbnailWidth = 130.0
let streamplace = AtmosphereProviders.getAtmosphereProvider(Some("stream.place"))->Option.getOrThrow

module LiveLink = {
  type props = {
    testID: string,
    to: string,
    label: string,
    accessibilityHint?: string,
    onPress: unit => unit,
    ref?: ReactRef.callback<unknown>,
    tabIndex?: int,
    onFocus?: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module TitleLink = {
  type props = {
    to: string,
    label: string,
    onPress: unit => unit,
    disableMismatchWarning: bool,
    numberOfLines: float,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module UserAvatar = {
  type props = {
    @as("type") kind: [#user],
    size: float,
    avatar: Nullable.t<string>,
    moderation: option<ProfileModeration.ui>,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module LiveBadge = {
  @react.component
  let make = (~thumbnailWidth, ~single) => {
    let theme = RescriptUi.useTheme()
    let reducedMotion = Reanimated.useReducedMotion()
    let opacity = Reanimated.useSharedValue(1.0)
    let dotStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{"opacity": JsValue.toUnknown(Reanimated.get(opacity))},
    ))
    React.useEffect2(() =>
      if reducedMotion {
        Reanimated.set(opacity, 1.0)
        None
      } else {
        Reanimated.set(
          opacity,
          Reanimated.withRepeat(Reanimated.withTimingValue(0.35, {duration: 800.0}), -1, true),
        )
        Some(() => Reanimated.cancelAnimation(opacity))
      }
    , (opacity, reducedMotion))
    <NativeView
      testID="activityFeedLiveNowBadge"
      pointerEvents=#none
      accessibilityElementsHidden=true
      importantForAccessibility=#"no-hide-descendants"
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.flexRow,
        RescriptUi.overflowHidden,
        RescriptUi.roundedXs,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(4.0),
            "left": JsValue.toUnknown(4.0),
            "maxWidth": JsValue.toUnknown(thumbnailWidth - 8.0),
            "borderTopLeftRadius": JsValue.toUnknown(10.0),
            "borderBottomLeftRadius": JsValue.toUnknown(10.0),
            "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.8)"),
          },
        ),
      ])}
    >
      <NativeView
        testID="activityFeedLiveNowStatus"
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.flexShrink0,
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          RescriptUi.gap2xs,
          single
            ? Style.Array([RescriptUi.pxXs, RescriptUi.py2xs])
            : Style.Object(
                dict{"width": JsValue.toUnknown(20.0), "height": JsValue.toUnknown(20.0)},
              ),
          Style.Object(
            dict{"backgroundColor": JsValue.toUnknown(RescriptUi.negative500(theme.palette))},
          ),
        ])}
      >
        <Reanimated.View
          testID="activityFeedLiveNowDot"
          style={Style.Array([
            RescriptUi.roundedFull,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(5.0),
                "height": JsValue.toUnknown(5.0),
                "backgroundColor": JsValue.toUnknown("white"),
              },
            ),
            dotStyle,
          ])}
        />
        {single
          ? <RescriptUi.Text
              allowFontScaling=false
              style={Style.Array([
                RescriptUi.textXs,
                RescriptUi.fontSemiBold,
                Style.Object(
                  dict{
                    "color": JsValue.toUnknown("white"),
                    "textTransform": JsValue.toUnknown("uppercase"),
                  },
                ),
              ])}
            >
              {Lingui.trans(
                Lingui.msg({
                  message: "Live",
                  comment: "Badge on a livestream thumbnail while it is streaming. Keep it very short.",
                }),
              )}
            </RescriptUi.Text>
          : ReactElements.falseNode}
      </NativeView>
      <RescriptUi.Text
        allowFontScaling=false
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.flexShrink,
          RescriptUi.pxXs,
          RescriptUi.py2xs,
          RescriptUi.textXs,
        ])}
      >
        <AppName app=streamplace color="white" size=#xs allowFontScaling=false>
          {React.string(streamplace.name)}
        </AppName>
      </RescriptUi.Text>
    </NativeView>
  }
}

module ItemInner = {
  @react.component
  let make = (~view, ~single, ~focusProps: option<GenericGallery.itemFocusProps>) => {
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let logProfilePress = AtmosphereMetricsContext.useLogProfilePress(#liveNowRow)
    let logPress = AtmosphereMetricsContext.useLogContentPress()
    let author =
      ActivityQueryContext.livestreamProfiles(view)->AtmosphereContent.getAssociatedProfile
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let profileModeration = switch (author, moderationOpts) {
    | (Some(author), Some(opts)) => Some(ProfileModeration.moderate(author, opts))
    | _ => None
    }
    let handle =
      author->Option.map(author =>
        Handles.sanitizeHandle(ProfileModeration.handle(author), Some("@"), None)
      )
    let displayName = author->Option.map(author =>
      DisplayNames.sanitizeDisplayName(
        ProfileModeration.displayName(author)->Option.getOr(""),
        profileModeration
        ->Option.map(decision => ProfileModeration.ui(decision, "displayName"))
        ->Nullable.fromOption,
      )
    )
    let title = ActivityContentFields.livestreamTitle(view)->String.trim
    let thumbnailWidth = single ? 150.0 : thumbnailWidth
    let cursorStyle = GenericGallery.useItemCursorStyle()
    let uri = ActivityContentFields.livestreamUri(view)
    <NativeView
      testID="activityFeedLiveNowItem"
      style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
    >
      <LiveLink
        testID="activityFeedLiveNowThumbnail"
        to=uri
        label={translate(
          Lingui.msgTag`Open livestream: ${Lingui.Text(title)}, live on Streamplace`,
        )}
        accessibilityHint=""
        onPress={() => logPress()}
        ref=?{focusProps->Option.map(props => props.focusRef)}
        tabIndex=?{focusProps->Option.flatMap(props => props.tabIndex)}
        onFocus=?{focusProps->Option.map(props => props.onFocus)}
        style={Style.Array([
          RescriptUi.overflowHidden,
          RescriptUi.roundedMd,
          Style.Object(theme.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "width": JsValue.toUnknown(thumbnailWidth),
              "aspectRatio": JsValue.toUnknown(16.0 / 9.0),
            },
          ),
          cursorStyle,
        ])}
      >
        {switch ActivityContentFields.livestreamImage(view) {
        | Some(uri) if uri !== "" =>
          <ExpoImage.Thumbnail
            source={{uri: Nullable.make(uri)}}
            contentFit=#cover
            accessible=false
            style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
          />
        | _ => ReactElements.falseNode
        }}
        <MediaInsetBorder />
        <LiveBadge thumbnailWidth single />
      </LiveLink>
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
        <TitleLink
          to=uri
          label={translate(
            Lingui.msgTag`Open livestream: ${Lingui.Text(title)}, live on Streamplace`,
          )}
          onPress={() => logPress()}
          disableMismatchWarning=true
          numberOfLines=2.0
          style={Style.Array([
            single ? RescriptUi.textLg : RescriptUi.textMd,
            RescriptUi.fontBold,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text),
          ])}
        >
          {React.string(title)}
        </TitleLink>
        {switch (author, handle) {
        | (Some(author), Some(handle)) if handle !== "" =>
          <PostUi.ProfileHoverCard did={ProfileModeration.did(author)}>
            <LiveLink
              testID="activityFeedLiveNowAuthor"
              to={PostUi.makeProfileLink(author, [])}
              label={translate(Lingui.msgTag`View profile of ${Lingui.Text(handle)}`)}
              onPress={() => logProfilePress(ProfileModeration.did(author))}
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
            >
              <NativeView style=RescriptUi.flexShrink0>
                <UserAvatar
                  kind=#user
                  size=18.0
                  avatar={ProfileModeration.avatar(author)}
                  moderation={profileModeration->Option.map(decision =>
                    ProfileModeration.ui(decision, "avatar")
                  )}
                />
              </NativeView>
              {switch displayName {
              | Some(name) if name !== "" =>
                <RescriptUi.Text
                  numberOfLines=1.0
                  style={Style.Array([
                    RescriptUi.flexShrink,
                    RescriptUi.textXs,
                    RescriptUi.fontSemiBold,
                    RescriptUi.leadingSnug,
                    Style.Object(theme.atoms.text),
                  ])}
                >
                  {React.string(name)}
                </RescriptUi.Text>
              | _ => ReactElements.falseNode
              }}
              <RescriptUi.Text
                numberOfLines=1.0
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.textXs,
                  RescriptUi.leadingSnug,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string(handle)}
              </RescriptUi.Text>
            </LiveLink>
          </PostUi.ProfileHoverCard>
        | _ => ReactElements.undefined
        }}
      </NativeView>
    </NativeView>
  }
}

module Item = {
  @react.component
  let make = (~livestream, ~position, ~single=false, ~focusProps=?) =>
    switch livestream {
    | AtmosphereContent.Livestream({view}) =>
      <AtmosphereMetricsContext.ContentItem
        item={AtmosphereContentMetric.getContentMetric(
          livestream,
          {position, interstitial: #liveNow},
        )}
      >
        <ItemInner view single focusProps />
      </AtmosphereMetricsContext.ContentItem>
    | _ => React.null
    }
}

let useLogLiveNowSeen = streamCount => {
  let analytics = PostUi.useAnalytics()
  let context = AtmosphereMetricsContext.useAtmosphereMetricContext()
  let isActive = AtmosphereMetricsContext.useAtmosphereIsActive()
  let logged = React.useRef(false)
  React.useEffect4(() => {
    switch context {
    | Some(context) if !logged.current && isActive && streamCount !== 0 =>
      logged.current = true
      AtmosphereMetricTypes.liveNowSeen(
        analytics,
        {tab: ?context.tab, surface: context.surface, streamCount},
      )
    | _ => ()
    }
    None
  }, (analytics, context, isActive, streamCount))
}

@react.component
let make = (~livestreams: array<AtmosphereContent.content>) => {
  let {translate} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let length = Array.length(livestreams)
  useLogLiveNowSeen(length)
  switch length {
  | 0 => React.null
  | _ =>
    let divider = Style.Array([
      RescriptUi.prMd,
      RescriptUi.borderR,
      Style.Object(theme.atoms.border_contrast_low),
    ])
    <NativeView
      testID="activityFeedLiveNowRow"
      style={Style.Array([
        RescriptUi.borderB,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.bg_contrast_25),
      ])}
    >
      <Bleed>
        <NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.pyLg])}>
          {if length === 1 {
            <Item livestream={livestreams[0]->Option.getOrThrow} position=0 single=true />
          } else {
            <GenericGallery.RootView stretch=true label={translate(Lingui.msgTag`Live now`)}>
              {livestreams
              ->Array.filterMapWithIndex((livestream, index) =>
                switch livestream {
                | AtmosphereContent.Livestream({view}) =>
                  Some(
                    <GenericGallery.ItemView
                      key={ActivityContentFields.livestreamUri(view)}
                      label={ActivityContentFields.livestreamTitle(view)}
                    >
                      {ReactElements.RenderChild.renderer(focusProps =>
                        <NativeView
                          style={Style.Array([
                            RescriptUi.justifyCenter,
                            Style.Object(dict{"width": JsValue.toUnknown(itemWidth)}),
                            index > 0 ? RescriptUi.plMd : Style.False,
                            index < length - 1 ? divider : Style.False,
                          ])}
                        >
                          <Item livestream position=index focusProps />
                        </NativeView>
                      )}
                    </GenericGallery.ItemView>,
                  )
                | _ => None
                }
              )
              ->React.array}
            </GenericGallery.RootView>
          }}
        </NativeView>
      </Bleed>
    </NativeView>
  }
}

let \"LiveNowRow" = make
