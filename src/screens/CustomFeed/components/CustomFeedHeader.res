module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module SavedFeed = RescriptAtproto.SavedFeed
module Header = LayoutHeaderUi

type emptyProps = {}

let \"CustomFeedHeaderSkeleton" = React.component((_: emptyProps) => {
  let t = RescriptUi.useTheme()
  <Header.Outer>
    <Header.BackButton />
    <Header.Content>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.roundedSm,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(dict{"height": Bindings.JsValue.toUnknown(40)}),
        ])}
      />
    </Header.Content>
    <Header.Slot>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          RescriptUi.roundedFull,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(
            dict{"height": Bindings.JsValue.toUnknown(34), "width": Bindings.JsValue.toUnknown(34)},
          ),
        ])}
      >
        {React.jsx(
          SvgIconPin.\"Pin_Stroke2_Corner0_Rounded",
          dict{
            "size": Bindings.JsValue.toUnknown("lg"),
            "fill": Bindings.JsValue.toUnknown(
              t.atoms->RescriptUi.textContrastLow->RescriptUi.color,
            ),
          },
        )}
      </Bindings.NativeView>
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
  | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) => uri
  | _ => ""
  }
  let (likeUri, setLikeUri) = Bindings.ReactState.useStringState(initialLikeUri)
  let baseLikes = switch FeedSourceInfo.likeCount(info) {
  | Nullable.Value(count) if Bindings.JsValue.isTruthy(count) => count
  | _ => 0.
  }
  let likeCount =
    baseLikes + if (
      Bindings.JsValue.isTruthy(likeUri) &&
      !Bindings.JsValue.isTruthy(CustomFeedHeaderUi.likeUri(info))
    ) {
      1.
    } else if (
      !Bindings.JsValue.isTruthy(likeUri) &&
      Bindings.JsValue.isTruthy(CustomFeedHeaderUi.likeUri(info))
    ) {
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
  | Some(config) if Bindings.JsValue.isTruthy(config) =>
    Bindings.JsValue.isTruthy(SavedFeed.pinned(config))
      ? SavedPinned(config)
      : SavedUnpinned(config)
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
  let metric = event =>
    ax->PostUi.metric(event, dict{"feedUrl": Bindings.JsValue.toUnknown(FeedSourceInfo.uri(info))})
  let onToggleSaved = Bindings.NativeControl.createAwaitGuard(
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
        metric("feed:unsave")
      | Unsaved =>
        ProfileListMenuUi.showToast(l(Lingui.msgTag`Saved to your feeds`))
        metric("feed:save")
      }
    },
    err => {
      ProfileListMenuUi.showErrorToast(
        l(
          Lingui.msgTag`There was an issue updating your feeds, please check your internet connection and try again.`,
        ),
        {kind: #error},
      )
      ProfileListMenuUi.logError(
        "Failed to update feeds",
        {message: Bindings.JsValue.toUnknown(err)},
      )
    },
  )
  let onTogglePinned = () => {
    let pinned = ref(true)
    Bindings.NativeControl.createAwaitGuard(
      () => {
        haptics.confirm()
        switch feedState {
        | SavedUnpinned(config) | SavedPinned(config) =>
          pinned := !Bindings.JsValue.isTruthy(SavedFeed.pinned(config))
          updateSavedFeeds([CustomFeedHeaderUi.SavedRecord.pin(config, pinned.contents)])
        | Unsaved =>
          addSavedFeeds([{SavedFeed.kind: #feed, value: FeedSourceInfo.uri(info), pinned: true}])
        }
      },
      () => {
        if pinned.contents {
          ProfileListMenuUi.showToast(
            l(Lingui.msgTag`Pinned ${Lingui.Text(FeedSourceInfo.displayName(info))} to Home`),
          )
          metric("feed:pin")
        } else {
          ProfileListMenuUi.showToast(
            l(Lingui.msgTag`Unpinned ${Lingui.Text(FeedSourceInfo.displayName(info))} from Home`),
          )
          metric("feed:unpin")
        }
      },
      e => {
        ProfileListMenuUi.showErrorToast(
          l(Lingui.msgTag`There was an issue contacting the server`),
          {kind: #error},
        )
        ProfileListMenuUi.logError(
          "Failed to toggle pinned feed",
          {message: Bindings.JsValue.toUnknown(e)},
        )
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
            Style.Object(dict{"top": Bindings.JsValue.toUnknown(0)}),
          ]),
        ),
      ])}
    >
      <Header.Outer>
        <Header.BackButton />
        <Header.Content align=#left>
          {isTrending
            ? <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.flexRow,
                  RescriptUi.alignCenter,
                  RescriptUi.gapSm,
                ])}
              >
                <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
                  <RescriptUi.Text style={titleStyle()} numberOfLines=2. emoji=true>
                    {React.string(FeedSourceInfo.displayName(info))}
                  </RescriptUi.Text>
                </Bindings.NativeView>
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
              </Bindings.NativeView>
            : <CustomFeedHeaderUi.RenderButton
                label={l(Lingui.msgTag`Open feed info screen`)}
                style={Style.Array([
                  RescriptUi.justifyStart,
                  Style.Object(
                    dict{
                      "paddingVertical": Bindings.JsValue.toUnknown(
                        ContactDiscoveryUi.isWeb ? 2 : 4,
                      ),
                      "paddingRight": Bindings.JsValue.toUnknown(8),
                    },
                  ),
                ])}
                onPress=openInfo
              >
                {({pressed, hovered}) => <>
                  <Bindings.NativeView
                    style={Style.Array([
                      RescriptUi.absolute,
                      RescriptUi.inset0,
                      RescriptUi.roundedSm,
                      CustomFeedHeaderUi.transitionAll,
                      Style.Object(t.atoms.bg_contrast_25),
                      Style.Object(
                        dict{
                          "opacity": Bindings.JsValue.toUnknown(0),
                          "left": Bindings.JsValue.toUnknown(ContactDiscoveryUi.isWeb ? -2 : -4),
                          "right": Bindings.JsValue.toUnknown(0),
                        },
                      ),
                      pressed
                        ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(1)})
                        : Style.False,
                      hovered
                        ? Style.Object(
                            dict{
                              "opacity": Bindings.JsValue.toUnknown(1),
                              "transform": Bindings.JsValue.toUnknown([
                                dict{"scaleX": 1.01},
                                dict{"scaleY": 1.1},
                              ]),
                            },
                          )
                        : Style.False,
                    ])}
                  />
                  <Bindings.NativeView
                    style={Style.Array([
                      RescriptUi.flex1,
                      RescriptUi.flexRow,
                      RescriptUi.alignCenter,
                      RescriptUi.gapSm,
                    ])}
                  >
                    {switch FeedSourceInfo.avatar(info) {
                    | Nullable.Value(avatar) if Bindings.JsValue.isTruthy(avatar) =>
                      <CustomFeedDialogUi.UserAvatar
                        size=36. kind=#algo avatar={Nullable.make(avatar)}
                      />
                    | raw => Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(raw))
                    }}
                    <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
                      <RescriptUi.Text style={titleStyle()} numberOfLines=2. emoji=true>
                        {React.string(FeedSourceInfo.displayName(info))}
                      </RescriptUi.Text>
                      <Bindings.NativeView
                        style={Style.Array([RescriptUi.flexRow, RescriptUi.gap2xs])}
                      >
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
                          ? <Bindings.NativeView
                              style={Style.Array([
                                RescriptUi.flexRow,
                                RescriptUi.alignCenter,
                                Style.Object(dict{"gap": Bindings.JsValue.toUnknown(2)}),
                              ])}
                            >
                              {React.jsx(
                                SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
                                dict{
                                  "size": Bindings.JsValue.toUnknown("xs"),
                                  "fill": Bindings.JsValue.toUnknown(
                                    Bindings.JsValue.isTruthy(likeUri)
                                      ? AvatarReadOnlyUi.pink(t.palette)
                                      : t.atoms->RescriptUi.textContrastLow->RescriptUi.color,
                                  ),
                                  "style": Bindings.JsValue.toUnknown([
                                    dict{"width": 14, "height": 14},
                                  ]),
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
                                {React.string(TopicPickerUi.formatCount(i18n, likeCount))}
                              </RescriptUi.Text>
                            </Bindings.NativeView>
                          : React.null}
                      </Bindings.NativeView>
                    </Bindings.NativeView>
                    {React.jsx(
                      SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
                      dict{
                        "size": Bindings.JsValue.toUnknown("md"),
                        "fill": Bindings.JsValue.toUnknown(
                          t.atoms.text_contrast_high->RescriptUi.color,
                        ),
                      },
                    )}
                  </Bindings.NativeView>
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
                          "label": Bindings.JsValue.toUnknown(
                            l(Lingui.msgTag`Open feed options menu`),
                          ),
                          "size": Bindings.JsValue.toUnknown("small"),
                          "variant": Bindings.JsValue.toUnknown("ghost"),
                          "shape": Bindings.JsValue.toUnknown("square"),
                          "color": Bindings.JsValue.toUnknown("secondary"),
                          "children": Bindings.JsValue.toUnknown(
                            React.jsx(
                              SvgIconPin.\"Pin_Filled_Corner0_Rounded",
                              dict{
                                "size": Bindings.JsValue.toUnknown("lg"),
                                "fill": Bindings.JsValue.toUnknown(t.palette.primary_500),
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
                    "width": Bindings.JsValue.toUnknown("auto"),
                    "minWidth": Bindings.JsValue.toUnknown(450),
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
          onOpenShareSheet={AccountSecurityUi.isNative
            ? Some(() => BadgeUi.openDialog(shareSheetControl))
            : None}
        />
      </BadgeUi.DialogScrollableInner>
    </BadgeUi.DialogOuter>
    {AccountSecurityUi.isNative
      ? <CustomFeedHeaderUi.ShareSheet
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
      : Bindings.ReactElements.falseNode}
  </>
})

let make = \"CustomFeedHeader"
