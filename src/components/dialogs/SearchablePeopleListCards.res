module U = InitiateChatFlowUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module P = DmProfilePickerUi
module Lingui = Bindings.Lingui
let txt = React.string
let obj = fields => Style.Object(fields)
let opacity = obj(dict{"opacity": V.toUnknown(0.5)})

let hoverStyle = (t: Ui.theme, interaction: Ui.interaction) => Style.Object(
  interaction.pressed || interaction.focused || interaction.hovered
    ? t.atoms->U.bgContrast25
    : t.atoms.bg,
)

let cardStyle = (t, enabled, interaction) => Style.Array([
  Ui.flex1,
  Ui.pySm,
  DmRequestListUi.pxLg,
  enabled ? hoverStyle(t, interaction) : opacity,
])

module LegacyAvatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, disabledPreview: bool}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

@get external memberCount: DmLexicon.groupDetails => float = "memberCount"

module ExistingChatCard = {
  @react.component
  let make = (~convo: Util.convoWithDetails, ~moderationOpts, ~onPress) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let group = convo.kind == #group
    let enabled = group ? (convo->Util.groupDetails).lockStatus == "unlocked" : true
    let name = group
      ? (convo->Util.groupDetails).name
      : {
          let profile = convo.primaryMember->Option.getUnsafe
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            profile,
            Some(true),
            Nullable.make(
              Profile.moderate(profile, moderationOpts)->ConvoHeaderUi.displayNameModeration(
                #displayName,
              ),
            ),
          )
        }
    let handleOnPress = React.useCallback2(() => onPress(convo.view.id), (onPress, convo.view.id))
    <U.RenderButton
      disabled={!enabled}
      label={l(Lingui.msgTag`Select chat "${Lingui.Text(name)}"`)}
      onPress=handleOnPress
    >
      {interaction =>
        <View style={cardStyle(t, enabled, interaction)}>
          <P.Header>
            {group
              ? React.jsx(AvatarBubbles.\"AvatarBubbles", {profiles: convo.members, size: 40.})
              : <LegacyAvatar
                  profile={convo.primaryMember->Option.getUnsafe}
                  moderationOpts
                  disabledPreview=true
                />}
            <View style={Style.Array([Ui.flex1])}>
              <View style={Style.Array([Ui.flexRow, Ui.alignCenter, U.maxWFull])}>
                <Ui.Text
                  emoji=true
                  style={Style.Array([
                    Ui.textMd,
                    Ui.fontSemiBold,
                    Ui.leadingSnug,
                    Ui.selfStart,
                    Ui.flexShrink,
                  ])}
                  numberOfLines=1.
                >
                  {txt(name)}
                </Ui.Text>
                {!group
                  ? React.jsx(
                      ProfileBadges.\"ProfileBadges",
                      {
                        profile: convo.primaryMember->Option.getUnsafe,
                        size: #md,
                        style: Style.Array([U.plXs]),
                      },
                    )
                  : React.null}
              </View>
              {!group
                ? <P.Handle profile={convo.primaryMember->Option.getUnsafe} />
                : <>
                    {enabled
                      ? <Ui.Text
                          style={Style.Array([
                            Ui.leadingSnug,
                            Style.Object(t.atoms.text_contrast_medium),
                          ])}
                          numberOfLines=2.
                        >
                          {Lingui.trans(
                            Lingui.msg({
                              message: Lingui.pluralText(
                                convo->Util.groupDetails->memberCount,
                                {one: "# member", other: "# members"},
                              ),
                            }),
                          )}
                        </Ui.Text>
                      : <Ui.Text
                          style={Style.Array([
                            Ui.leadingSnug,
                            Style.Object(t.atoms.text_contrast_high),
                          ])}
                          numberOfLines=2.
                        >
                          {Lingui.trans(Lingui.msg({message: "Group is locked"}))}
                        </Ui.Text>}
                  </>}
            </View>
          </P.Header>
        </View>}
    </U.RenderButton>
  }
}

