module Animated = Reanimated
module Style = NativeStyle
module Lingui = Bindings.Lingui

// The row shows at most this many lines before folding into "+N".
let maxRows = 2
let gap = 8.
// Until the "+N" pill has been measured, assume roughly this wide.
let morePillGuess = 48.
let easeOut = Animated.out(Animated.cubic)

let layoutTransition = () =>
  Animated.linearTransition->Animated.duration(300.)->Animated.easeBuilder(easeOut)

type moreProps = {count: int, onPress: unit => unit}

let morePill = React.component(({count, onPress}: moreProps) => {
  let t = RescriptUi.useTheme()
  <ProfileLinkDialogUi.MoreButton
    testID="profileLinksMoreBtn"
    label={Lingui.pluralText(
      count->Int.toFloat,
      {one: "Show # more link", other: "Show # more links"},
    )}
    size=#small
    color=#secondary
    onPress
    style={Style.Object(
      dict{
        "paddingVertical": JsValue.toUnknown(PillSize.pillVertical),
        "paddingLeft": JsValue.toUnknown(PillSize.pillLeft),
        "paddingRight": JsValue.toUnknown(PillSize.pillRightText),
      },
    )}
  >
    <ProfileLinkDialogUi.StyledButtonText style={Style.Object(t.atoms.text)}>
      {React.string(`+${count->Int.toString}`)}
    </ProfileLinkDialogUi.StyledButtonText>
  </ProfileLinkDialogUi.MoreButton>
})

type rowItem = {key: string, node: React.element}
type cappedProps = {items: array<rowItem>, expanded: bool, onExpand: unit => unit}

// Folded pills remain mounted out of flow so their size is known on expand.
let cappedPillRow = React.component(({items, expanded, onExpand}: cappedProps) => {
  let (width, setWidth) = ReactState.useFloatState(0.)
  let (sizes, setSizes) = ReactState.useDictState(dict{})
  let (moreWidth, setMoreWidth) = ReactState.useFloatUpdaterState(0.)
  let measured =
    width > 0. &&
      items->Array.every(item =>
        sizes->Dict.get(item.key)->Nullable.fromOption->Nullable.toOption->Option.isSome
      )
  // null means everything fits.
  let folded = if measured {
    let rows = [[]]
    let x = ref(0.)
    items->Array.forEach(item => {
      let w = sizes->Dict.getUnsafe(item.key)
      if x.contents > 0. && x.contents +. w > width {
        rows->Array.push([])->ignore
        x := 0.
      }
      rows->Array.getUnsafe(rows->Array.length - 1)->Array.push(item.key)->ignore
      x := x.contents +. w +. gap
    })
    if rows->Array.length > maxRows {
      let kept = rows->Array.slice(~start=0, ~end=maxRows)
      let last = kept->Array.getUnsafe(maxRows - 1)
      let pill = JsValue.isTruthy(moreWidth) ? moreWidth : morePillGuess
      let used = () =>
        last->Array.reduce(0., (sum, key) => sum +. sizes->Dict.getUnsafe(key) +. gap)
      while last->Array.length > 0 && used() +. pill > width {
        last->Array.pop->ignore
      }
      Some(kept->Array.flat->Set.fromArray)
    } else {
      None
    }
  } else {
    None
  }
  let hiddenCount = switch folded {
  | Some(folded) if !expanded => items->Array.length - folded->Set.size
  | _ => 0
  }
  // Ignore measurements within a physical pixel; otherwise folding can loop.
  let measure = key =>
    (e: NativeEvents.sizeEvent) => {
      let w = e.nativeEvent["layout"].width
      setSizes(prev =>
        switch prev->Dict.get(key)->Nullable.fromOption->Nullable.toOption {
        | Some(old) if Math.abs(old -. w) < 1. => prev
        | _ =>
          let next = dict{...prev}
          next->Dict.set(key, w)
          next
        }
      )
    }
  // Reserve the widest +N seen, preventing oscillation as the count changes.
  let measureMore = (e: NativeEvents.sizeEvent) => {
    let w = e.nativeEvent["layout"].width
    setMoreWidth(prev => Math.max(prev, w))
  }
  let revealIndex = ref(0)
  <Animated.MeasuredRow
    pointerEvents=#"box-none"
    layout={layoutTransition()}
    onLayout={e => setWidth(e.nativeEvent["layout"].width)}
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.flexWrap,
      RescriptUi.alignCenter,
      Style.Object(
        dict{
          "columnGap": JsValue.toUnknown(gap),
          "rowGap": JsValue.toUnknown(gap),
        },
      ),
      !measured ? Style.Object(dict{"opacity": JsValue.toUnknown(0)}) : Style.False,
    ])}
  >
    {items
    ->Array.map(item => {
      let inFold = folded->Option.mapOr(true, keys => keys->Set.has(item.key))
      if !inFold && !expanded {
        <NativeView
          key={`${item.key}:measure`}
          onLayout={measure(item.key)}
          pointerEvents=#none
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(
              dict{
                "left": JsValue.toUnknown(0),
                "top": JsValue.toUnknown(0),
                "opacity": JsValue.toUnknown(0),
              },
            ),
          ])}
        >
          {item.node}
        </NativeView>
      } else {
        let entering = if !inFold {
          let index = revealIndex.contents
          revealIndex := index + 1
          Some(
            Animated.fadeInDown
            ->Animated.duration(320.)
            ->Animated.easeBuilder(easeOut)
            ->Animated.delay(index->Int.toFloat *. 40.),
          )
        } else {
          None
        }
        React.jsxKeyed(
          Animated.MeasuredItem.make,
          {entering, layout: layoutTransition(), onLayout: measure(item.key), children: item.node},
          ~key=item.key,
          (),
        )
      }
    })
    ->React.array}
    {hiddenCount > 0
      ? <Animated.MeasuredExit
          exiting={Animated.fadeOut->Animated.duration(120.)}
          layout={layoutTransition()}
          onLayout=measureMore
        >
          {React.jsx(morePill, {count: hiddenCount, onPress: onExpand})}
        </Animated.MeasuredExit>
      : React.null}
  </Animated.MeasuredRow>
})

