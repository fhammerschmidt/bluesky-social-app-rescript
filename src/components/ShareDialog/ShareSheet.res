module Style = NativeStyle

type props = ShareSheetUi.props
type controlledProps = ShareSheetUi.controlledProps
@get external rawActions: props => Nullable.t<array<ShareSheetUi.action>> = "actions"
@get external rawTiles: props => Nullable.t<array<ShareSheetUi.appTile>> = "appTiles"
@get external rawOnShare: props => Nullable.t<unit => unknown> = "onShare"
@get external rawBeforeChat: props => Nullable.t<unit => unknown> = "onBeforeSendToChat"
@get external rawChildren: props => React.element = "children"
@get external chatEmbed: ShareSheetUi.subject => Nullable.t<string> = "chatEmbed"
@get external notice: ShareSheetUi.subject => Nullable.t<string> = "loggedInOnlyNotice"
@get external account: BadgeUi.session => Nullable.t<BadgeUi.account> = "currentAccount"
@module("#/env") external isIpad: bool = "IS_IPAD"
@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"
@get external bgContrast50: RescriptUi.themeAtoms => Style.t = "bg_contrast_50"
@get external textContrastLow: RescriptUi.themeAtoms => RescriptUi.colorAtom = "text_contrast_low"

type subjectKind = [#post | #profile | #feed | #list]

type nativeMetricData = {
  uri: string,
  authorDid: string,
  subjectType: subjectKind,
  entryPoint: [#ShareMenu],
  os: string,
}

type resultMetricData = {
  uri: string,
  authorDid: string,
  subjectType: subjectKind,
  entryPoint: [#ShareMenu],
}

type copyMetricData = {uri: string, subjectType: subjectKind}
type dmMetricData = {uri: string, authorDid: string, subjectType: subjectKind}
type recentMetricData = {uri: string, authorDid: string, subjectType: subjectKind, position: float}

@send
external nativeMetric: (
  PostUi.analytics,
  [#"share:press:nativeShare"],
  nativeMetricData,
) => unknown = "metric"

@send
external resultMetric: (
  PostUi.analytics,
  [#"share:nativeShare:result"],
  resultMetricData,
) => unknown = "metric"

@send
external copyMetric: (PostUi.analytics, [#"share:press:copyLink"], copyMetricData) => unknown =
  "metric"

@send
external dmMetric: (
  PostUi.analytics,
  [#"share:press:dmSelected" | #"share:press:openDmSearch"],
  dmMetricData,
) => unknown = "metric"

@send
external recentMetric: (PostUi.analytics, [#"share:press:recentDm"], recentMetricData) => unknown =
  "metric"

type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
type embedParams = {conversation: string, embed: string, embedSource: [#recentChat | #chatSearch]}
type textParams = {conversation: string, text: string}

@send
external navigateEmbed: (navigation, [#MessagesConversation], embedParams) => unknown = "navigate"

@send
external navigateText: (navigation, [#MessagesConversation], textParams) => unknown = "navigate"

module MenuRoot = {
  type props = {control: BadgeUi.dialogControl, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module MenuOuter = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

@module("@babel/runtime/helpers/objectWithoutProperties")
external restSheetProps: (controlledProps, array<string>) => props = "default"

let sheetExcluded = ["control"]

@obj external glyphProps: (~size: [#sm | #md], ~fill: string) => TEMPLATE.iconProps = ""

module SearchButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SearchChatsButton = {
  type props = {onPress: unit => unit}

  let make = React.component(@directive("'use memo'") ({onPress}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    <SearchButton
      testID="postDropdownSendViaDMBtn"
      label={translate(Lingui.msgTag`Search chats`)}
      accessibilityHint={translate(Lingui.msgTag`Opens a list of people and chats to send it to`)}
      onPress
    >
      {interaction =>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
            RescriptUi.pxMd,
            interaction.pressed
              ? Style.Object(theme.atoms.bg_contrast_100)
              : bgContrast50(theme.atoms),
            Style.Object(
              dict{"height": JsValue.toUnknown(44.0), "borderRadius": JsValue.toUnknown(10.0)},
            ),
          ])}
        >
          {React.jsx(
            SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
            glyphProps(~size=#md, ~fill=RescriptUi.color(textContrastLow(theme.atoms))),
          )}
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textMd, Style.Object(textContrastLow(theme.atoms))])}
          >
            {Lingui.trans(Lingui.msgTag`Search chats`)}
          </RescriptUi.Text>
        </NativeView>}
    </SearchButton>
  })
}

module PasteHint = {
  type props = {message: string, overChats: bool}

  let make = React.component(@directive("'use memo'") ({message, overChats}: props) =>
    <Reanimated.EnteringPointerView
      entering={Reanimated.duration(Reanimated.fadeIn, 150.0)}
      pointerEvents=#none
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.alignCenter,
        RescriptUi.z50,
        Style.Object(dict{"left": JsValue.toUnknown(0.0), "right": JsValue.toUnknown(0.0)}),
        overChats
          ? Style.Array([Style.Object(dict{"bottom": JsValue.toUnknown("100%")}), RescriptUi.mbSm])
          : Style.Object(dict{"top": JsValue.toUnknown(0.0)}),
      ])}
    >
      <RescriptUi.Toast.ConfigProvider id="sharePasteHint" kind=#success>
        <RescriptUi.Toast.Outer>
          <RescriptUi.Toast.Icon />
          <RescriptUi.Toast.Text>{React.string(message)}</RescriptUi.Toast.Text>
        </RescriptUi.Toast.Outer>
      </RescriptUi.Toast.ConfigProvider>
    </Reanimated.EnteringPointerView>
  )
}

module InstalledAppsShareRow = {
  type props = {
    showApps: bool,
    overChats: bool,
    actions: array<ShareSheetUi.action>,
    appTiles: array<ShareSheetUi.appTile>,
    subject: ShareSheetUi.subject,
    onShare: unit => unknown,
  }

  type rowRest = {
    actions: array<ShareSheetUi.action>,
    appTiles: array<ShareSheetUi.appTile>,
    subject: ShareSheetUi.subject,
    onShare: unit => unknown,
  }

  type rowStart = {platformIds: array<ShareCatalogUi.id>, onPasteHint: string => unit}

  @module("@babel/runtime/helpers/objectWithoutProperties")
  external rowRest: (props, array<string>) => rowRest = "default"

  @val @scope("Object") external rowProps: (rowStart, rowRest) => ShareRow.props = "assign"
  let excluded = ["showApps", "overChats"]

  let make = React.component(@directive("'use memo'") (props: props) => {
    let showApps = props.showApps
    let overChats = props.overChats
    let rest = rowRest(props, excluded)
    let installed = UseInstalledSharePlatforms.useInstalledSharePlatforms({enabled: showApps})
    let state = JsArray.babelPair(ReactState.useEmptyStringState())
    let pasteHint = JsArray.pairFirst(state)
    let setPasteHint = JsArray.pairSecond(state)
    <>
      {switch pasteHint {
      | Some(message) if JsValue.isTruthy(message) => <PasteHint message overChats />
      | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(pasteHint))
      }}
      {React.jsx(
        ShareRow.make,
        rowProps(
          {
            platformIds: showApps && JsValue.isTruthy(installed)
              ? Nullable.getUnsafe(installed)
              : [],
            onPasteHint: message => {
              setPasteHint(Some(message))
              NativeApi.announceForAccessibility(message)
            },
          },
          rest,
        ),
      )}
    </>
  })
}

module ShareSheetBody = {
  type props = {
    showChats: bool,
    onOpenDmSearch: unit => unit,
    onSelectRecentChat: (string, float) => unit,
    actions: array<ShareSheetUi.action>,
    appTiles: array<ShareSheetUi.appTile>,
    subject: ShareSheetUi.subject,
    onShare: unit => unknown,
    children: React.element,
  }

  let make = React.component(@directive("'use memo'") (props: props) => {
    let theme = RescriptUi.useTheme()
    let showChatGrid = ShareSheetChatGrid.useShowChatGrid(props.showChats)
    let showChats = props.showChats
    let gutter = ShareSheetConstants.\"SHEET_GUTTER"
    <NativeView style={Style.Array([RescriptUi.gapLg, RescriptUi.ptSm])}>
      {if showChats {
        <NativeView style={Style.Array([RescriptUi.gapXl])}>
          <SearchChatsButton onPress=props.onOpenDmSearch />
          {if showChatGrid {
            <RecentChats layout=#grid onSelectChat=props.onSelectRecentChat />
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
      } else {
        ReactElements.falseNode
      }}
      <NativeView
        style={Style.Array([
          RescriptUi.gapLg,
          showChats
            ? Style.Object(dict{"paddingTop": JsValue.toUnknown(spaceSm + RescriptUi.spaceLg)})
            : Style.False,
          showChatGrid
            ? Style.Object(dict{"marginTop": JsValue.toUnknown(-RescriptUi.spaceLg)})
            : Style.False,
        ])}
      >
        {if showChats && !(isIpad && RescriptUi.isLiquidGlass) {
          <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              Style.Object(theme.atoms.bg),
              Style.Object(
                dict{
                  "top": JsValue.toUnknown(0.0),
                  "bottom": JsValue.toUnknown(0.0),
                  "left": JsValue.toUnknown(gutter * -1.0),
                  "right": JsValue.toUnknown(gutter * -1.0),
                  "boxShadow": JsValue.toUnknown(
                    `0 -4px 12px 0 ${RescriptUi.alpha(RescriptUi.black(theme.palette), 0.06)}`,
                  ),
                },
              ),
            ])}
          />
        } else {
          ReactElements.falseNode
        }}
        {if showChats {
          <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              Style.Object(theme.atoms.bg_contrast_100),
              Style.Object(
                dict{
                  "top": JsValue.toUnknown(0.0),
                  "left": JsValue.toUnknown(gutter * -1.0),
                  "right": JsValue.toUnknown(gutter * -1.0),
                  "height": JsValue.toUnknown(NativeApi.StyleSheet.value.hairlineWidth),
                },
              ),
            ])}
          />
        } else {
          ReactElements.falseNode
        }}
        <InstalledAppsShareRow
          showApps={!JsValue.isTruthy(notice(props.subject))}
          actions=props.actions
          appTiles={JsValue.isTruthy(notice(props.subject)) ? [] : props.appTiles}
          subject=props.subject
          onShare=props.onShare
          overChats=showChatGrid
        />
        {
          let noticeValue = notice(props.subject)
          if JsValue.isTruthy(noticeValue) {
            <NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
                RescriptUi.gapXs,
                RescriptUi.pbXs,
              ])}
            >
              {React.jsx(
                SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
                glyphProps(~size=#sm, ~fill=RescriptUi.color(theme.atoms.text)),
              )}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  RescriptUi.leadingSnug,
                  Style.Object(theme.atoms.text),
                ])}
              >
                {React.string(Nullable.getUnsafe(notice(props.subject)))}
              </RescriptUi.Text>
            </NativeView>
          } else {
            ReactElements.FalsyChild.make(JsValue.toUnknown(noticeValue))
          }
        }
        {props.children}
      </NativeView>
    </NativeView>
  })
}

module StackedSendViaChatDialog = {
  @send external closeRawThen: (BadgeUi.dialogControl, unit => unit) => unknown = "close"

  @obj
  external chatProps: (
    ~control: BadgeUi.dialogControl,
    ~onSelectChat: string => unknown,
  ) => ShareViaChatDialog.props = ""

  type props = {control: BadgeUi.dialogControl, onSelectChat: string => unit}

  let make = React.component(@directive("'use memo'") ({control, onSelectChat}: props) => {
    let sheetControl = BadgeUi.useDialogContext()
    React.jsx(
      ShareViaChatDialog.\"SendViaChatDialog",
      chatProps(~control, ~onSelectChat=conversation =>
        closeRawThen(sheetControl, () => onSelectChat(conversation))
      ),
    )
  })
}

let \"ShareSheetOuter" = React.component((props: props) => {
  let subject = props.subject
  let actions = rawActions(props)
  let actions = actions === Nullable.undefined ? [] : Nullable.getUnsafe(actions)
  let appTiles = rawTiles(props)
  let appTiles = appTiles === Nullable.undefined ? [] : Nullable.getUnsafe(appTiles)
  let onShare = rawOnShare(props)
  let onShare =
    onShare === Nullable.undefined ? () => JsValue.toUnknown() : Nullable.getUnsafe(onShare)
  let onBeforeSendToChat = rawBeforeChat(props)
  let children = rawChildren(props)
  let analytics = PostUi.useAnalytics()
  let session = BadgeUi.useSession()
  let hasSession = session.hasSession
  let currentAccount = account(session)
  let {translate} = Lingui.useLingui()
  let navigation = useNavigation()
  let sendViaChatControl = BadgeUi.useDialogControl()
  let ageAssurance = ModerationScreenUi.useAgeAssurance()
  let uri = subject.uri
  let authorDid = subject.authorDid
  let subjectType = subject.kind
  let showChats = hasSession && ageAssurance.state.access == ageAssurance.access["Full"]
  let onNativeShare = () => {
    nativeMetric(
      analytics,
      #"share:press:nativeShare",
      {uri, authorDid, subjectType, entryPoint: #ShareMenu, os: (NativeApi.Platform.os :> string)},
    )->ignore
    Sharing.shareUrl(subject.url)
    ->JsPromise.thenDo(result =>
      switch result {
      | Some(result) if JsValue.isTruthy(result) =>
        resultMetric(
          analytics,
          #"share:nativeShare:result",
          JsObject.assignOne({uri, authorDid, subjectType, entryPoint: #ShareMenu}, result),
        )->ignore
      | _ => ()
      }
    )
    ->ignore
    onShare()->ignore
  }
  let onCopyLink = async () => {
    copyMetric(analytics, #"share:press:copyLink", {uri, subjectType})->ignore
    let _ = await (
      ShareCatalogUi.isIos
        ? ExpoClipboard.setUrlAsync(subject.url)
        : ExpoClipboard.setStringAsync(subject.url)
    )
    RescriptUi.Toast.showRaw(
      JsValue.toUnknown(translate(Lingui.msgTag`Copied to clipboard`)),
      {kind: #success},
    )
    onShare()->ignore
  }
  let openChat = (conversation, source) => {
    if JsValue.isTruthy(chatEmbed(subject)) {
      switch onBeforeSendToChat {
      | Nullable.Value(callback) => callback()->ignore
      | _ => ()
      }
      navigateEmbed(
        navigation,
        #MessagesConversation,
        {conversation, embed: Nullable.getUnsafe(chatEmbed(subject)), embedSource: source},
      )->ignore
    } else {
      navigateText(navigation, #MessagesConversation, {conversation, text: subject.url})->ignore
    }
  }
  let onSelectRecentChat = (conversation, position) => {
    recentMetric(
      analytics,
      #"share:press:recentDm",
      {uri, authorDid, subjectType, position},
    )->ignore
    openChat(conversation, #recentChat)
  }
  let onSelectSearchedChat = conversation => {
    dmMetric(analytics, #"share:press:dmSelected", {uri, authorDid, subjectType})->ignore
    if JsValue.isTruthy(currentAccount) {
      ShareSheetChatGrid.rememberHasChats(Nullable.getUnsafe(currentAccount).did, true)
    }
    openChat(conversation, #chatSearch)
  }
  let onOpenDmSearch = () => {
    dmMetric(analytics, #"share:press:openDmSearch", {uri, authorDid, subjectType})->ignore
    BadgeUi.openDialog(sendViaChatControl)
  }
  let allActions: array<ShareSheetUi.action> = [
    {
      id: "copyLink",
      label: translate(Lingui.msgTag`Copy link`),
      icon: SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded",
      onPress: () => onCopyLink()->ignore,
    },
  ]
  for action of actions {
    allActions->Array.push(action)->ignore
  }
  allActions
  ->Array.push({
    id: "more",
    label: translate(
      Lingui.msg({
        message: "More",
        comment: "Share menu item that opens the system share sheet with every other way to share",
      }),
    ),
    accessibilityLabel: translate(Lingui.msgTag`More ways to share`),
    icon: SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
    onPress: onNativeShare,
  })
  ->ignore
  <MenuOuter>
    <ShareSheetBody
      showChats onOpenDmSearch onSelectRecentChat actions=allActions appTiles subject onShare
    >
      {children}
    </ShareSheetBody>
    <StackedSendViaChatDialog control=sendViaChatControl onSelectChat=onSelectSearchedChat />
  </MenuOuter>
})

module Outer = {
  let make = \"ShareSheetOuter"
}

let \"ShareSheet" = React.component(@directive("'use memo'") (props: controlledProps) => {
  let control = props.control
  let rest = restSheetProps(props, sheetExcluded)
  <MenuRoot control>{React.jsx(Outer.make, JsObject.copy(rest))}</MenuRoot>
})

let make = \"ShareSheet"
