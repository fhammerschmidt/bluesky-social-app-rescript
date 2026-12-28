module Style = NativeStyle
module Profile = ProfileModeration
module Types = GroupedNotificationTypes

type groupNames = {
  actor: Profile.view,
  name: string,
  second: option<Profile.view>,
  secondName: option<string>,
  others: float,
}

type audience =
  | Single({actor: Profile.view, name: string})
  | Pair({actor: Profile.view, name: string, second: Profile.view, secondName: string})
  | Others({actor: Profile.view, name: string, others: float})

let useGroupNames = notification => {
  let group = GroupActors.getNotificationGroup(notification)
  let actors = Types.asArray(group.actors)
  let actor = actors[0]->Option.getOrThrow
  let second = actors[1]
  let name = NotificationText.useDisplayName(actor)
  // Both hooks run on every render, including a one-person group.
  let secondName = NotificationText.useDisplayName(second->Option.getOr(actor))
  let isPair = group.count === 2.0 && second->Option.isSome
  {
    actor,
    name,
    second: isPair ? second : None,
    secondName: isPair ? Some(secondName) : None,
    others: group.count - 1.0,
  }
}

let audience = names =>
  switch (names.second, names.secondName) {
  | (Some(second), Some(secondName)) =>
    Pair({actor: names.actor, name: names.name, second, secondName})
  | _ if names.others > 0.0 => Others({actor: names.actor, name: names.name, others: names.others})
  | _ => Single({actor: names.actor, name: names.name})
  }

type expansion = {
  isExpanded: bool,
  toggleOnPress: bool,
  onToggle: option<NativeEvents.gestureResponderEvent> => unit,
}

type groupContext = {group: GroupActors.notificationGroup, expansion: option<expansion>}
let groupContext = React.createContext((None: option<groupContext>))

module GroupProvider = {
  let make = React.Context.provider(groupContext)
}

let metricType = notification =>
  switch notification {
  | Types.GroupLike(_) => "post-like"
  | GroupRepost(_) => "repost"
  | GroupLikeViaRepost(_) => "like-via-repost"
  | GroupRepostViaRepost(_) => "repost-via-repost"
  | GroupGeneratorLike(_) => "feedgen-like"
  | GroupFollow(_) => "follow"
  | GroupSubscribedPost(_) => "subscribed-post"
  }

let notificationId = notification =>
  switch notification {
  | Types.GroupLike({id})
  | GroupRepost({id})
  | GroupLikeViaRepost({id})
  | GroupRepostViaRepost({id})
  | GroupGeneratorLike({id})
  | GroupFollow({id})
  | GroupSubscribedPost({id}) => id
  }

let isRead = notification =>
  switch notification {
  | Types.GroupLike({isRead})
  | GroupRepost({isRead})
  | GroupLikeViaRepost({isRead})
  | GroupRepostViaRepost({isRead})
  | GroupGeneratorLike({isRead})
  | GroupFollow({isRead})
  | GroupSubscribedPost({isRead}) => isRead
  }

module GroupActorList = {
  type logDetails = {safeMessage: JsPromise.reason}
  @module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"

