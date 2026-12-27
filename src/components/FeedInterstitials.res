module Style = NativeStyle
module Profile = ProfileModeration
module FeedView = RescriptAtproto.FeedView

type emptyProps = {}

let mobileCardWidth = 165.0
let finalCardWidth = 120.0
let cardSlidePadding = Style.Array([RescriptUi.ptMd, RescriptUi.pbLg])
let mobileWidth = Style.Object(dict{"width": JsValue.toUnknown(mobileCardWidth)})
let finalWidth = Style.Object(dict{"width": JsValue.toUnknown(finalCardWidth)})

// The current application query contracts, not third-party API bindings.
type suggestion = {actor: Profile.view, recId?: string}

type suggestedQuery = {
  profiles: array<suggestion>,
  recId: option<string>,
  onDismiss: string => unit,
  isLoading: bool,
  error: Null.t<JsError.t>,
}

type actorOptions = {did: string}

@module("#/state/queries/suggested-follows")
external useSuggestedFollows: actorOptions => suggestedQuery =
  "useSuggestedFollowsByActorWithDismiss"

type discoverData = {actors: array<Profile.view>, recId: option<string>}
type discoverQuery = {data: option<discoverData>, isLoading: bool, error: Null.t<JsError.t>}

@module("#/state/queries/trending/useGetSuggestedUsersForDiscoverQuery")
external useDiscover: unit => discoverQuery = "useGetSuggestedUsersForDiscoverQuery"