type rowProps = {
  profile: ProfileModeration.view,
  links: array<ProfileLinkTypes.profileLink>,
  germButton: option<React.element>,
  isOwnProfile: bool,
}

let profileLinksRow = React.component(({profile, links, germButton, isOwnProfile}: rowProps) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {tap: playTapHaptic, longPress: playLongPressHaptic} = ProfileLinkDialogUi.useHaptics()
  let previewControl = BadgeUi.useDialogControl()
  let reportControl = ProfileLinkDialogUi.useReportDialogControl()
  let (activeLink, setActiveLink) = ProfileLinkDialogUi.useSelectedLink(Null.null)
  let (expanded, setExpanded) = ReactState.useBoolState(false)
  let {onPress: followActiveLink} = ProfileLinkDialogUi.useLink({
    to: switch activeLink {
    | Null.Value(link) => link.url->Nullable.make->Nullable.toOption->Option.getOr("")
    | Null => ""
    },
    displayText: "",
    shouldProxy: true,
  })
  ReactNavigation.useFocusEffectCleanup(React.useCallback0(() => () => setExpanded(false)))
  let logClick = (link: ProfileLinkTypes.profileLink) =>
    ax->PostUi.metric(
      "profile:links:click",
      dict{
        "profileDid": JsValue.toUnknown(profile->ProfileModeration.did),
        "linkUri": JsValue.toUnknown(link.uri),
        "domain": JsValue.toUnknown(ProfileLinkProviders.getLinkHost(link.url)),
        "supportProvider": JsValue.toUnknown(
          ProfileLinkProviders.getSupportProvider(link.url)->Option.map(p => p.name),
        ),
        "isOwnProfile": JsValue.toUnknown(isOwnProfile),
      },
    )
  let showPreview = (link: ProfileLinkTypes.profileLink) => {
    ax->PostUi.metric(
      "profile:links:preview",
      dict{
        "profileDid": JsValue.toUnknown(profile->ProfileModeration.did),
        "linkUri": JsValue.toUnknown(link.uri),
        "domain": JsValue.toUnknown(ProfileLinkProviders.getLinkHost(link.url)),
        "supportProvider": JsValue.toUnknown(
          ProfileLinkProviders.getSupportProvider(link.url)->Option.map(p => p.name),
        ),
        "isOwnProfile": JsValue.toUnknown(isOwnProfile),
      },
    )
    setActiveLink(Null.make(link))
    previewControl->BadgeUi.openDialog
  }
  let items = Row.buildProfileRow(links, JsValue.isTruthy(germButton))->Array.map(item =>
    switch item {
    | Row.Germ(_) => {key: Row.germKey, node: germButton->Option.getOr(React.null)}
    | Link({link, key}) =>
      let a11yActions = dict{
        "accessibilityActions": JsValue.toUnknown([
          {ProfileLinkDialogUi.name: "showDetails", label: l(Lingui.msgTag`Show link details`)},
        ]),
        "onAccessibilityAction": JsValue.toUnknown(
          (event: ProfileLinkDialogUi.accessibilityEvent) =>
            if event.nativeEvent["actionName"] == "showDetails" {
              showPreview(link)
            },
        ),
      }
      {
        key,
        node: <LinkHoverPreview url={link.url}>
          <LinkPill
            link
            did={profile->ProfileModeration.did}
            arrow=true
            opensLink=true
            hint={l(
              Lingui.msgTag`Opens ${Lingui.Text(
                ProfileLinkProviders.getLinkHost(link.url),
              )} outside Bluesky`,
            )}
            onPress={() => {
              playTapHaptic()
              logClick(link)
            }}
            onLongPress=?{ProfileLinkDialogUi.isNative
              ? Some(
                  () => {
                    playLongPressHaptic()
                    showPreview(link)
                  },
                )
              : None}
            a11yActions
          />
        </LinkHoverPreview>,
      }
    }
  )
  let reportSubject = switch activeLink {
  | Null.Value(link) =>
    switch (link.uri, link.cid) {
    | (Some(uri), Some(cid)) if JsValue.isTruthy(uri) && JsValue.isTruthy(cid) =>
      Some({
        ProfileLinkDialogUi.ReportDialog.tag: #"app.bsky.actor.defs#profileLinkView",
        uri,
        cid,
        url: link.url,
      })
    | _ => None
    }
  | Null => None
  }
  <>
    {React.jsx(cappedPillRow, {items, expanded, onExpand: () => setExpanded(true)})}
    {React.jsx(
      LinkPreviewSheet.make,
      {
        control: previewControl,
        link: activeLink,
        onOpen: (link, event) => {
          logClick(link)
          followActiveLink(event)
        },
        onReport: ?(
          !isOwnProfile && reportSubject->Option.isSome
            ? Some(() => reportControl->BadgeUi.openDialog)
            : None
        ),
      },
    )}
    {switch reportSubject {
    | Some(subject) => <ProfileLinkDialogUi.ReportDialog control=reportControl subject />
    | None => React.null
    }}
  </>
})

