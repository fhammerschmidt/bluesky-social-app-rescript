module Style = NativeStyle

type props = {onPressCompose: unit => unit, style?: Style.t}
@get external rawStyle: props => Style.t = "style"

let useAvatarNode =
  @directive("'use no memo'") profile => {
    let avatar = switch profile {
    | Nullable.Value(profile) => ProfileModeration.avatar(profile)
    | _ => Nullable.undefined
    }
    let kind = switch profile {
    | Nullable.Value(profile) => PostUi.avatarKind(profile)
    | _ => #user
    }
    React.useMemo2(() => <ThreadComposeUi.Avatar size=24.0 avatar kind />, (avatar, kind))
  }

let \"ThreadComposePrompt" = React.component((props: props) => {
  let onPressCompose = props.onPressCompose
  let style = rawStyle(props)
  let {currentAccount} = PostPresentationUi.useSession()
  let profile = ThreadComposeUi.profileData(
    ThreadComposeUi.useProfileQuery({
      did: currentAccount->Nullable.toOption->Option.map(account => account.did),
    }),
  )
  let {translate} = Lingui.useLingui()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let theme = RescriptUi.useTheme()
  let haptics = ThreadComposeUi.useHaptics()
  let {
    state: hovered,
    onIn: onHoverIn,
    onOut: onHoverOut,
  } = UseInteractionState.useInteractionState()
  let {
    state: pressed,
    onIn: onPressIn,
    onOut: onPressOut,
  } = UseInteractionState.useInteractionState()
  UseHideBottomBarBorder.useHideBottomBarBorderForScreen()
  // Keep the gradient and avatar leaves stable during hover and press state updates.
  let gradient = React.useMemo3(
    () =>
      gtMobile
        ? ReactElements.falseNode
        : <ExpoLinearGradient.TupleBackground
            key={RescriptUi.themeName(theme)}
            start={(0.5, 0.0)}
            end={(0.5, 1.0)}
            colors={[
              ColorGeneration.transparentifyColor(RescriptUi.backgroundColor(theme.atoms.bg), 0.0),
              RescriptUi.backgroundColor(theme.atoms.bg),
            ]}
            locations={[0.15, 0.4]}
            style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
          />,
    (gtMobile, theme.atoms.bg, RescriptUi.themeName(theme)),
  )
  let avatarNode = useAvatarNode(profile)
  <NativeView
    style={Style.Array([
      RescriptUi.pxSm,
      gtMobile
        ? Style.Array([
            RescriptUi.pyXs,
            RescriptUi.borderT,
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(theme.atoms.bg),
          ])
        : Style.Array([RescriptUi.pb2xs]),
      style,
    ])}
  >
    {gradient}
    <ThreadComposeUi.PressableScale
      accessibilityRole=#button
      accessibilityLabel={translate(Lingui.msgTag`Compose reply`)}
      accessibilityHint={translate(Lingui.msgTag`Opens composer`)}
      onPress={() => {
        onPressCompose()
        ThreadComposeUi.tap(haptics)->ignore
      }}
      onLongPress={ThreadComposeUi.iosCallback(() => {
        onPressCompose()
        ThreadComposeUi.longPress(haptics)->ignore
      })}
      onHoverIn
      onHoverOut
      onPressIn
      onPressOut
      targetScale={gtMobile ? Nullable.make(1.0) : Nullable.undefined}
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.pSm,
        RescriptUi.gapSm,
        RescriptUi.roundedFull,
        !gtMobile || hovered || pressed ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
        gtMobile
          ? Style.False
          : RescriptUi.native(
              Style.Array([RescriptUi.border, Style.Object(theme.atoms.border_contrast_low)]),
            ),
        RescriptUi.transitionColor,
      ])}
    >
      {avatarNode}
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textMd, Style.Object(theme.atoms.text_contrast_medium)])}
      >
        {Lingui.trans(Lingui.msgTag`Write your reply`)}
      </RescriptUi.Text>
    </ThreadComposeUi.PressableScale>
  </NativeView>
})

let make = \"ThreadComposePrompt"