module DefaultProfileCard = {
  @react.component
  let make = (~profile, ~moderationOpts, ~onPress) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let enabled = Util.canBeMessaged(profile)
    let moderation = Profile.moderate(profile, moderationOpts)
    let handle = Handles.sanitizeHandle(PostUi.handle(profile), Some("@"), None)
    let displayName = CreateSanitizedDisplayName.createSanitizedDisplayName(
      profile,
      Some(true),
      Nullable.make(moderation->ConvoHeaderUi.displayNameModeration(#displayName)),
    )
    let handleOnPress = React.useCallback2(
      () => onPress(profile->Profile.did),
      (onPress, profile->Profile.did),
    )
    <U.RenderButton
      disabled={!enabled}
      label={l(Lingui.msgTag`Start chat with ${Lingui.Text(displayName)}`)}
      onPress=handleOnPress
    >
      {interaction =>
        <View style={cardStyle(t, enabled, interaction)}>
          <P.Header>
            <LegacyAvatar profile moderationOpts disabledPreview=true />
            <View style={Style.Array([Ui.flex1])}>
              <P.Name profile moderationOpts />
              {enabled
                ? <P.Handle profile />
                : <Ui.Text
                    style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
                    numberOfLines=2.
                  >
                    {Lingui.trans(Lingui.msgTag`${Lingui.Text(handle)} can't be messaged`)}
                  </Ui.Text>}
            </View>
          </P.Header>
        </View>}
    </U.RenderButton>
  }
}

@module("#/alf") @scope("atoms") external roundedXs: Style.t = "rounded_xs"

module Skeleton = {
  @react.component
  let make = () => {
    let t = Ui.useTheme()
    let bg = Style.Object(t.atoms.bg_contrast_25)
    <View
      style={Style.Array([
        Ui.flex1,
        DmRequestListUi.pyMd,
        DmRequestListUi.pxLg,
        Ui.gapMd,
        Ui.alignCenter,
        Ui.flexRow,
      ])}
    >
      <View
        style={Style.Array([
          Ui.roundedFull,
          obj(dict{"width": V.toUnknown(42.), "height": V.toUnknown(42.)}),
          bg,
        ])}
      />
      <View style={Style.Array([Ui.flex1, Ui.gapSm])}>
        <View
          style={Style.Array([
            roundedXs,
            obj(dict{"width": V.toUnknown(80.), "height": V.toUnknown(14.)}),
            bg,
          ])}
        />
        <View
          style={Style.Array([
            roundedXs,
            obj(dict{"width": V.toUnknown(120.), "height": V.toUnknown(10.)}),
            bg,
          ])}
        />
      </View>
    </View>
  }
}

type props = {
  value: string,
  onChangeText: string => unit,
  onEscape: unit => unit,
  inputRef: P.inputRef,
}

let \"SearchInput" = ({value, onChangeText, onEscape, inputRef}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let {
    state: hovered,
    onIn: onMouseEnter,
    onOut: onMouseLeave,
  } = GroupChatJoinUi.useInteractionState()
  let {state: focused, onIn: onFocus, onOut: onBlur} = GroupChatJoinUi.useInteractionState()
  let interacted = hovered || focused
  React.jsxs(
    P.rawView,
    dict{
      ...GroupChatJoinUi.webProps(
        dict{
          "onMouseEnter": V.toUnknown(onMouseEnter),
          "onMouseLeave": V.toUnknown(onMouseLeave),
        },
      ),
      "style": V.toUnknown(Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])),
      "children": V.toUnknown(
        React.array([
          React.jsx(
            SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
            dict{
              "size": V.toUnknown("md"),
              "fill": V.toUnknown(interacted ? t.palette.primary_500 : t.palette->P.contrast300),
            },
          ),
          <P.Input
            ref=inputRef
            placeholder={l(Lingui.msg({message: "Search"}))}
            value
            onChangeText
            onFocus
            onBlur
            style={Style.Array([
              Ui.flex1,
              DmRequestListUi.pyMd,
              Ui.textMd,
              Style.Object(t.atoms.text),
            ])}
            placeholderTextColor={t.palette->P.contrast500}
            keyboardAppearance={t->P.themeName == "light" ? #light : #dark}
            returnKeyType=#search
            clearButtonMode=#"while-editing"
            maxLength=50.
            onKeyPress={e => {
              if e.nativeEvent["key"] == "Escape" {
                onEscape()
              }
            }}
            autoCorrect=false
            autoComplete=#off
            autoCapitalize=#none
            autoFocus=true
            accessibilityLabel={l(Lingui.msg({message: "Search profiles"}))}
            accessibilityHint={l(Lingui.msg({message: "Searches for profiles"}))}
          />,
        ]),
      ),
    },
  )
}

let \"SearchInput" = React.component(\"SearchInput")