type props = {profile: ProfileModeration.view, hidden: bool, germButton?: React.element}

// Row of link pills under the bio, hidden when moderation hides the bio.
let make = React.component(({profile, hidden, ?germButton}: props) => {
  let ax = PostUi.useAnalytics()
  let {?currentAccount} = BadgeUi.useSession()
  let did = profile->ProfileModeration.did
  let isOwnProfile =
    currentAccount
    ->Nullable.fromOption
    ->Nullable.toOption
    ->Option.mapOr(false, account => account.did == did)
  let viewLinks = ProfileLinkDialogUi.useProfileViewLinks(profile)
  let links = hidden ? [] : viewLinks
  let supportLinkCount =
    links
    ->Array.filter(link => ProfileLinkProviders.getSupportProvider(link.url)->Option.isSome)
    ->Array.length
  let linkUris = links->Array.filterMap(link => link.uri->Option.filter(JsValue.isTruthy))
  let linkUrisKey = linkUris->Array.join(",")
  React.useEffect4(() => {
    if links->Array.length > 0 {
      ax->PostUi.metric(
        "profile:links:impression",
        dict{
          "profileDid": JsValue.toUnknown(did),
          "linkCount": JsValue.toUnknown(links->Array.length),
          "supportLinkCount": JsValue.toUnknown(supportLinkCount),
          "linkUris": JsValue.toUnknown(linkUris),
          "isOwnProfile": JsValue.toUnknown(isOwnProfile),
        },
      )
    }
    None
  }, (did, linkUrisKey, links->Array.length, supportLinkCount))
  if links->Array.length == 0 {
    switch germButton {
    | Some(button) if JsValue.isTruthy(button) =>
      <NativeView style={Style.Array([RescriptUi.flexRow])}>{button}</NativeView>
    | _ => React.null
    }
  } else {
    React.jsx(profileLinksRow, {profile, links, germButton, isOwnProfile})
  }
})

let \"ProfileHeaderLinks" = make
