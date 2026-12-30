module Style = NativeStyle
module Lingui = Bindings.Lingui
module SavedFeed = RescriptAtproto.SavedFeed
module Header = LayoutHeaderUi

type emptyProps = {}

let \"CustomFeedHeaderSkeleton" = React.component((_: emptyProps) => {
  let t = RescriptUi.useTheme()
  <Header.Outer>
    <Header.BackButton />
    <Header.Content>
      <NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.roundedSm,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(dict{"height": JsValue.toUnknown(40)}),
        ])}
      />
    </Header.Content>
    <Header.Slot>
      <NativeView
        style={Style.Array([
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          RescriptUi.roundedFull,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(dict{"height": JsValue.toUnknown(34), "width": JsValue.toUnknown(34)}),
        ])}
      >
        {React.jsx(
          SvgIconPin.\"Pin_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("lg"),
            "fill": JsValue.toUnknown(t.atoms->RescriptUi.textContrastLow->RescriptUi.color),
          },
        )}
      </NativeView>
    </Header.Slot>
  </Header.Outer>
})

module Skeleton = {
  let make = \"CustomFeedHeaderSkeleton"
}

type feedState = Unsaved | SavedUnpinned(SavedFeed.t) | SavedPinned(SavedFeed.t)
type props = {info: FeedSourceInfo.t, isTrending: bool}

