module Style = NativeStyle
module Profile = ProfileModeration

type layout = RecentChatsQuery.layout
@module("#/alf") @scope(("tokens", "space")) external space2xs: float = "_2xs"
@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"

let width = 80.0
let avatarSize = width - 8.0
let gridItemHeight = avatarSize + spaceSm + 16.0
let gridRowGap = RescriptUi.spaceLg
// Shows 2½ rows, leaving a clear visual hint that the grid scrolls.
let gridHeight = gridItemHeight * 2.5 + gridRowGap * 2.0

let getGridHeight = chatCount => {
  let rows = Math.ceil(chatCount / Int.toFloat(RecentChatsQuery.gridColumns))
  Math.min(
    gridHeight,
    space2xs +
    rows * gridItemHeight +
    (rows - 1.0) * gridRowGap +
    RescriptUi.spaceMd +
    RescriptUi.spaceLg,
  )
}

let useRecentChats = RecentChatsQuery.useRecentChats

type props = {onSelectChat: (string, float) => unit, layout?: layout}
@get external rawLayoutProp: props => Nullable.t<layout> = "layout"
@get external rawOnSelectChat: props => (string, float) => unknown = "onSelectChat"
@send external closeThen: (BadgeUi.dialogControl, unit => unknown) => unknown = "close"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

module ChatButton = {
  type props = {onPress: unit => unit, label: string, style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "Button"
}

@obj
external avatarProps: (
  ~avatar: Nullable.t<string>,
  ~size: float,
  ~\"type": AvatarReadOnly.kind,
  ~moderation: Nullable.t<Profile.ui>,
) => AvatarReadOnly.props = ""

@get external bgContrast50: RescriptUi.themeAtoms => Style.t = "bg_contrast_50"

module RecentChatItem = {
  type props = {
    onPress: unit => unit,
    moderationOpts: Profile.options,
    convo: Util.convoWithDetails,
    primaryMember: Profile.view,
    isGrid: bool,
  }

  let make = React.component(@directive("'use memo'") (
    {onPress, moderationOpts, convo, primaryMember, isGrid}: props,
  ) => {
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let primaryProfile = ProfileShadow.useProfileShadow(primaryMember)
    let moderation = Profile.moderate(primaryProfile, moderationOpts)
    let name =
      convo.kind == #group
        ? Util.groupDetails(convo).name
        : CreateSanitizedDisplayName.createSanitizedDisplayName(
            primaryProfile,
            Some(true),
            Nullable.make(ConvoHeaderUi.displayNameModeration(moderation, #displayName)),
          )
    if (
      convo.kind == #direct &&
        (BlockedAndMuted.isBlockedOrBlocking(primaryProfile) ||
        JsValue.isTruthy(BlockedAndMuted.isMuted(primaryProfile)))
    ) {
      React.null
    } else {
      <ChatButton
        onPress
        label={translate(Lingui.msgTag`Send post to ${Lingui.Text(name)}`)}
        style={Style.Array([
          RescriptUi.flexCol,
          RescriptUi.gapSm,
          RescriptUi.justifyStart,
          RescriptUi.alignCenter,
          isGrid
            ? Style.Array([
                RescriptUi.pxXs,
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(
                      `${Float.toString(100.0 / Int.toFloat(RecentChatsQuery.gridColumns))}%`,
                    ),
                  },
                ),
              ])
            : Style.Object(dict{"width": JsValue.toUnknown(width)}),
        ])}
      >
        {if convo.kind == #group {
          <AvatarBubbles profiles=convo.members size=avatarSize />
        } else {
          React.jsx(
            UserAvatar.make,
            avatarProps(
              ~avatar=Profile.avatar(primaryProfile),
              ~size=avatarSize,
              ~\"type"=PostUi.avatarKind(primaryProfile) :> AvatarReadOnly.kind,
              ~moderation=Nullable.make(Profile.ui(moderation, "avatar")),
            ),
          )
        }}
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.wFull,
          ])}
        >
          <RescriptUi.Text
            emoji=true
            style={Style.Array([
              RescriptUi.textXs,
              RescriptUi.leadingSnug,
              Style.Object(isGrid ? theme.atoms.text : theme.atoms.text_contrast_medium),
            ])}
            numberOfLines=1.0
          >
            {React.string(name)}
          </RescriptUi.Text>
          {if convo.kind == #direct {
            <ProfileBadges
              profile=primaryProfile size=#xs style={Style.Array([RescriptUi.pl2xs])}
            />
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
      </ChatButton>
    }
  })
}

module ConvoSkeleton = {
  type props = {isGrid: bool}

  let make = React.component(@directive("'use memo'") ({isGrid}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.flexCol,
        RescriptUi.justifyStart,
        RescriptUi.alignCenter,
        isGrid
          ? Style.Array([
              RescriptUi.gapSm,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(
                    `${Float.toString(100.0 / Int.toFloat(RecentChatsQuery.gridColumns))}%`,
                  ),
                  "height": JsValue.toUnknown(gridItemHeight),
                },
              ),
            ])
          : Style.Array([
              RescriptUi.gapXs,
              Style.Object(
                dict{"width": JsValue.toUnknown(width), "height": JsValue.toUnknown(width + 15.0)},
              ),
            ]),
      ])}
    >
      <NativeView
        style={Style.Array([
          bgContrast50(theme.atoms),
          Style.Object(
            dict{"width": JsValue.toUnknown(avatarSize), "height": JsValue.toUnknown(avatarSize)},
          ),
          RescriptUi.roundedFull,
        ])}
      />
      <NativeView
        style={Style.Array([
          bgContrast50(theme.atoms),
          Style.Object(
            dict{"width": JsValue.toUnknown(avatarSize), "height": JsValue.toUnknown(10.0)},
          ),
          RescriptUi.roundedXs,
        ])}
      />
    </NativeView>
  })
}

