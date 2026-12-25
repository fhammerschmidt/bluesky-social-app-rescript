module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
@module("#/env") external isNative: bool = "IS_NATIVE"

// The media shortcut forwards original open option records, including enumerable symbols.
@get
external openComposerSpread: ProfileListScreenUi.composer => dict<unknown> => unknown =
  "openComposer"

type props = {}

let \"ComposerPrompt" = React.component((_props: props) => {
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let composer = ProfileListScreenUi.useOpenComposer()
  let openComposer = openComposerSpread(composer)
  let profile = ProfileCardUi.useCurrentAccountProfile()
  let (hover, setHover) = Bindings.ReactState.useBoolState(false)
  let onPress = React.useCallback2(() => {
    PostUi.metric(analytics, "composerPrompt:press", dict{})
    openComposer(dict{"logContext": Bindings.JsValue.toUnknown("Fab")})->ignore
  }, (analytics, openComposer))
  // Match the original production React Compiler's child identity across hover-only updates.
  let mediaActions = React.useMemo2(() =>
    <ComposerPromptMediaActions
      onOpenComposer={options => {
        let withContext = Bindings.JsObject.omitOwnEnumerable(options, [])
        Dict.set(withContext, "logContext", Bindings.JsValue.toUnknown("Fab"))
        openComposer(withContext)->ignore
      }}
      onShortcutPress={shortcut =>
        PostUi.metric(
          analytics,
          shortcut == #camera ? "composerPrompt:camera:press" : "composerPrompt:gallery:press",
          dict{},
        )}
    />
  , (openComposer, analytics))
  switch profile {
  | Some(profile) if Bindings.JsValue.isTruthy(profile) =>
    let accessibilityRole = isNative ? Some(#button) : None
    let accessibilityLabel = translate(Lingui.msgTag`Compose new post`)
    let accessibilityHint = translate(Lingui.msgTag`Opens the post composer`)
    let avatar = Profile.avatar(profile)
    let avatarKind = switch Profile.associated(profile) {
    | Some(associated) if Bindings.JsValue.isTruthy(associated.labeler) => #labeler
    | _ => #user
    }
    <Bindings.NativePressable.HoverDynamicAction
      onPress
      accessibilityRole
      accessibilityLabel
      accessibilityHint
      onPointerEnter={() => setHover(true)}
      onPointerLeave={() => setHover(false)}
      style={({pressed}) => Style.Array([
        RescriptUi.relative,
        RescriptUi.flexRow,
        RescriptUi.alignStart,
        Style.Object(
          dict{
            "paddingLeft": Bindings.JsValue.toUnknown(18.),
            "paddingRight": Bindings.JsValue.toUnknown(15.),
          },
        ),
        RescriptUi.pyMd,
        RescriptUi.native(
          Style.Object(
            dict{
              "paddingTop": Bindings.JsValue.toUnknown(10.),
              "paddingBottom": Bindings.JsValue.toUnknown(10.),
            },
          ),
        ),
        RescriptUi.web(Style.Object(dict{"cursor": Bindings.JsValue.toUnknown("pointer")})),
        pressed
          ? RescriptUi.web(Style.Object(dict{"outline": Bindings.JsValue.toUnknown("none")}))
          : Style.False,
      ])}
    >
      <SubtleHover hover />
      <ProfileCardUi.UserAvatar avatar size=42. kind=avatarKind />
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.mlMd,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
          Style.Object(dict{"height": Bindings.JsValue.toUnknown(40.)}),
        ])}
      >
        <RescriptUi.Text
          style={Style.Array([
            Style.Object(theme.atoms.text_contrast_medium),
            RescriptUi.textMd,
            Style.Object(dict{"includeFontPadding": Bindings.JsValue.toUnknown(false)}),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`What's up?`)}
        </RescriptUi.Text>
        {mediaActions}
      </Bindings.NativeView>
    </Bindings.NativePressable.HoverDynamicAction>
  | _ => React.null
  }
})

let make = \"ComposerPrompt"