  @react.component
  let make = (~notification: Types.groupNotification, ~group: GroupActors.notificationGroup) => {
    let {translate} = Lingui.useLingui()
    let {
      actors,
      hasMore,
      isFetching,
      fetchNextPage,
    } = GroupedNotificationHooks.useGroupActorsQuery({
      notificationId: notificationId(notification),
      group: {actors: group.actors, actorDids: group.actorDids},
    })
    let onShowMore = async () => {
      let {error} = await fetchNextPage()
      switch error {
      | Nullable.Value(error) if JsValue.isTruthy(error) =>
        if !NetworkError.isNetworkError(JsValue.toUnknown(error)) {
          logError("Failed to load more notification actors", {safeMessage: error})
        }
        RescriptUi.Toast.showText(
          translate(Lingui.msgTag`Couldn’t load more accounts, please try again`),
          {kind: #error},
        )
      | _ => ()
      }
    }
    let starterPack = switch notification {
    | GroupFollow({?starterPack}) => starterPack
    | _ => None
    }
    <NativeView style={Style.Array([RescriptUi.pbXs])}>
      <NotificationProfile.ActorListView
        actors={Array.concat(Types.asArray(group.actors), actors)} starterPack=?starterPack
      >
        {hasMore
          ? <NotificationProfile.ShowMoreActorsView
              isLoading=isFetching onPress={() => onShowMore()->ignore}
            />
          : ReactElements.falseNode}
      </NotificationProfile.ActorListView>
    </NativeView>
  }
}

module ExpandableGroupRoot = {
  @react.component
  let make = (
    ~notification: Types.groupNotification,
    ~group: GroupActors.notificationGroup,
    ~href,
    ~label,
    ~toggleOnPress,
    ~accessibilityActions=?,
    ~onAccessibilityAction=?,
    ~onBeforePress=?,
    ~testID=?,
    ~children,
  ) => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let haptics = HomeHeaderUi.useHaptics()
    let (isExpanded, setIsExpanded) = ReactState.useBoolState(false)
    let read = isRead(notification)
    let backgroundColor = Root.useRowBackgroundColor(read)
    let onToggle = event => {
      event->Option.forEach(event => {
        NativeEvents.preventGestureDefault(event)
        NativeEvents.stopGesturePropagation(event)
      })
      HomeHeaderUi.tap(haptics)->ignore
      if !isExpanded {
        PostUi.metric(
          analytics,
          "notifications:bundleExpand",
          dict{
            "notificationType": JsValue.toUnknown(metricType(notification)),
            "authorCount": JsValue.toUnknown(Array.length(Types.asArray(group.actors))),
          },
        )
      }
      setIsExpanded(!isExpanded)
    }
    let headerAction: NativeEvents.accessibilityActionInfo = isExpanded
      ? {name: "collapse", label: translate(Lingui.msgTag`Collapse list of users`)}
      : {name: "expand", label: translate(Lingui.msgTag`Expand list of users`)}
    let headerActions = Array.concat([headerAction], accessibilityActions->Option.getOr([]))
    <GroupProvider value={Some({group, expansion: Some({isExpanded, toggleOnPress, onToggle})})}>
      <NativeView style={Style.Object(dict{"backgroundColor": JsValue.toUnknown(backgroundColor)})}>
        <Root
          href
          isRead=read
          label
          hint=?{toggleOnPress
            ? Some(
                isExpanded
                  ? translate(Lingui.msgTag`Collapses list of users`)
                  : translate(Lingui.msgTag`Expands list of users`),
              )
            : None}
          accessibilityRole={toggleOnPress ? #button : #link}
          expanded=isExpanded
          accessibilityActions=headerActions
          onAccessibilityAction={event =>
            switch event.nativeEvent["actionName"] {
            | "expand" | "collapse" => onToggle(None)
            | _ => onAccessibilityAction->Option.forEach(callback => callback(event))
            }}
          onBeforePress=?onBeforePress
          onPress=?{toggleOnPress ? Some(event => onToggle(Some(event))) : None}
          testID=?testID
        >
          {children}
        </Root>
        <Expandable expanded=isExpanded>
          <GroupActorList notification group />
        </Expandable>
      </NativeView>
    </GroupProvider>
  }
}

@react.component
let make = (
  ~notification: Types.groupNotification,
  ~href,
  ~label,
  ~toggleOnPress=false,
  ~accessibilityActions=?,
  ~onAccessibilityAction=?,
  ~onBeforePress=?,
  ~testID=?,
  ~children,
) => {
  let group = GroupActors.getNotificationGroup(notification)
  if group.count < 2.0 {
    <GroupProvider value={Some({group, expansion: None})}>
      <Root
        href
        isRead={isRead(notification)}
        label
        accessibilityActions=?accessibilityActions
        onAccessibilityAction=?onAccessibilityAction
        onBeforePress=?onBeforePress
        testID=?testID
      >
        {children}
      </Root>
    </GroupProvider>
  } else {
    <ExpandableGroupRoot
      notification
      group
      href
      label
      toggleOnPress
      accessibilityActions=?accessibilityActions
      onAccessibilityAction=?onAccessibilityAction
      onBeforePress=?onBeforePress
      testID=?testID
    >
      {children}
    </ExpandableGroupRoot>
  }
}

let \"GroupRoot" = make

let formatRemaining = (i18n, count) => "+" ++ Format.formatCount(i18n, count)

module OverflowCount = {
  @react.component
  let make = (~count) => {
    let theme = RescriptUi.useTheme()
    let {i18n} = Lingui.useLingui()
    <RescriptUi.Text
      allowFontScaling=false
      numberOfLines=1.0
      style={Style.Array([
        RescriptUi.textSm,
        RescriptUi.fontMedium,
        Style.Object(theme.atoms.text_contrast_medium),
      ])}
    >
      {React.string(formatRemaining(i18n, count))}
    </RescriptUi.Text>
  }
}

module ExpandChevron = {
  @react.component
  let make = (~expanded) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={expanded
        ? Style.Object(
            dict{"transform": JsValue.toUnknown([dict{"rotate": JsValue.toUnknown("180deg")}])},
          )
        : Style.False}
    >
      {React.jsx(
        SvgIconTinyChevronBottom.\"TinyChevronBottom_Stroke2_Corner0_Rounded",
        dict{
          "width": JsValue.toUnknown(AvatarRow.chevronSize),
          "style": JsValue.toUnknown([Style.Object(theme.atoms.text_contrast_medium)]),
        },
      )}
    </NativeView>
  }
}

