module Style = NativeStyle
module Profile = ProfileModeration

// The media shortcut forwards original open option records, including enumerable symbols.
@get
external openComposerSpread: ShellComposerState.openControls => dict<unknown> => unknown =
  "openComposer"

type props = {}

let \"ComposerPrompt" = React.component((_props: props) => {
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let composer = UseOpenComposer.useOpenComposer()
  let openComposer = openComposerSpread(composer)
  let profile = UseCurrentAccountProfile.useCurrentAccountProfile()
  let (hover, setHover) = ReactState.useBoolState(false)
  let onPress = React.useCallback2(() => {
    PostUi.metricEvent(analytics, MetricEvent.composerPromptPress, {})
    openComposer(dict{"logContext": JsValue.toUnknown("Fab")})->ignore
  }, (analytics, openComposer))
  // Match the original production React Compiler's child identity across hover-only updates.
  let mediaActions = React.useMemo2(() =>
    <ComposerPromptMediaActions
      onOpenComposer={options => {
        let withContext = JsObject.omitOwnEnumerable(options, [])
        Dict.set(withContext, "logContext", JsValue.toUnknown("Fab"))
        openComposer(withContext)->ignore
      }}
      onShortcutPress={shortcut =>
        PostUi.metricEvent(
          analytics,
          shortcut == #camera
            ? MetricEvent.composerPromptCameraPress
            : MetricEvent.composerPromptGalleryPress,
          {},
        )}
    />
  , (openComposer, analytics))
  switch profile {
  | Some(profile) if JsValue.isTruthy(profile) =>
    let accessibilityRole = AppEnv.isNative ? Some(#button) : None
    let accessibilityLabel = translate(Lingui.msgTag`Compose new post`)
    let accessibilityHint = translate(Lingui.msgTag`Opens the post composer`)
    let avatar = Profile.avatar(profile)
    let avatarKind = switch Profile.associated(profile) {
    | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
    | _ => #user
    }
    <NativePressable.HoverDynamicAction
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
            "paddingLeft": JsValue.toUnknown(18.),
            "paddingRight": JsValue.toUnknown(15.),
          },
        ),
        RescriptUi.pyMd,
        RescriptUi.native(
          Style.Object(
            dict{
              "paddingTop": JsValue.toUnknown(10.),
              "paddingBottom": JsValue.toUnknown(10.),
            },
          ),
        ),
        RescriptUi.web(Style.Object(dict{"cursor": JsValue.toUnknown("pointer")})),
        pressed
          ? RescriptUi.web(Style.Object(dict{"outline": JsValue.toUnknown("none")}))
          : Style.False,
      ])}
    >
      <SubtleHover hover />
      <ProfileCardUi.UserAvatar avatar size=42. kind=avatarKind />
      <NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.mlMd,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
          Style.Object(dict{"height": JsValue.toUnknown(40.)}),
        ])}
      >
        <RescriptUi.Text
          style={Style.Array([
            Style.Object(theme.atoms.text_contrast_medium),
            RescriptUi.textMd,
            Style.Object(dict{"includeFontPadding": JsValue.toUnknown(false)}),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`What's up?`)}
        </RescriptUi.Text>
        {mediaActions}
      </NativeView>
    </NativePressable.HoverDynamicAction>
  | _ => React.null
  }
})

let make = \"ComposerPrompt"
