module Style = NativeStyle

type initialRender = {minItemHeight: float}

@module("#/lib/hooks/useInitialNumToRender")
external useInitialNumToRender: initialRender => int = "useInitialNumToRender"

let useRefreshOnFocus = UseRefreshOnFocus.useRefreshOnFocus

@tag("type")
type requestItem =
  | @as("incoming") Incoming({view: DmLexicon.convo})
  | @as("outgoing") Outgoing({view: DmRequestListUi.outgoing})

@tag("type")
type chatItem = | @as("CONVERSATION") Conversation({conversation: DmLexicon.convo, selected: bool})

type listProps<'item> = {
  ref?: ProfileSectionUi.listRef,
  data: array<'item>,
  renderItem: NativeControls.FlatList.item<'item> => React.element,
  keyExtractor: 'item => string,
  refreshing: bool,
  onRefresh: unit => unit,
  onEndReached: unit => unit,
  @as("ListHeaderComponent") listHeaderComponent?: React.element,
  @as("ListFooterComponent") listFooterComponent: React.element,
  onEndReachedThreshold: float,
  onContentSizeChange?: (float, float) => unit,
  initialNumToRender: int,
  windowSize: int,
  desktopFixedHeight: bool,
  sideBorders: bool,
  disableFullWindowScroll?: bool,
  style?: Style.t,
  contentContainerStyle?: Style.t,
}

module List = {
  @module("#/view/com/util/List") external make: React.component<listProps<'item>> = "List"
}

module EmptyState = {
  type props = {
    icon: EmptyStateUi.icon,
    iconSize: [#"4xl"],
    textStyle: Style.t,
    iconColor: string,
    message: string,
    style: Style.t,
    button?: EmptyStateUi.button<unit => unit>,
  }

  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module Button = {
  type props = {
    label: string,
    size: [#small],
    color: [#primary | #secondary | #secondary_inverted],
    shape?: [#round],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = DmRequestListUi.ButtonIcon
module ButtonText = DmRequestListUi.ButtonText

@module("#/lib/strings/errors") external cleanError: Nullable.t<unknown> => string = "cleanError"
@module("#/alf") @scope("atoms") external pt3xl: Style.t = "pt_3xl"
@module("#/alf") @scope("atoms") external ptMd: Style.t = "pt_md"
@module("#/alf") @scope("atoms") external pySm: Style.t = "py_sm"
@module("#/alf") @scope("atoms") external pb5xl: Style.t = "pb_5xl"
@module("#/alf") @scope("atoms") external pbXl: Style.t = "pb_xl"
@module("#/alf") @scope("atoms") external pbSm: Style.t = "pb_sm"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"

let emptyError = (~theme: RescriptUi.theme, ~translate, ~error, ~refetch) => {
  let message = cleanError(error)
  <>
    <NativeView style={Style.Array([pt3xl, RescriptUi.alignCenter])}>
      {React.jsx(
        SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
        dict{
          "width": JsValue.toUnknown(48),
          "fill": JsValue.toUnknown(RescriptUi.textContrastLow(theme.atoms)->RescriptUi.color),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([ptMd, pbSm, RescriptUi.text2xl, RescriptUi.fontSemiBold])}
      >
        {Lingui.trans(Lingui.msgTag`Whoops!`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          pbXl,
          RescriptUi.textCenter,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
          Style.Object(dict{"maxWidth": JsValue.toUnknown(360)}),
        ])}
      >
        {React.string(
          message === "" ? translate(Lingui.msgTag`Failed to load conversations`) : message,
        )}
      </RescriptUi.Text>
      <Button
        label={translate(Lingui.msgTag`Reload conversations`)}
        size=#small
        color=#secondary_inverted
        onPress={() => refetch()->ignore}
      >
        <ButtonText>{Lingui.trans(Lingui.msgTag`Retry`)}</ButtonText>
        <ButtonIcon
          icon={SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
        />
      </Button>
    </NativeView>
  </>
}

@module("#/lib/appState") external useAppState: unit => string = "useAppState"

let usePollOnFocus = () => {
  let bus = ChatEventBus.useMessagesEventBus()
  let isActive = useAppState() === "active"
  ReactNavigation.useFocusEffectOptionalCleanup(
    React.useCallback2(
      () =>
        isActive
          ? Some(bus.requestPollInterval(ConvoConstants.\"MESSAGE_SCREEN_POLL_INTERVAL"))
          : None,
      (bus, isActive),
    ),
  )
}

let refreshWithGuard = (setIsPTRing, refresh) => {
  setIsPTRing(true)
  NativeControl.createAwaitGuard(
    _ => refresh(),
    () => setIsPTRing(false),
    reason => {
      DmStatusUi.logError("Failed to refresh conversations", {message: JsValue.toUnknown(reason)})
      setIsPTRing(false)
    },
  )()->ignore
}

let useOnEndReached = (~isFetchingNextPage, ~hasNextPage, ~isError, ~fetchNextPage) =>
  React.useCallback4(() => {
    if !isFetchingNextPage && hasNextPage && !isError {
      NativeControl.createAwaitGuard(
        _ => fetchNextPage(),
        () => (),
        reason =>
          DmStatusUi.logError(
            "Failed to load more conversations",
            {message: JsValue.toUnknown(reason)},
          ),
      )()->ignore
    }
  }, (isFetchingNextPage, hasNextPage, isError, fetchNextPage))

type content = Rows | Loading | LoadFailed | Empty

let content = (items, isLoading, isError) =>
  switch (items->Array.length === 0, isLoading, isError) {
  | (false, _, _) => Rows
  | (true, true, _) => Loading
  | (true, false, true) => LoadFailed
  | (true, false, false) => Empty
  }

let footer = (~isFetchingNextPage, ~hasNextPage, ~error, ~fetchNextPage) =>
  <Lists.Footer
    isFetchingNextPage
    hasNextPage
    error={Nullable.make(cleanError(error))}
    onRetry=fetchNextPage
    style={Style.Object(dict{"borderColor": JsValue.toUnknown("transparent")})}
  />

type messageParams = {pushToConversation?: string, pushToNewGroupChat?: bool}
type messageRoute = {params: Nullable.t<messageParams>}
type screenProps = {navigation: ReactNavigation.navigation, route: messageRoute}
type clearConversation = {pushToConversation: option<string>}
type clearGroup = {pushToNewGroupChat: option<bool>}
type conversationParams = {conversation: string}

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/state/events")
external listenSoftReset: (unit => unit) => unit => unit = "listenSoftReset"

module SettingsLink = {
  type props = {
    to: string,
    label: string,
    size: [#small],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module MenuItemIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/InlineMenu") external make: React.component<props> = "ItemIcon"
}

@module("#/components/Button") external triggerButton: React.component<dict<unknown>> = "Button"

let verificationInstructions = (key): EmailDialogTypes.verifyConfig => {
  instructions: [
    React.jsxKeyed(
      Lingui.transComponent,
      Lingui.msgTag`Before you can message another user, you must first verify your email.`,
      ~key,
      (),
    ),
  ],
}

let newChatButton = (translate, onPress): EmptyStateUi.button<unit => unit> => {
  label: translate(Lingui.msgTag`New chat`),
  text: translate(Lingui.msgTag`New chat`),
  onPress,
  size: #small,
  color: #primary,
  icon: SvgIconMessage.\"MessagePlus_Stroke2_Corner0_Rounded",
}

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external outgoingSchema: LexiconBindings.schema<DmRequestListUi.outgoing> = "joinRequestConvoView"
