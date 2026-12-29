module Menu = ConvoUi
type item = {uri: string}
type result = {items: React.element, dialog: React.element}
type composeParams = {text: string, logContext: [#Other]}
type composer = {openComposer: composeParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type chatParams = {conversation: string, text: string}

module Tooltip = {
  type props = {label: string, color: [#subtle], children: React.element}
  @module("#/components/HoverTooltip") external make: React.component<props> = "HoverTooltip"
}

let feedback = (send, event) =>
  send->Option.forEach(cb => AtmosphereFeedback.sendEvent(cb, None, event))

// Native and web Menu.Trigger pass through actual native/Radix props.
// Keep the open spread at this ABI, then use the typed ActionButton itself.
@val @scope("Object")
external mergeTrigger: (dict<unknown>, dict<unknown>, ActionButton.props) => ActionButton.props =
  "assign"

let trigger = (props, label, testID, variant, children) =>
  React.jsx(
    ActionButton.RootView.make,
    mergeTrigger(dict{}, props, {label, testID: ?Some(testID), ?variant, children}),
  )

let useAtmosphereShareMenu = ({uri}: item, menu): result => {
  let {translate} = Lingui.useLingui()
  let navigation = ReactNavigation.useNavigation()
  let {hasSession} = BadgeUi.useSession()
  let aa = ModerationScreenUi.useAgeAssurance()
  let requireAuth = SessionAuth.useRequireAuth()
  let {openComposer} = useOpenComposer()
  let sendViaChatControl = BadgeUi.useDialogControl()
  let sendFeedback = AtmosphereFeedback.useAtmosphereFeedback()
  let analytics = PostUi.useAnalytics()
  let content = AtmosphereMetricsContext.useAtmosphereContentContext()
  let logAction = action => AtmosphereMenuMetrics.logShare(analytics, content, menu, action)
  let canSendViaChat = hasSession && aa.state.access === aa.access["Full"]
  let shareLabel = AppEnv.isWeb
    ? translate(Lingui.msgTag`Copy link`)
    : translate(Lingui.msgTag`Share`)
  {
    items: <Menu.Group>
      <Menu.Item
        testID="atmosphereCardShare"
        label=shareLabel
        onPress={() => {
          logAction(AppEnv.isWeb ? #copyLink : #share)
          feedback(sendFeedback, "app.bsky.feed.defs#interactionShare")
          Sharing.shareUrl(uri)->ignore
        }}
      >
        <Menu.ItemText>{React.string(shareLabel)}</Menu.ItemText>
        <ShareMenuItemsUi.ItemIcon
          icon={AppEnv.isWeb
            ? SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
            : SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"}
          position=#right
        />
      </Menu.Item>
      <Menu.Item
        testID="atmosphereCardCreatePost"
        label={translate(Lingui.msgTag`Create post`)}
        onPress={() => {
          logAction(#createPost)
          requireAuth(() => openComposer({text: uri, logContext: #Other}))->ignore
        }}
      >
        <Menu.ItemText>{React.string(translate(Lingui.msgTag`Post to Bluesky`))}</Menu.ItemText>
        <ShareMenuItemsUi.ItemIcon icon={SvgIconBrandsMark.\"Mark"} position=#right />
      </Menu.Item>
      {canSendViaChat
        ? <Menu.Item
            testID="atmosphereCardSendViaChat"
            label={translate(Lingui.msgTag`Send via chat`)}
            onPress={() => {
              logAction(#sendViaChat)
              BadgeUi.openDialog(sendViaChatControl)
            }}
          >
            <Menu.ItemText>{React.string(translate(Lingui.msgTag`Send via chat`))}</Menu.ItemText>
            <ShareMenuItemsUi.ItemIcon
              icon={SvgIconPaperPlane.\"PaperPlane_Stroke2_Corner0_Rounded"} position=#right
            />
          </Menu.Item>
        : ReactElements.falseNode}
    </Menu.Group>,
    // The chooser survives closing the menu.
    dialog: <ShareViaChatDialog
      control=sendViaChatControl
      onSelectChat={conversation => {
        feedback(sendFeedback, "app.bsky.feed.defs#interactionShare")
        ReactNavigation.navigateWithParams(
          navigation,
          "MessagesConversation",
          {conversation, text: uri},
        )->ignore
      }}
    />,
  }
}

@react.component
let make = (~item) => {
  let {translate} = Lingui.useLingui()
  let label = translate(Lingui.msgTag`Share`)
  let triggerLabel = translate(Lingui.msgTag`Open share menu`)
  let {items, dialog} = useAtmosphereShareMenu(item, #share)
  let menuControl = PostMenuAnchor.useMenuControl()
  let analytics = PostUi.useAnalytics()
  let content = AtmosphereMetricsContext.useAtmosphereContentContext()
  let control = AtmosphereMenuMetrics.loggedControl(menuControl, analytics, content, #share)
  <PostMenuAnchor.Root control>
    <Menu.Trigger label=triggerLabel>
      {({props}) =>
        <Tooltip label color=#subtle>
          {trigger(
            props,
            triggerLabel,
            "atmosphereShareMenuTrigger",
            None,
            <ActionButton.IconView
              icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
            />,
          )}
        </Tooltip>}
    </Menu.Trigger>
    <AppThemeProvider>
      <Menu.Outer>{items}</Menu.Outer>
      {dialog}
    </AppThemeProvider>
  </PostMenuAnchor.Root>
}

let \"AtmosphereShareMenu" = make
