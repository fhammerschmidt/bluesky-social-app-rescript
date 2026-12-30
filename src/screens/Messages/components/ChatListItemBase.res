module U = ChatListItemUi
module Dm = DmRequestListUi
module Style = NativeStyle
module Ui = RescriptUi
module Profile = ProfileModeration
module Lex = LexiconBindings
module View = NativeView
let obj = fields => Style.Object(fields)
let color = css => Style.Object(css)
let styleIf = (enabled, style) => enabled ? style : Style.False
let s = React.string
let icon = (component, props) => React.jsx(component, props)

let timestampTextStyle = (theme: Ui.theme) => Style.Array([
  Ui.textSm,
  obj(dict{"lineHeight": JsValue.toUnknown(21.)}),
  color(theme.atoms.text_contrast_medium),
  Ui.web(obj(dict{"whiteSpace": JsValue.toUnknown("preserve nowrap")})),
])

let make = (props: U.baseProps) => {
  let {
    convo,
    avatar,
    title,
    subtitle,
    requestInfo,
    accessibilityHint,
    isDeletedAccount,
    isBlockedAccount,
    primaryProfile,
    primaryProfileModeration,
    showMenu,
    selected,
    showProfileBadges,
    postAlerts,
    children,
  } = props
  let ax = PostUi.useAnalytics()
  let t = Ui.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let {currentAccount} = DmInfoPanelUi.useSession()
  let menuControl = U.useMenuControl()
  let leaveConvoControl = BadgeUi.useDialogControl()
  let {mutate: markAsRead} = ConversationQueries.useMarkAsReadMutation()
  let {gtMobile} = U.useBreakpoints()
  let {isWithinLeftPanel} = U.useSplitView()
  let haptics = U.useHaptics()
  let queryClient = ReactQuery.useQueryClient()
  let isGroupConvo = convo.kind == #group
  let details = convo->Util.groupDetails
  let hasUnread =
    !selected &&
    !isDeletedAccount &&
    (convo.view->U.unreadCount > 0. ||
      (isGroupConvo && details->U.unreadJoinRequestCount->Option.getOr(0.) > 0.)) &&
    (!isGroupConvo || details.lockStatus == "unlocked")
  let blockInfo = React.useMemo1(() =>
    switch primaryProfileModeration {
    | None => {ConvoUi.listBlocks: [], userBlock: None}
    | Some(moderation) =>
      let blocks =
        moderation
        ->Profile.ui("profileView")
        ->U.alerts
        ->Array.filter(alert => alert.kind == "blocking")
      {
        ConvoUi.listBlocks: blocks->Array.filter(alert => alert.source.kind == "list"),
        userBlock: blocks->Array.find(alert => alert.source.kind == "user"),
      }
    }
  , [primaryProfileModeration])
  let isDimStyle =
    convo.view->U.muted ||
    isBlockedAccount ||
    isDeletedAccount ||
    (isGroupConvo && details.lockStatus !== "unlocked")
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let (lastMessage, lastMessageIcon, lastMessageSentAt) = React.useMemo6(() => {
    let lastMessage = ref(l(Lingui.msg({message: "No messages yet"})))
    let lastMessageIcon = ref(None)
    let lastMessageSentAt = ref(None)
    switch Lex.asType(U.deletedMessage, convo.view.lastMessage) {
    | Nullable.Value(deleted) =>
      lastMessageSentAt := Some(deleted.sentAt)
      lastMessage := (
        isDeletedAccount
          ? l(Lingui.msg({message: "Conversation deleted"}))
          : l(Lingui.msg({message: "Message deleted"}))
      )

    | _ => ()
    }
    let input = {
      GetMessageInfo.convo: convo.view,
      currentAccountDid: currentDid,
      ?primaryProfile,
      i18n,
    }
    if Lex.isType(DmLexicon.messageView, convo.view.lastMessage) {
      switch GetMessageInfo.getMessageInfo(input) {
      | Null.Value(info) =>
        lastMessage := (
          info.isBlockedMessage
            ? l(Lingui.msg({message: "This message is hidden"}))
            : info.message->Null.toOption->Option.getOr(lastMessage.contents)
        )

        lastMessageSentAt := Some(info.sentAt)
      | _ => ()
      }
    }
    if Lex.isType(DmLexicon.messageAndReactionView, convo.view.lastReaction) {
      switch GetReactionInfo.getReactionInfo(input) {
      | Null.Value(info)
        if !info.isBlocked &&
        (!JsValue.isTruthy(lastMessageSentAt.contents) ||
        U.jsDate(lastMessageSentAt.contents->Option.getUnsafe)->Date.getTime <
          U.jsDate(info.createdAt)->Date.getTime) =>
        lastMessage := info.message
        lastMessageSentAt := Some(info.createdAt)
      | _ => ()
      }
    }
    switch Lex.asType(U.systemMessage, convo.view.lastMessage) {
    | Nullable.Value(message) =>
      let related =
        convo.view.members->Array.map(member => (member->Profile.did, member))->Map.fromArray
      switch GetSystemMessageInfo.getSystemMessageInfo(message.data, related, Some({short: true})) {
      | Null.Value(info) =>
        lastMessage := i18n->Lingui.translate(info.message)
        lastMessageIcon := Some(info.icon)
        lastMessageSentAt := Some(message.sentAt)
      | _ => ()
      }
    | _ => ()
    }
    if isGroupConvo && details.lockStatus !== "unlocked" {
      lastMessage := l(Lingui.msg({message: "This chat is locked"}))
      lastMessageIcon := Some(SvgIconLock.\"Lock_Stroke2_Corner2_Rounded")
    }
    (lastMessage.contents, lastMessageIcon.contents, lastMessageSentAt.contents)
  }, (l, convo, currentDid, isDeletedAccount, primaryProfile, i18n))
  let (showActions, setShowActions) = BadgeUi.useBoolState(false)
  let onMouseEnter = React.useCallback0(() => setShowActions(BadgeUi.Value(true)))
  let onMouseLeave = React.useCallback0(() => setShowActions(BadgeUi.Value(false)))
  let onFocus = React.useCallback0((e: U.focusEvent) => {
    if e.nativeEvent.relatedTarget->Nullable.isNullable == false {
      setShowActions(BadgeUi.Value(true))
    }
  })
  let onPress = React.useCallback5(e => {
    convo.view.members->Array.forEach(member =>
      UnstableProfileCache.unstableCacheProfileView(queryClient, member)
    )
    ConversationQueries.precacheConvoQuery(queryClient, convo.view)
    Notifications.decrementBadgeCount(convo.view->U.unreadCount)->ignore
    if isDeletedAccount {
      e->U.preventDefault
      menuControl->U.openMenu(e)
      U.False
    } else {
      ax->PostUi.metricEvent(MetricEvent.chatOpen, {logContext: #ChatsList})
      U.Undefined
    }
  }, (ax, isDeletedAccount, menuControl, queryClient, convo))
  let onLongPress = React.useCallback2((e: U.longPressEvent) => {
    haptics->U.longPress
    menuControl->U.openLongPressMenu({currentTarget: e.currentTarget})
  }, (haptics, menuControl))
  let markReadAction: GestureActionView.action = {
    threshold: 120.,
    color: t.palette.primary_500,
    icon: SvgIconEnveopeOpen.\"Envelope_Open_Stroke2_Corner0_Rounded",
    action: () => markAsRead({convoId: convo.view.id}),
  }
  let deleteAction: GestureActionView.action = {
    threshold: 225.,
    color: t.palette->InviteLinkUi.negative500,
    icon: SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded",
    action: () => leaveConvoControl->BadgeUi.openDialog,
  }
  let actions: GestureActionView.actions = hasUnread
    ? {leftFirst: markReadAction, leftSecond: deleteAction}
    : {leftFirst: deleteAction}
  let avatarSize = isWithinLeftPanel ? 48. : 52.
  React.jsx(
    U.portal.provider,
    {
      children: <GestureActionView actions>
        <U.FocusView
          onMouseEnter
          onMouseLeave
          onFocus
          onBlur=onMouseLeave
          style={Style.Array([Ui.relative, color(t.atoms.bg), styleIf(isWithinLeftPanel, U.mxSm)])}
        >
          <View
            style={Style.Array([
              Ui.z10,
              Ui.absolute,
              obj(dict{"top": JsValue.toUnknown(U.spaceMd), "left": JsValue.toUnknown(U.spaceLg)}),
              styleIf(isGroupConvo, U.pointerEventsNone),
            ])}
          >
            {avatar}
          </View>
          <U.Link
            to={`/messages/${convo.view.id}`}
            action={isWithinLeftPanel ? #navigate : #push}
            label=title
            accessibilityHint
            accessibilityActions={showMenu && AppEnv.isNative
              ? Some([
                  {name: "magicTap", label: l(Lingui.msg({message: "Open conversation options"}))},
                  {name: "longpress", label: l(Lingui.msg({message: "Open conversation options"}))},
                ])
              : None}
            onPressIn={() => ConversationQueries.precacheConvoQuery(queryClient, convo.view)}
            onPress
            onLongPress={showMenu && AppEnv.isNative ? Some(onLongPress) : None}
            onAccessibilityAction={showMenu ? Some(onLongPress) : None}
          >
            {({hovered, pressed, focused}) =>
              <View
                style={Style.Array([
                  Ui.flexRow,
                  isDeletedAccount || isGroupConvo ? Ui.alignCenter : Dm.alignStart,
                  Ui.flex1,
                  Dm.pxLg,
                  Dm.pyMd,
                  Ui.gapMd,
                  styleIf(isWithinLeftPanel, Style.Array([U.roundedSm, Ui.mt2xs])),
                  obj(
                    dict{
                      "backgroundColor": JsValue.toUnknown(
                        hasUnread ? t.palette->U.primary25 : t.palette->U.contrast0,
                      ),
                    },
                  ),
                  styleIf(hovered || pressed || focused, color(t.atoms.bg_contrast_25)),
                  styleIf(selected, color(t.atoms->U.bgContrast50)),
                ])}
              >
                <View
                  style={obj(
                    dict{
                      "width": JsValue.toUnknown(avatarSize),
                      "height": JsValue.toUnknown(avatarSize),
                    },
                  )}
                />
                <View
                  style={Style.Array([
                    Ui.flex1,
                    Ui.justifyCenter,
                    Ui.web(obj(dict{"paddingRight": JsValue.toUnknown(40.)})),
                  ])}
                >
                  <View style={Style.Array([Ui.wFull, Ui.flexRow, Ui.alignCenter, Dm.pb2xs])}>
                    <View style={Style.Array([Ui.flexShrink])}>
                      <Ui.Text
                        emoji=true
                        numberOfLines=1.
                        style={Style.Array([
                          Ui.textMd,
                          color(t.atoms.text),
                          Ui.fontSemiBold,
                          obj(dict{"lineHeight": JsValue.toUnknown(21.)}),
                          styleIf(isDimStyle, color(t.atoms.text_contrast_medium)),
                        ])}
                      >
                        {s(title)}
                      </Ui.Text>
                    </View>
                    {switch primaryProfile {
                    | Some(profile) if showProfileBadges =>
                      React.jsx(
                        ProfileBadges.\"ProfileBadges",
                        {profile, size: #sm, style: Style.Array([Ui.plXs, Ui.selfCenter])},
                      )
                    | _ => React.null
                    }}
                    {switch lastMessageSentAt {
                    | Some(timestamp) if timestamp !== "" =>
                      <View style={Style.Array([Ui.plXs])}>
                        {React.jsx(
                          TimeElapsed.\"TimeElapsed",
                          {
                            timestamp,
                            children: ({timeElapsed}) =>
                              <Ui.Text style={timestampTextStyle(t)}>{s(timeElapsed)}</Ui.Text>,
                          },
                        )}
                      </View>
                    | _ => React.null
                    }}
                    {convo.view->U.muted || isBlockedAccount
                      ? <Ui.Text style={timestampTextStyle(t)}>
                          {s(" ")}
                          {icon(
                            SvgIconBell2.\"Bell2Off_Filled_Corner0_Rounded",
                            dict{
                              "size": JsValue.toUnknown("xs"),
                              "style": JsValue.toUnknown([t.atoms.text_contrast_medium]),
                            },
                          )}
                        </Ui.Text>
                      : React.null}
                    {hasUnread
                      ? <View
                          style={Style.Array([
                            Ui.roundedFull,
                            obj(
                              dict{
                                "backgroundColor": JsValue.toUnknown(
                                  isDimStyle ? t.palette->U.contrast200 : t.palette.primary_500,
                                ),
                                "height": JsValue.toUnknown(8.),
                                "width": JsValue.toUnknown(8.),
                                "marginLeft": JsValue.toUnknown(6.),
                              },
                            ),
                            Ui.web(obj(dict{"whiteSpace": JsValue.toUnknown("preserve nowrap")})),
                          ])}
                        />
                      : React.null}
                  </View>
                  {switch subtitle {
                  | Some(subtitle) if subtitle !== "" =>
                    <Ui.Text
                      numberOfLines=1.
                      style={Style.Array([Ui.textSm, color(t.atoms.text_contrast_medium), Ui.pbXs])}
                      emoji=true
                    >
                      {s(subtitle)}
                    </Ui.Text>
                  | _ => React.null
                  }}
                  {postAlerts->Option.getOr(React.null)}
                  {switch requestInfo {
                  | Some(requestInfo) if requestInfo !== "" =>
                    <Ui.Text
                      numberOfLines=1.
                      style={Style.Array([
                        hasUnread ? Ui.fontMedium : color(t.atoms.text_contrast_high),
                        styleIf(isDimStyle, color(t.atoms.text_contrast_medium)),
                        Dm.pb2xs,
                      ])}
                      emoji=true
                    >
                      {s(requestInfo)}
                    </Ui.Text>
                  | _ => React.null
                  }}
                  <View style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
                    {switch lastMessageIcon {
                    | Some(component) =>
                      icon(
                        component,
                        dict{
                          "size": JsValue.toUnknown("xs"),
                          "style": JsValue.toUnknown([
                            U.mr2xs,
                            hasUnread
                              ? color(t.atoms.text_contrast_high)
                              : color(t.atoms.text_contrast_medium),
                          ]),
                        },
                      )
                    | _ => React.null
                    }}
                    <Ui.Text
                      emoji=true
                      numberOfLines=2.
                      style={Style.Array([
                        hasUnread ? Ui.fontMedium : color(t.atoms.text_contrast_high),
                        styleIf(isDimStyle, color(t.atoms.text_contrast_medium)),
                      ])}
                    >
                      {s(lastMessage)}
                    </Ui.Text>
                  </View>
                  {children->Option.getOr(React.null)}
                </View>
              </View>}
          </U.Link>
          {React.jsx(U.portal.outlet, {})}
          {switch primaryProfile {
          | Some(profile) if showMenu =>
            React.jsx(
              ConvoMenu.\"ConvoMenu",
              {
                convo,
                profile,
                control: menuControl,
                currentScreen: #list,
                showMarkAsRead: convo.view->U.unreadCount > 0.,
                hideTrigger: AppEnv.isNative,
                blockInfo,
                style: Style.Array([
                  Ui.absolute,
                  U.hFull,
                  Ui.selfEnd,
                  Ui.justifyCenter,
                  obj(
                    dict{
                      "right": JsValue.toUnknown(U.spaceLg),
                      "opacity": JsValue.toUnknown(
                        !gtMobile || showActions || menuControl->U.isOpen ? 1. : 0.,
                      ),
                    },
                  ),
                ]),
              },
            )
          | _ => React.null
          }}
          {React.jsx(
            LeaveConvoPrompt.\"LeaveConvoPrompt",
            {control: leaveConvoControl, convoId: convo.view.id, currentScreen: #list},
          )}
        </U.FocusView>
      </GestureActionView>,
    },
  )
}

let make = React.component(make)