let \"CustomFeedHeader" = React.component(({info, isTrending}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {hasSession} = StarterPackHeaderUi.useSession()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let infoControl = BadgeUi.useDialogControl()
  let shareSheetControl = BadgeUi.useDialogControl()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let {data: preferences} = ProfileListScreenUi.usePreferencesQuery()
  let initialLikeUri = switch CustomFeedHeaderUi.likeUri(info) {
  | Nullable.Value(uri) if JsValue.isTruthy(uri) => uri
  | _ => ""
  }
  let (likeUri, setLikeUri) = ReactState.useStringState(initialLikeUri)
  let baseLikes = switch FeedSourceInfo.likeCount(info) {
  | Nullable.Value(count) if JsValue.isTruthy(count) => count
  | _ => 0.
  }
  let likeCount =
    baseLikes + if (
      JsValue.isTruthy(likeUri) && !JsValue.isTruthy(CustomFeedHeaderUi.likeUri(info))
    ) {
      1.
    } else if !JsValue.isTruthy(likeUri) && JsValue.isTruthy(CustomFeedHeaderUi.likeUri(info)) {
      -1.
    } else {
      0.
    }
  let addMutation = ProfileListMenuUi.useAddSavedFeedsMutation()
  let addSavedFeeds = ProfileListMenuUi.mutationAsync(addMutation)
  let isAddSavedFeedPending = ProfileListMenuUi.mutationPending(addMutation)
  let removeMutation = ProfileListMenuUi.useRemoveFeedMutation()
  let removeFeed = ProfileListMenuUi.mutationAsync(removeMutation)
  let isRemovePending = ProfileListMenuUi.mutationPending(removeMutation)
  let updateMutation = ProfileListMenuUi.useUpdateSavedFeedsMutation()
  let updateSavedFeeds = ProfileListMenuUi.mutationAsync(updateMutation)
  let isUpdateFeedPending = ProfileListMenuUi.mutationPending(updateMutation)
  let isFeedStateChangePending = isAddSavedFeedPending || isRemovePending || isUpdateFeedPending
  let savedFeedConfig =
    preferences
    ->Nullable.toOption
    ->Option.flatMap(ProfileListMenuUi.savedFeeds)
    ->Option.flatMap(feeds =>
      feeds->Array.find(f => SavedFeed.value(f) == FeedSourceInfo.uri(info))
    )
  let feedState = switch savedFeedConfig {
  | Some(config) if JsValue.isTruthy(config) =>
    JsValue.isTruthy(SavedFeed.pinned(config)) ? SavedPinned(config) : SavedUnpinned(config)
  | _ => Unsaved
  }
  let isPinned = switch feedState {
  | SavedPinned(_) => true
  | Unsaved | SavedUnpinned(_) => false
  }
  let savedLabel = () =>
    switch feedState {
    | Unsaved => l(Lingui.msgTag`Save to my feeds`)
    | SavedUnpinned(_) | SavedPinned(_) => l(Lingui.msgTag`Remove from my feeds`)
    }
  let savedIcon = switch feedState {
  | Unsaved => SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"
  | SavedUnpinned(_) | SavedPinned(_) => SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"
  }
  let metric = (event: MetricEvent.event<FeedMetricPayloads.plainChange>) =>
    ax->PostUi.metricEvent(event, {feedUrl: FeedSourceInfo.uri(info)})
  let onToggleSaved = NativeControl.createAwaitGuard(
    () => {
      haptics.confirm()
      switch feedState {
      | SavedUnpinned(config) | SavedPinned(config) => removeFeed(config)
      | Unsaved =>
        addSavedFeeds([{SavedFeed.kind: #feed, value: FeedSourceInfo.uri(info), pinned: false}])
      }
    },
    () => {
      switch feedState {
      | SavedUnpinned(_) | SavedPinned(_) =>
        ProfileListMenuUi.showToast(l(Lingui.msgTag`Removed from your feeds`))
        metric(MetricEvent.feedUnsave)
      | Unsaved =>
        ProfileListMenuUi.showToast(l(Lingui.msgTag`Saved to your feeds`))
        metric(MetricEvent.feedSave)
      }
    },
    err => {
      ProfileListMenuUi.showErrorToast(
        l(
          Lingui.msgTag`There was an issue updating your feeds, please check your internet connection and try again.`,
        ),
        {kind: #error},
      )
      ProfileListMenuUi.logError("Failed to update feeds", {message: JsValue.toUnknown(err)})
    },
  )
  let onTogglePinned = () => {
    let pinned = ref(true)
    NativeControl.createAwaitGuard(
      () => {
        haptics.confirm()
        switch feedState {
        | SavedUnpinned(config) | SavedPinned(config) =>
          pinned := !JsValue.isTruthy(SavedFeed.pinned(config))
          updateSavedFeeds([SavedFeed.withPinned(config, pinned.contents)])
        | Unsaved =>
          addSavedFeeds([{SavedFeed.kind: #feed, value: FeedSourceInfo.uri(info), pinned: true}])
        }
      },
      () => {
        if pinned.contents {
          ProfileListMenuUi.showToast(
            l(Lingui.msgTag`Pinned ${Lingui.Text(FeedSourceInfo.displayName(info))} to Home`),
          )
          metric(MetricEvent.feedPin)
        } else {
          ProfileListMenuUi.showToast(
            l(Lingui.msgTag`Unpinned ${Lingui.Text(FeedSourceInfo.displayName(info))} from Home`),
          )
          metric(MetricEvent.feedUnpin)
        }
      },
      e => {
        ProfileListMenuUi.showErrorToast(
          l(Lingui.msgTag`There was an issue contacting the server`),
          {kind: #error},
        )
        ProfileListMenuUi.logError("Failed to toggle pinned feed", {message: JsValue.toUnknown(e)})
      },
    )()
  }
  let openInfo = () => {
    haptics.tap()
    BadgeUi.openDialog(infoControl)
  }
  let titleStyle = () => Style.Array([
    RescriptUi.textMd,
    RescriptUi.fontBold,
    RescriptUi.leadingSnug,
    gtMobile ? RescriptUi.textLg : Style.False,
  ])
  <>
    <CustomFeedHeaderUi.Center
      style={Style.Array([
        Style.Object(t.atoms.bg),
        RescriptUi.z10,
        RescriptUi.web(
          Style.Array([
            CustomFeedHeaderUi.sticky,
            RescriptUi.z10,
            Style.Object(dict{"top": JsValue.toUnknown(0)}),
          ]),
        ),
      ])}
    >
      <Header.Outer>
        <Header.BackButton />
        <Header.Content align=#left>
          {isTrending
            ? <NativeView
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.flexRow,
                  RescriptUi.alignCenter,
                  RescriptUi.gapSm,
                ])}
              >
                <NativeView style={Style.Array([RescriptUi.flex1])}>
                  <RescriptUi.Text style={titleStyle()} numberOfLines=2. emoji=true>
                    {React.string(FeedSourceInfo.displayName(info))}
                  </RescriptUi.Text>
                </NativeView>
                <CustomFeedHeaderUi.Button
                  label={l(Lingui.msgTag`Open feed info screen`)}
                  size=#medium
                  shape=#round
                  color=#secondary
                  variant=#ghost
                  onPress=openInfo
                >
                  <CustomFeedDialogUi.ButtonIcon
                    icon=SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"
                  />
                </CustomFeedHeaderUi.Button>
              </NativeView>
            : <CustomFeedHeaderUi.RenderButton
                label={l(Lingui.msgTag`Open feed info screen`)}
                style={Style.Array([
                  RescriptUi.justifyStart,
                  Style.Object(
                    dict{
                      "paddingVertical": JsValue.toUnknown(ContactDiscoveryUi.isWeb ? 2 : 4),
                      "paddingRight": JsValue.toUnknown(8),
                    },
                  ),
                ])}
                onPress=openInfo
              >
                {({pressed, hovered}) => <>
                  <NativeView
                    style={Style.Array([
                      RescriptUi.absolute,
                      RescriptUi.inset0,
                      RescriptUi.roundedSm,
                      CustomFeedHeaderUi.transitionAll,
                      Style.Object(t.atoms.bg_contrast_25),
                      Style.Object(
                        dict{
                          "opacity": JsValue.toUnknown(0),
                          "left": JsValue.toUnknown(ContactDiscoveryUi.isWeb ? -2 : -4),
                          "right": JsValue.toUnknown(0),
                        },
                      ),
                      pressed ? Style.Object(dict{"opacity": JsValue.toUnknown(1)}) : Style.False,
                      hovered
                        ? Style.Object(
                            dict{
                              "opacity": JsValue.toUnknown(1),
                              "transform": JsValue.toUnknown([
                                dict{"scaleX": 1.01},
                                dict{"scaleY": 1.1},
                              ]),
                            },
                          )
                        : Style.False,
                    ])}
                  />
                  <NativeView
                    style={Style.Array([
                      RescriptUi.flex1,
                      RescriptUi.flexRow,
                      RescriptUi.alignCenter,
                      RescriptUi.gapSm,
                    ])}
                  >
                    {switch FeedSourceInfo.avatar(info) {
                    | Nullable.Value(avatar) if JsValue.isTruthy(avatar) =>
                      <CustomFeedDialogUi.UserAvatar
                        size=36. kind=#algo avatar={Nullable.make(avatar)}
                      />
                    | raw => ReactElements.FalsyChild.make(JsValue.toUnknown(raw))
                    }}
                    <NativeView style={Style.Array([RescriptUi.flex1])}>
                      <RescriptUi.Text style={titleStyle()} numberOfLines=2. emoji=true>
                        {React.string(FeedSourceInfo.displayName(info))}
                      </RescriptUi.Text>
                      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gap2xs])}>
                        <RescriptUi.Text
                          style={Style.Array([
                            RescriptUi.flexShrink,
                            RescriptUi.textSm,
                            RescriptUi.leadingSnug,
                            Style.Object(t.atoms.text_contrast_high),
                          ])}
                          numberOfLines=1.
                        >
                          {React.string(
                            Handles.sanitizeHandle(
                              FeedSourceInfo.creatorHandle(info),
                              Some("@"),
                              None,
                            ),
                          )}
                        </RescriptUi.Text>
                        {likeCount > 0.
                          ? <NativeView
                              style={Style.Array([
                                RescriptUi.flexRow,
                                RescriptUi.alignCenter,
                                Style.Object(dict{"gap": JsValue.toUnknown(2)}),
                              ])}
                            >
                              {React.jsx(
                                SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
                                dict{
                                  "size": JsValue.toUnknown("xs"),
                                  "fill": JsValue.toUnknown(
                                    JsValue.isTruthy(likeUri)
                                      ? AvatarReadOnlyUi.pink(t.palette)
                                      : t.atoms->RescriptUi.textContrastLow->RescriptUi.color,
                                  ),
                                  "style": JsValue.toUnknown([dict{"width": 14, "height": 14}]),
                                },
                              )}
                              <RescriptUi.Text
                                style={Style.Array([
                                  RescriptUi.textSm,
                                  RescriptUi.leadingSnug,
                                  Style.Object(t.atoms.text_contrast_high),
                                ])}
                                numberOfLines=1.
                              >
                                {React.string(Format.formatCount(i18n, likeCount))}
                              </RescriptUi.Text>
                            </NativeView>
                          : React.null}
                      </NativeView>
                    </NativeView>
                    {React.jsx(
                      SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
                      dict{
                        "size": JsValue.toUnknown("md"),
                        "fill": JsValue.toUnknown(t.atoms.text_contrast_high->RescriptUi.color),
                      },
                    )}
                  </NativeView>
                </>}
              </CustomFeedHeaderUi.RenderButton>}
        </Header.Content>
        {!isTrending && hasSession
          ? <Header.Slot>
              {switch feedState {
              | SavedPinned(_) =>
                <CustomFeedHeaderUi.MenuRoot>
                  <ConvoUi.Trigger label={l(Lingui.msgTag`Open feed options menu`)}>
                    {({props}) =>
                      React.jsx(
                        RescriptUi.rawButton,
                        dict{
                          ...props,
                          "label": JsValue.toUnknown(l(Lingui.msgTag`Open feed options menu`)),
                          "size": JsValue.toUnknown("small"),
                          "variant": JsValue.toUnknown("ghost"),
                          "shape": JsValue.toUnknown("square"),
                          "color": JsValue.toUnknown("secondary"),
                          "children": JsValue.toUnknown(
                            React.jsx(
                              SvgIconPin.\"Pin_Filled_Corner0_Rounded",
                              dict{
                                "size": JsValue.toUnknown("lg"),
                                "fill": JsValue.toUnknown(t.palette.primary_500),
                              },
                            ),
                          ),
                        },
                      )}
                  </ConvoUi.Trigger>
                  <ConvoUi.Outer>
                    <ConvoUi.Item
                      disabled=isFeedStateChangePending
                      label={l(Lingui.msgTag`Unpin from home`)}
                      onPress={() => onTogglePinned()->ignore}
                    >
                      <ConvoUi.ItemText>
                        {React.string(l(Lingui.msgTag`Unpin from home`))}
                      </ConvoUi.ItemText>
                      <ProfileListMenuUi.MenuItemIcon
                        icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" position=#right
                      />
                    </ConvoUi.Item>
                    <ConvoUi.Item
                      disabled=isFeedStateChangePending
                      label={savedLabel()}
                      onPress={() => onToggleSaved()->ignore}
                    >
                      <ConvoUi.ItemText>{React.string(savedLabel())}</ConvoUi.ItemText>
                      <ProfileListMenuUi.MenuItemIcon icon=savedIcon position=#right />
                    </ConvoUi.Item>
                  </ConvoUi.Outer>
                </CustomFeedHeaderUi.MenuRoot>
              | Unsaved | SavedUnpinned(_) =>
                <CustomFeedHeaderUi.Button
                  label={l(Lingui.msgTag`Pin to Home`)}
                  size=#small
                  variant=#ghost
                  shape=#square
                  color=#secondary
                  onPress={() => onTogglePinned()->ignore}
                >
                  <CustomFeedDialogUi.ButtonIcon
                    icon=SvgIconPin.\"Pin_Stroke2_Corner0_Rounded" size=#lg
                  />
                </CustomFeedHeaderUi.Button>
              }}
            </Header.Slot>
          : React.null}
      </Header.Outer>
    </CustomFeedHeaderUi.Center>
    <BadgeUi.DialogOuter control=infoControl nativeOptions={{preventExpansion: true}}>
      <CustomFeedHeaderUi.DialogHandle />
      <BadgeUi.DialogScrollableInner
        label={l(Lingui.msgTag`Feed menu`)}
        style={Style.Array([
          RescriptUi.wFull,
          gtMobile
            ? RescriptUi.web(
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown("auto"),
                    "minWidth": JsValue.toUnknown(450),
                  },
                ),
              )
            : Style.False,
        ])}
      >
        <CustomFeedDialogInner
          info
          likeUri
          setLikeUri
          likeCount
          isPinned
          isTrending
          onTogglePinned={() => onTogglePinned()->ignore}
          isFeedStateChangePending
          onOpenShareSheet={AppEnv.isNative
            ? Some(() => BadgeUi.openDialog(shareSheetControl))
            : None}
        />
      </BadgeUi.DialogScrollableInner>
    </BadgeUi.DialogOuter>
    {AppEnv.isNative
      ? <ShareSheet
          control=shareSheetControl
          subject={{
            kind: #feed,
            uri: FeedSourceInfo.uri(info),
            authorDid: FeedSourceInfo.creatorDid(info),
            url: UrlHelpers.toShareUrl(CustomFeedDialogUi.route(info).href),
            title: l(
              Lingui.msg({
                message: Lingui.macroTemplate`“${Lingui.Text(
                  FeedSourceInfo.displayName(info),
                )}” feed by @${Lingui.Text(FeedSourceInfo.creatorHandle(info))} on Bluesky`,
                comment: "Prefilled subject line when sharing a feed to email or Reddit",
              }),
            ),
          }}
        />
      : ReactElements.falseNode}
  </>
})

let make = \"CustomFeedHeader"