module ToggleAction = {
  type props = {
    label: string,
    @as("aria-expanded") ariaExpanded: bool,
    hitSlop: NativeEvents.hitSlop,
    onPress: NativeEvents.gestureResponderEvent => unit,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    style: Style.t,
    hoverStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module GroupToggle = {
  @react.component
  let make = (~expansion: expansion, ~remaining) => {
    let {translate} = Lingui.useLingui()
    let {isExpanded, toggleOnPress, onToggle} = expansion
    let suppressHover = Hover.useSuppressHover()
    let style = Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapXs,
      Style.Object(
        dict{
          "height": JsValue.toUnknown(AvatarRow.previewAvatarSize),
          "paddingRight": JsValue.toUnknown(AvatarRow.togglePaddingEnd),
        },
      ),
    ])
    let contents =
      <>
        {remaining > 0.0 ? <OverflowCount count=remaining /> : ReactElements.falseNode}
        <ExpandChevron expanded=isExpanded />
      </>
    if toggleOnPress {
      <NativeView style>{contents}</NativeView>
    } else {
      <ToggleAction
        label={isExpanded
          ? translate(Lingui.msgTag`Collapse list of users`)
          : translate(Lingui.msgTag`Expand list of users`)}
        ariaExpanded=isExpanded
        hitSlop={{...RescriptUi.hitSlop10, left: AvatarRow.avatarGap}}
        onPress={event => onToggle(Some(event))}
        onHoverIn={() => suppressHover(true)}
        onHoverOut={() => suppressHover(false)}
        style
        hoverStyle={Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})}
      >
        {contents}
      </ToggleAction>
    }
  }
}

module AvatarRowView = {
  @react.component
  let make = (~actor: option<Profile.view>=?) => {
    let {i18n} = Lingui.useLingui()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let context = React.useContext(groupContext)
    let rowRef = React.useRef(Nullable.null)
    let (width, setWidth) = ReactState.useEmptyFloatState()
    React.useLayoutEffect0(() => {
      rowRef.current
      ->Nullable.toOption
      ->Option.forEach(node => setWidth(NativeView.getBoundingClientRect(node).width))
      None
    })
    let (actors, total, expansion) = switch context {
    | Some({group, expansion}) => (Types.asArray(group.actors), group.count, expansion)
    | None => (actor->Option.mapOr([], a => [a]), 1.0, None)
    }
    if Array.isEmpty(actors) {
      React.null
    } else {
      let count = width->Option.mapOr(0.0, width =>
        AvatarRow.fitAvatarCount({
          width,
          resolved: Int.toFloat(Array.length(actors)),
          total,
          hasToggle: expansion->Option.isSome,
          formatRemaining: remaining => formatRemaining(i18n, remaining),
        })
      )
      let shown = JsArray.slice(actors, 0.0, count)
      let remaining = Math.max(total - Int.toFloat(Array.length(shown)), 0.0)
      <NativeView.RefLayout
        ref=rowRef
        onLayout={event => setWidth(event.nativeEvent["layout"].width)}
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}
      >
        {shown
        ->Array.map(profile =>
          <Avatar.PreviewableAvatar
            key={Profile.did(profile)}
            size=AvatarRow.previewAvatarSize
            profile
            hideLiveBadge=true
            moderation=?{moderationOpts->Option.map(opts =>
              Profile.ui(Profile.moderate(profile, opts), "avatar")
            )}
            kind={PostUi.avatarKind(profile)}
          />
        )
        ->React.array}
        {switch expansion {
        | Some(expansion) => <GroupToggle expansion remaining />
        | None => ReactElements.undefined
        }}
      </NativeView.RefLayout>
    }
  }
}

let \"AvatarRow" = AvatarRowView.make