module NoConvos = {
  type props = {}

  let make = React.component(@directive("'use memo'") (_: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
        RescriptUi.px2xl,
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.inset0,
          Style.Object(theme.atoms.bg_contrast_25),
          Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}),
        ])}
      />
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          Style.Object(theme.atoms.text_contrast_high),
          RescriptUi.textCenter,
          RescriptUi.fontSemiBold,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Start a conversation, and it will appear here.`)}
      </RescriptUi.Text>
    </NativeView>
  })
}

let \"RecentChats" = React.component((props: props) => {
  let onSelectChatProp = rawOnSelectChat(props)
  let layout = rawLayoutProp(props)
  let layout = layout === Nullable.undefined ? Nullable.make(#row) : layout
  let control = useDialogContext()
  let isGrid = layout === Nullable.make(#grid)
  let convos = useRecentChats(Nullable.make(RecentChatsQuery.recentLayoutOptions(~layout)))
  let moderationOpts = ConvoHeaderUi.useModerationOpts()
  let scrollState = JsArray.babelPair(ReactState.useBoolState(false))
  let isScrolled = JsArray.pairFirst(scrollState)
  let setIsScrolled = JsArray.pairSecond(scrollState)
  let theme = RescriptUi.useTheme()
  let onSelectChat = (id, position) =>
    closeThen(control, () => onSelectChatProp(id, position))->ignore
  switch moderationOpts {
  | Nullable.Value(moderationOpts) =>
    let items = switch convos {
    | Nullable.Value(convos) if JsArray.rawLength(convos) > 0.0 =>
      convos->Array.mapWithIndex(({convo, primaryMember}: RecentChatsQuery.item, position) =>
        <RecentChatItem
          key=convo.view.id
          convo
          primaryMember
          onPress={() => onSelectChat(convo.view.id, Int.toFloat(position))}
          moderationOpts
          isGrid
        />
      )
    | _ =>
      JsArray.fromLengthWithIndex(
        {length: Int.toFloat(isGrid ? RecentChatsQuery.gridColumns * 3 : 5)},
        (_, index) =>
          ReactElements.jsxNumericKey(
            ConvoSkeleton.make,
            {ConvoSkeleton.isGrid: isGrid},
            Int.toFloat(index),
          ),
      )
    }
    if isGrid {
      if (
        switch convos {
        | Nullable.Value(convos) => JsArray.rawLength(convos) == 0.0
        | _ => false
        }
      ) {
        React.null
      } else {
        <NativeView
          style={Style.Array([
            RescriptUi.relative,
            Style.Object(
              dict{
                "marginHorizontal": JsValue.toUnknown(ShareSheetConstants.\"SHEET_GUTTER" * -1.0),
              },
            ),
          ])}
        >
          <NativeControls.ScrollView
            style={Style.Object(
              dict{
                "height": JsValue.toUnknown(
                  switch convos {
                  | Nullable.Value(convos) if JsArray.rawLength(convos) > 0.0 =>
                    getGridHeight(JsArray.rawLength(convos))
                  | _ => gridHeight
                  },
                ),
              },
            )}
            contentContainerStyle={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.flexWrap,
              RescriptUi.pt2xs,
              RescriptUi.pbMd,
              Style.Object(
                dict{
                  "paddingHorizontal": JsValue.toUnknown(ShareSheetConstants.\"SHEET_GUTTER"),
                  "rowGap": JsValue.toUnknown(gridRowGap),
                },
              ),
            ])}
            showsVerticalScrollIndicator=false
            scrollEventThrottle=16.0
            onScroll={event => setIsScrolled(event.NativeEvents.nativeEvent.contentOffset.y > 0.0)}
            nestedScrollEnabled=true
          >
            {React.array(items)}
          </NativeControls.ScrollView>
          {if isScrolled {
            <NativeView
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.borderT,
                Style.Object(theme.atoms.border_contrast_low),
                Style.Object(
                  dict{
                    "top": JsValue.toUnknown(0.0),
                    "left": JsValue.toUnknown(ShareSheetConstants.\"SHEET_GUTTER"),
                    "right": JsValue.toUnknown(ShareSheetConstants.\"SHEET_GUTTER"),
                  },
                ),
              ])}
            />
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
      }
    } else {
      <NativeView
        style={Style.Array([
          RescriptUi.relative,
          RescriptUi.flex1,
          Style.Object(dict{"marginHorizontal": JsValue.toUnknown(RescriptUi.spaceMd * -1.0)}),
        ])}
      >
        <NativeControls.ScrollView
          horizontal=true
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.pt2xs,
            Style.Object(dict{"minHeight": JsValue.toUnknown(98.0)}),
          ])}
          contentContainerStyle={Style.Array([RescriptUi.gapSm, RescriptUi.pxMd])}
          showsHorizontalScrollIndicator=false
          nestedScrollEnabled=true
        >
          {React.array(items)}
        </NativeControls.ScrollView>
        {switch convos {
        | Nullable.Value(convos) =>
          JsArray.rawLength(convos) == 0.0 ? <NoConvos /> : ReactElements.falseNode
        | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(convos))
        }}
      </NativeView>
    }
  | _ => React.null
  }
})

let make = \"RecentChats"