@module("#/alf") @scope("atoms") external marginBottomAuto: Style.t = "mb_auto"
type gutters = (float, [#base])
@module("#/alf") external useGutters: gutters => Style.t = "useGutters"
type logger
@get external analyticsLogger: PostUi.analytics => logger = "logger"
@send external debug: (logger, string) => unit = "debug"

module BlockDrawerGesture = {
  type props = {children: React.element}

  @module("#/view/shell/BlockDrawerGesture")
  external make: React.component<props> = "BlockDrawerGesture"
}

module GalleryRoot = {
  let make = GenericGallery.\"Root"
}

module GalleryItem = {
  let make = GenericGallery.\"Item"
}

module GalleryBleed = {
  let make = GenericGallery.\"Bleed"
}

module FeedAvatarPlaceholder = {
  let make = FeedCard.\"AvatarPlaceholder"
}

module FeedTitlePlaceholder = {
  let make = FeedCard.\"TitleAndBylinePlaceholder"
}

module FeedDescriptionPlaceholder = {
  let make = FeedCard.\"DescriptionPlaceholder"
}

module FeedLink = {
  type props = {
    view: FeedView.t,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/FeedCard") external make: React.component<props> = "Link"
}

module FeedDescription = {
  type props = {description?: string, numberOfLines: float}
  @module("#/components/FeedCard") external make: React.component<props> = "Description"
}

module FeedTitle = {
  type props = {title: string, creator: FeedView.creator, uri: string}
  @module("#/components/FeedCard") external make: React.component<props> = "TitleAndByline"
}

module RenderButton = {
  type props = {
    label: string,
    onPress: RescriptUi.gestureEvent => unit,
    style?: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module FocusButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    ref: ReactRef.callback<unknown>,
    tabIndex: option<int>,
    onFocus: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Button = {
  type props = {label: string, onPress: unit => unit, style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

@module("#/lib/routes/navigation")
external getTabNavigationAction: string => ReactNavigation.action = "getTabNavigationAction"

let arrowRight = SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"
let hashtag = SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded"
let closeIcon = SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"

let icon = (~size=?, ~fill=?, component) => {
  let props = dict{}
  size->Option.forEach(v => Dict.set(props, "size", JsValue.toUnknown(v)))
  fill->Option.forEach(v => Dict.set(props, "fill", JsValue.toUnknown(v)))
  React.jsx(component, props)
}

let conditionalStyle = (condition, style) => condition ? style : Style.False
let arrayElement = items => React.array(items)

module CardOuter = {
  type props = {children?: React.element, style?: Style.t}

  @react.componentWithProps
  let make = ({?children, ?style}: props) => {
    let theme = RescriptUi.useTheme()
    let {gtMobile} = RescriptUi.useBreakpoints()
    <NativeView
      testID="CardOuter"
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.wFull,
        RescriptUi.pMd,
        RescriptUi.roundedXl,
        RescriptUi.border,
        Style.Object(theme.atoms.bg),
        Style.Object(RescriptUi.shadowMd(theme.atoms)),
        Style.Object(theme.atoms.border_contrast_low),
        conditionalStyle(!gtMobile, mobileWidth),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children->Option.getOr(React.null)}
    </NativeView>
  }
}

@react.componentWithProps
let \"SuggestedFollowPlaceholder" = (_: emptyProps) =>
  <CardOuter>
    <ProfileCardMain.OuterView>
      <NativeView.Styled
        style={Style.Array([
          RescriptUi.flexCol,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          RescriptUi.pbSm,
          marginBottomAuto,
        ])}
      >
        <ProfileCardMain.AvatarPlaceholderView size=88.0 />
        <ProfileCardMain.NamePlaceholderView />
        <NativeView.Styled style={Style.Array([RescriptUi.wFull])}>
          <ProfileCardMain.DescriptionPlaceholderView numberOfLines=2.0 />
        </NativeView.Styled>
      </NativeView.Styled>
      <ProfileCardMain.FollowButtonPlaceholderView />
    </ProfileCardMain.OuterView>
  </CardOuter>

module FollowPlaceholder = {
  let make = \"SuggestedFollowPlaceholder"
}

@react.componentWithProps
let \"SuggestedFeedsCardPlaceholder" = (_: emptyProps) =>
  <CardOuter style={Style.Array([RescriptUi.gapSm])}>
    <FeedCard.CardHeader>
      <FeedAvatarPlaceholder />
      <FeedTitlePlaceholder creator=true />
    </FeedCard.CardHeader>
    <FeedDescriptionPlaceholder />
  </CardOuter>

module FeedsPlaceholder = {
  let make = \"SuggestedFeedsCardPlaceholder"
}

type viewContext = [#profile | #profileHeader | #feed]
type logContext = [#DiscoverInterstitial | #ProfileHeader | #ProfileInterstitial]

let logContextFor = context =>
  switch context {
  | #feed => #DiscoverInterstitial
  | #profileHeader => #ProfileHeader
  | #profile => #ProfileInterstitial
  }

module SuggestedFollowCard = {
  type props = {
    profile: suggestion,
    position: int,
    logContext: logContext,
    onDismiss?: string => unit,
    focusProps: GenericGallery.itemFocusProps,
  }

  @react.componentWithProps
  let make = ({profile, position, logContext, ?onDismiss, focusProps}: props) => {
    let theme = RescriptUi.useTheme()
    let analytics = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let moderationOpts = PostUi.useModerationOpts()
    let cursorStyle = GenericGallery.useItemCursorStyle()
    switch moderationOpts->Nullable.toOption {
    | None => React.null
    | Some(moderationOpts) =>
      <NativeView.Styled style={Style.Array([RescriptUi.flexGrow, cardSlidePadding, mobileWidth])}>
        <ProfileCardMain.LinkView
          profile=profile.actor
          ref=focusProps.focusRef
          tabIndex=?focusProps.tabIndex
          onFocus=focusProps.onFocus
          onPress={_ =>
            PostUi.metric(
              analytics,
              "suggestedUser:press",
              dict{
                "logContext": JsValue.toUnknown(logContext),
                "recId": JsValue.toUnknown(profile.recId),
                "position": JsValue.toUnknown(position),
                "suggestedDid": JsValue.toUnknown(Profile.did(profile.actor)),
                "category": JsValue.toUnknown(Null.null),
              },
            )}
          style={Style.Array([RescriptUi.flexGrow, cursorStyle])}
        >
          {ReactElements.RenderChild.renderer(({hovered, pressed}: RescriptUi.interaction) =>
            <CardOuter
              style={Style.Array([
                conditionalStyle(
                  hovered || pressed,
                  Style.Object(RescriptUi.borderContrastHigh(theme.atoms)),
                ),
              ])}
            >
              <ProfileCardMain.OuterView>
                {switch onDismiss {
                | None => React.null
                | Some(dismiss) =>
                  <RenderButton
                    label={translate(Lingui.msgTag`Dismiss this suggestion`)}
                    onPress={event => {
                      BadgeUi.preventDefault(event)
                      dismiss(Profile.did(profile.actor))
                      PostUi.metric(
                        analytics,
                        "suggestedUser:dismiss",
                        dict{
                          "logContext": JsValue.toUnknown(logContext),
                          "position": JsValue.toUnknown(position),
                          "suggestedDid": JsValue.toUnknown(Profile.did(profile.actor)),
                          "recId": JsValue.toUnknown(profile.recId),
                        },
                      )
                    }}
                    style={Style.Array([
                      RescriptUi.absolute,
                      RescriptUi.z10,
                      RescriptUi.pXs,
                      Style.Object(
                        dict{"top": JsValue.toUnknown(-4), "right": JsValue.toUnknown(-4)},
                      ),
                    ])}
                  >
                    {({hovered: dismissHovered, pressed: dismissPressed}) =>
                      icon(
                        ~size=#xs,
                        ~fill=RescriptUi.color(
                          dismissHovered || dismissPressed
                            ? theme.atoms.text
                            : theme.atoms.text_contrast_medium,
                        ),
                        closeIcon,
                      )}
                  </RenderButton>
                }}
                <NativeView.Styled
                  style={Style.Array([
                    RescriptUi.flexCol,
                    RescriptUi.alignCenter,
                    RescriptUi.gapSm,
                    RescriptUi.pbSm,
                    marginBottomAuto,
                  ])}
                >
                  <ProfileCardMain.AvatarView
                    profile=profile.actor moderationOpts disabledPreview=true size=88.0
                  />
                  <NativeView.Styled
                    style={Style.Array([
                      RescriptUi.flexCol,
                      RescriptUi.alignCenter,
                      RescriptUi.maxWFull,
                    ])}
                  >
                    <ProfileCardMain.NameView profile=profile.actor moderationOpts />
                    <ProfileCardMain.DescriptionView
                      profile=profile.actor
                      numberOfLines=2.0
                      style={Style.Array([
                        Style.Object(theme.atoms.text_contrast_medium),
                        RescriptUi.textCenter,
                        RescriptUi.textXs,
                      ])}
                    />
                  </NativeView.Styled>
                </NativeView.Styled>
                <ProfileCardMain.FollowButtonView
                  profile=profile.actor
                  moderationOpts
                  logContext=#FeedInterstitial
                  withIcon=false
                  style={Style.Array([RescriptUi.roundedFull])}
                  onFollow={() =>
                    PostUi.metric(
                      analytics,
                      "suggestedUser:follow",
                      dict{
                        "logContext": JsValue.toUnknown(logContext),
                        "location": JsValue.toUnknown("Profile"),
                        "recId": JsValue.toUnknown(profile.recId),
                        "position": JsValue.toUnknown(position),
                        "suggestedDid": JsValue.toUnknown(Profile.did(profile.actor)),
                        "category": JsValue.toUnknown(Null.null),
                      },
                    )}
                />
              </ProfileCardMain.OuterView>
            </CardOuter>
          )}
        </ProfileCardMain.LinkView>
      </NativeView.Styled>
    }
  }
}

module SeeMoreCard = {
  type props = {onPress: unit => unit, focusProps: GenericGallery.itemFocusProps}

  @react.componentWithProps
  let make = ({onPress, focusProps}: props) => {
    let {translate} = Lingui.useLingui()
    let cursorStyle = GenericGallery.useItemCursorStyle()
    <FocusButton
      label={translate(Lingui.msgTag`Browse more accounts`)}
      onPress
      ref=focusProps.focusRef
      tabIndex=focusProps.tabIndex
      onFocus=focusProps.onFocus
      style={Style.Array([
        RescriptUi.flexGrow,
        RescriptUi.flexCol,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.gapSm,
        RescriptUi.pMd,
        RescriptUi.roundedXl,
        cursorStyle,
      ])}
    >
      <ButtonIcon icon=arrowRight size=#lg />
      <ButtonText
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.fontMedium,
          RescriptUi.leadingSnug,
          RescriptUi.textCenter,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`See more`)}
      </ButtonText>
    </FocusButton>
  }
}

type gridProps = {
  isSuggestionsLoading: bool,
  error: Null.t<JsError.t>,
  profiles: array<suggestion>,
  recId?: string,
  totalProfileCount?: int,
  viewContext?: viewContext,
  onDismiss?: string => unit,
  isVisible?: bool,
  onRequestHide?: unit => unit,
}

type gridPhase = Hidden | Loading | Suggestions(array<suggestion>)

module ProfileGridView = {
  @react.componentWithProps
  let make = (
    {
      isSuggestionsLoading,
      error,
      profiles,
      ?recId,
      ?totalProfileCount,
      ?viewContext,
      ?onDismiss,
      ?isVisible,
      ?onRequestHide,
    }: gridProps,
  ) => {
    let theme = RescriptUi.useTheme()
    let analytics = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let moderationOpts = PostUi.useModerationOpts()
    let {gtMobile} = RescriptUi.useBreakpoints()
    let gutters = useGutters((0.0, #base))
    let followDialogControl = BadgeUi.useDialogControl()
    let viewContext = viewContext->Option.getOr(#feed)
    let isVisible = isVisible->Option.getOr(true)
    let isLoading = isSuggestionsLoading || !JsValue.isTruthy(moderationOpts)
    let profileHeader = viewContext === #profileHeader
    let maxLength = profileHeader ? 12 : 6
    let minLength = gtMobile ? 3 : 4
    let seenProfiles = React.useRef(Set.make())
    let container = React.useRef(Null.null)
    let tracked = React.useRef(false)
    let logContext = logContextFor(viewContext)
    let fireSeen = React.useCallback6(() => {
      if !isLoading && !JsValue.isTruthy(error) && Array.length(profiles) > 0 && !tracked.current {
        tracked.current = true
        profiles
        ->Array.slice(~start=0, ~end=maxLength)
        ->Array.forEachWithIndex((profile, position) => {
          let did = Profile.did(profile.actor)
          if !(seenProfiles.current->Set.has(did)) {
            seenProfiles.current->Set.add(did)
            PostUi.metric(
              analytics,
              "suggestedUser:seen",
              dict{
                "logContext": JsValue.toUnknown(logContext),
                "recId": JsValue.toUnknown(profile.recId),
                "position": JsValue.toUnknown(position),
                "suggestedDid": JsValue.toUnknown(did),
                "category": JsValue.toUnknown(Null.null),
              },
            )
          }
        })
      }
    }, (isLoading, error, profiles, maxLength, analytics, logContext))
    React.useEffect3(() => {
      if profileHeader {
        if !isVisible {
          tracked.current = false
        } else {
          fireSeen()
        }
      }
      None
    }, (isVisible, profileHeader, fireSeen))
    React.useEffect5(() => {
      if profileHeader || isLoading || JsValue.isTruthy(error) || Array.length(profiles) === 0 {
        None
      } else {
        switch container.current {
        | Null.Null => None
        | Value(node) =>
          if IntersectionObserver.available() {
            let observerRef = ref(None)
            let observer = IntersectionObserver.make(entries => {
              if (
                entries
                ->Array.get(0)
                ->Option.mapOr(false, entry => entry.IntersectionObserver.isIntersecting)
              ) {
                fireSeen()
                observerRef.contents->Option.forEach(IntersectionObserver.disconnect)
              }
            }, {threshold: 0.5})
            observerRef := Some(observer)
            IntersectionObserver.observe(observer, node)
            Some(() => IntersectionObserver.disconnect(observer))
          } else {
            let timeout = Timer.setTimeout(fireSeen, 500.0)
            Some(() => Timer.clearTimeout(timeout))
          }
        }
      }
    }, (profileHeader, isLoading, error, Array.length(profiles), fireSeen))
    let profileCount = totalProfileCount->Option.getOr(Array.length(profiles))
    let hide = JsValue.isTruthy(error) || (!isLoading && profileCount < minLength)
    React.useEffect5(() => {
      if hide {
        onRequestHide->Option.forEach(f => f())
      }
      None
    }, (error, isLoading, onRequestHide, profileCount, minLength))
    let phase = if hide {
      Hidden
    } else if isLoading {
      Loading
    } else {
      Suggestions(profiles->Array.slice(~start=0, ~end=maxLength))
    }
    switch phase {
    | Hidden =>
      debug(analyticsLogger(analytics), "Not enough profiles to show suggested follows")
      React.null
    | Loading | Suggestions(_) =>
      let pointerEvents = AppEnv.isIos ? #auto : #"box-none"
      <GalleryBleed>
        <NativeView.RefView
          ref=container
          style={Style.Array([
            conditionalStyle(!profileHeader, RescriptUi.borderT),
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(theme.atoms.bg_contrast_25),
          ])}
          pointerEvents
        >
          <NativeView.Styled
            style={Style.Array([
              gutters,
              RescriptUi.ptMd,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.justifyBetween,
            ])}
            pointerEvents
          >
            <NativeView.Styled
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.plXs,
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([RescriptUi.flex1, RescriptUi.textMd, RescriptUi.fontSemiBold])}
              >
                {Lingui.trans(Lingui.msgTag`Suggested for you`)}
              </RescriptUi.Text>
              <RenderButton
                label={translate(Lingui.msgTag`See more suggested profiles`)}
                onPress={_ => {
                  BadgeUi.openDialog(followDialogControl)
                  PostUi.metric(
                    analytics,
                    "suggestedUser:seeMore",
                    dict{
                      "logContext": JsValue.toUnknown(logContext),
                      "recId": JsValue.toUnknown(recId),
                    },
                  )
                }}
              >
                {({hovered, pressed}) =>
                  <RescriptUi.Text
                    style={Style.Array([
                      RescriptUi.textSm,
                      RescriptUi.fontMedium,
                      Style.Object(
                        dict{
                          "color": JsValue.toUnknown(
                            hovered || pressed
                              ? RescriptUi.contrast800(theme.palette)
                              : RescriptUi.contrast500(theme.palette),
                          ),
                        },
                      ),
                    ])}
                  >
                    {Lingui.trans(Lingui.msgTag`See more`)}
                  </RescriptUi.Text>}
              </RenderButton>
            </NativeView.Styled>
          </NativeView.Styled>
          <FollowDialog.WithoutGuide control=followDialogControl />
          {switch phase {
          | Hidden => React.null
          | Loading =>
            <NativeView.ProgressChildren
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.gapSm,
                RescriptUi.pxLg,
                RescriptUi.overflowHidden,
              ])}
              accessibilityRole=#progressbar
              accessibilityLabel={translate(Lingui.msgTag`Loading suggested profiles`)}
              accessibilityHint=""
            >
              {arrayElement(
                JsArray.fromLengthWithIndex({length: Int.toFloat(maxLength)}, (_, i) =>
                  <NativeView.Styled
                    key={Int.toString(i)}
                    style={Style.Array([RescriptUi.flexShrink0, cardSlidePadding, mobileWidth])}
                  >
                    <FollowPlaceholder />
                  </NativeView.Styled>
                ),
              )}
            </NativeView.ProgressChildren>
          | Suggestions(profilesToShow) =>
            <NativeView.Styled style={Style.Array([RescriptUi.pxLg])}>
              <GalleryRoot
                snapToItems=true
                stretch=true
                label={translate(Lingui.msgTag`Suggested for you`)}
                testID="suggestedFollowsGallery"
              >
                {arrayElement(
                  profilesToShow->Array.mapWithIndex((profile, index) => {
                    let label = switch Profile.displayName(profile.actor) {
                    | Some(name) if JsValue.isTruthy(name) => name
                    | _ => Handles.sanitizeHandle(Profile.handle(profile.actor), None, None)
                    }
                    <GalleryItem key={Profile.did(profile.actor)} label>
                      {ReactElements.RenderChild.renderer(focusProps =>
                        <SuggestedFollowCard
                          profile position=index logContext ?onDismiss focusProps
                        />
                      )}
                    </GalleryItem>
                  }),
                )}
                <GalleryItem key="seeMore">
                  {ReactElements.RenderChild.renderer(focusProps =>
                    <NativeView.Styled
                      style={Style.Array([RescriptUi.flexGrow, cardSlidePadding, finalWidth])}
                    >
                      <SeeMoreCard
                        focusProps
                        onPress={() => {
                          BadgeUi.openDialog(followDialogControl)
                          PostUi.metric(
                            analytics,
                            "suggestedUser:seeMore",
                            dict{"logContext": JsValue.toUnknown(logContext)},
                          )
                        }}
                      />
                    </NativeView.Styled>
                  )}
                </GalleryItem>
              </GalleryRoot>
            </NativeView.Styled>
          }}
        </NativeView.RefView>
      </GalleryBleed>
    }
  }
}

let \"ProfileGrid" = ProfileGridView.make

module SuggestedFollowsProfileView = {
  type props = {did: string}

  @react.componentWithProps
  let make = ({did}: props) => {
    let {profiles, recId, onDismiss, isLoading, error} = useSuggestedFollows({did: did})
    <ProfileGridView
      isSuggestionsLoading=isLoading profiles ?recId error viewContext=#profile onDismiss
    />
  }
}

let \"SuggestedFollowsProfile" = SuggestedFollowsProfileView.make

module SuggestedFollowsHomeView = {
  @react.componentWithProps
  let make = (_: emptyProps) => {
    let {isLoading, data, error} = useDiscover()
    let profiles = data->Option.map(data => data.actors)
    let recId = data->Option.flatMap(data => data.recId)
    let (dismissedDids, setDismissedDids) = React.useState(() => Set.make())
    let onDismiss = React.useCallback0(did =>
      setDismissedDids(prev => {
        let next = Set.fromArray(prev->Set.toArray)
        next->Set.add(did)
        next
      })
    )
    let allProfiles = React.useMemo2(() => {
      let result = []
      for actor of Array.asIterable(profiles->Option.getOr([])) {
        result->Array.push({actor, ?recId})->ignore
      }
      result
    }, (recId, profiles))
    let filteredProfiles = React.useMemo2(
      () => allProfiles->Array.filter(p => !(dismissedDids->Set.has(Profile.did(p.actor)))),
      (allProfiles, dismissedDids),
    )
    <ProfileGridView
      ?recId
      isSuggestionsLoading=isLoading
      profiles=filteredProfiles
      totalProfileCount={Array.length(allProfiles)}
      error
      viewContext=#feed
      onDismiss
    />
  }
}

let \"SuggestedFollowsHome" = SuggestedFollowsHomeView.make

type suggestedFollowsProps = {feed: string}

@react.componentWithProps
let \"SuggestedFollows" = ({feed}: suggestedFollowsProps) => {
  let {currentAccount} = SessionAccount.useSession()
  let fields = String.split(feed, "|")
  switch fields->Array.get(0) {
  | Some("author") =>
    let did = fields->Array.get(1)
    if currentAccount->Option.map(a => a.SessionAccount.did) === did {
      React.null
    } else {
      <SuggestedFollowsProfileView did={did->Option.getOr("")} />
    }
  | _ => <SuggestedFollowsHomeView />
  }
}

let numFeedsToDisplay = 3

@react.componentWithProps
let \"SuggestedFeeds" = (_: emptyProps) => {
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let {data, isLoading, error} = FeedQueries.useGetPopularFeedsQuery(
    Nullable.Value({FeedQueries.limit: 3.0}),
  )
  let navigation = ReactNavigation.useNavigation()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let feeds = React.useMemo1(() => {
    let items = []
    data
    ->Nullable.toOption
    ->Option.forEach(data => {
      for page of Array.asIterable(data.ReactQuery.pages) {
        for feed of Array.asIterable(FeedQueries.pageFeeds(page)) {
          items->Array.push(feed)->ignore
        }
      }
    })
    items
  }, [data])
  let content = if isLoading {
    arrayElement(
      JsArray.fromLengthWithIndex({length: 3.0}, (_, i) =>
        <FeedsPlaceholder key={Int.toString(i)} />
      ),
    )
  } else if JsValue.isTruthy(error) {
    React.null
  } else {
    <>
      {arrayElement(
        feeds
        ->Array.slice(~start=0, ~end=numFeedsToDisplay)
        ->Array.map(feed =>
          <FeedLink
            key={FeedView.uri(feed)}
            view=feed
            onPress={() => PostUi.metric(analytics, "feed:interstitial:feedCard:press", dict{})}
          >
            {({hovered, pressed}) =>
              <CardOuter
                style={Style.Array([
                  conditionalStyle(
                    hovered || pressed,
                    Style.Object(RescriptUi.borderContrastHigh(theme.atoms)),
                  ),
                ])}
              >
                <FeedCard.CardOuter>
                  <FeedCard.CardHeader>
                    <FeedCard.CardAvatar src={FeedView.avatar(feed)} />
                    <FeedTitle
                      title={FeedView.displayName(feed)}
                      creator={FeedView.creator(feed)}
                      uri={FeedView.uri(feed)}
                    />
                  </FeedCard.CardHeader>
                  <FeedDescription
                    description=?{FeedView.description(feed)->Nullable.toOption} numberOfLines=3.0
                  />
                </FeedCard.CardOuter>
              </CardOuter>}
          </FeedLink>
        ),
      )}
    </>
  }
  if JsValue.isTruthy(error) {
    React.null
  } else {
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.borderT,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.bg_contrast_25),
      ])}
    >
      <NativeView.Styled
        style={Style.Array([
          RescriptUi.pt2xl,
          RescriptUi.pxLg,
          RescriptUi.flexRow,
          RescriptUi.pbXs,
        ])}
      >
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.textLg,
            RescriptUi.fontSemiBold,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Some other feeds you might like`)}
        </RescriptUi.Text>
        {icon(~fill=RescriptUi.color(RescriptUi.textContrastLow(theme.atoms)), hashtag)}
      </NativeView.Styled>
      {if gtMobile {
        <NativeView.Styled
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.pxLg,
            RescriptUi.ptMd,
            RescriptUi.pbXl,
            RescriptUi.gapMd,
          ])}
        >
          {content}
          <NativeView.Styled
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.justifyEnd,
              RescriptUi.alignCenter,
              RescriptUi.ptXs,
              RescriptUi.gapMd,
            ])}
          >
            <RescriptUi.InlineLinkText
              label={translate(Lingui.msgTag`Browse more suggestions`)}
              to="/search"
              style={Style.Array([Style.Object(theme.atoms.text_contrast_medium)])}
            >
              {Lingui.trans(Lingui.msgTag`Browse more suggestions`)}
            </RescriptUi.InlineLinkText>
            {icon(~size=#sm, ~fill=RescriptUi.color(theme.atoms.text_contrast_medium), arrowRight)}
          </NativeView.Styled>
        </NativeView.Styled>
      } else {
        <BlockDrawerGesture>
          <NativeControls.ScrollView
            horizontal=true
            showsHorizontalScrollIndicator=false
            snapToInterval={mobileCardWidth + RescriptUi.gapValue(RescriptUi.gapMd)}
            decelerationRate=#fast
          >
            <NativeView.Styled
              style={Style.Array([
                RescriptUi.pxLg,
                RescriptUi.ptMd,
                RescriptUi.pbXl,
                RescriptUi.flexRow,
                RescriptUi.gapMd,
              ])}
            >
              {content}
              <Button
                label={translate(Lingui.msgTag`Browse more feeds on the Explore page`)}
                onPress={() =>
                  ReactNavigation.dispatch(navigation, getTabNavigationAction("Search"))}
                style={Style.Array([RescriptUi.flexCol])}
              >
                <CardOuter>
                  <NativeView.Styled
                    style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter])}
                  >
                    <NativeView.Styled style={Style.Array([RescriptUi.flexRow, RescriptUi.pxLg])}>
                      <RescriptUi.Text
                        style={Style.Array([
                          RescriptUi.prXl,
                          RescriptUi.flex1,
                          RescriptUi.leadingSnug,
                        ])}
                      >
                        {Lingui.trans(Lingui.msgTag`Browse more suggestions on the Explore page`)}
                      </RescriptUi.Text>
                      {icon(~size=#xl, arrowRight)}
                    </NativeView.Styled>
                  </NativeView.Styled>
                </CardOuter>
              </Button>
            </NativeView.Styled>
          </NativeControls.ScrollView>
        </BlockDrawerGesture>
      }}
    </NativeView.Styled>
  }
}

@react.componentWithProps
let \"ProgressGuide" = (_: emptyProps) => {
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  <NativeView.Styled
    style={Style.Array([
      Style.Object(theme.atoms.border_contrast_low),
      RescriptUi.pxLg,
      RescriptUi.pyLg,
      conditionalStyle(!gtMobile, Style.Object(dict{"marginTop": JsValue.toUnknown(4)})),
    ])}
  >
    <ProgressGuideList />
  </NativeView.Styled>
}
