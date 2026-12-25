module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Navigation = Bindings.ReactNavigation

type props = {
  testID?: string,
  screenDescription: string,
  modui: Bindings.ProfileModeration.ui,
  style?: Style.t,
  containerStyle?: Style.t,
  children?: React.element,
}

@get external rawStyle: props => Style.t = "style"
@get external rawContainerStyle: props => Style.t = "containerStyle"
@get external rawChildren: props => React.element = "children"
type media = {isMobile: bool}

@module("#/lib/hooks/useWebMediaQueries")
external useWebMediaQueries: unit => media = "useWebMediaQueries"

@module("#/lib/routes/navigation")
external getHomeNavigationAction: (Navigation.state, [#navigate]) => Navigation.action =
  "getHomeNavigationAction"

let \"ScreenHider" = React.component((props: props) => {
  let {screenDescription, modui} = props
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let (override, setOverride) = BadgeUi.useBoolState(false)
  let navigation = Navigation.useNavigation()
  let {isMobile} = useWebMediaQueries()
  let control = ModerationDetailsDialog.useModerationDetailsDialogControl()
  let blur = Moderation.firstBlur(modui)
  let desc = UseModerationCauseDescription.useModerationCauseDescription(Nullable.fromOption(blur))
  if !JsValue.isTruthy(blur) || override {
    <Bindings.NativeView.TestChildrenView testID=props.testID style={rawStyle(props)}>
      {rawChildren(props)}
    </Bindings.NativeView.TestChildrenView>
  } else {
    let isNoPwi = Moderation.hasNoPwi(modui)
    <Lists.CenteredView
      style={Style.Array([
        RescriptUi.flex1,
        Style.Object(
          dict{"paddingTop": JsValue.toUnknown(100), "paddingBottom": JsValue.toUnknown(150)},
        ),
        Style.Object(t.atoms.bg),
        rawContainerStyle(props),
      ])}
      sideBorders=true
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.mbMd])}>
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(RescriptUi.bgContrast975(t.atoms)),
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            Style.Object(
              dict{
                "borderRadius": JsValue.toUnknown(25),
                "width": JsValue.toUnknown(50),
                "height": JsValue.toUnknown(50),
              },
            ),
          ])}
        >
          {React.jsx(
            desc.icon,
            dict{
              "width": JsValue.toUnknown(24),
              "fill": JsValue.toUnknown(RescriptUi.backgroundColor(t.atoms.bg)),
            },
          )}
        </Bindings.NativeView>
      </Bindings.NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.text4xl,
          RescriptUi.fontSemiBold,
          RescriptUi.textCenter,
          RescriptUi.mbMd,
          Style.Object(t.atoms.text),
        ])}
      >
        {isNoPwi
          ? Lingui.trans(Lingui.msgTag`Sign-in Required`)
          : Lingui.trans(Lingui.msgTag`Content Warning`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textLg,
          RescriptUi.mbMd,
          RescriptUi.pxLg,
          RescriptUi.textCenter,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
      >
        {isNoPwi
          ? Lingui.trans(
              Lingui.msgTag`This account has requested that users sign in to view their profile.`,
            )
          : <>
              {Lingui.trans(
                Lingui.msgTag`This ${Lingui.Text(screenDescription)} has been flagged:`,
              )}
              {React.string(" ")}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textLg,
                  RescriptUi.fontSemiBold,
                  RescriptUi.leadingSnug,
                  Style.Object(t.atoms.text),
                  RescriptUi.mlXs,
                ])}
              >
                {React.string(desc.name)}
                {React.string(". ")}
              </RescriptUi.Text>
              <Bindings.NativeControls.TouchableWithoutFeedback
                onPress={() => BadgeUi.openDialog(control)}
                accessibilityRole=#button
                accessibilityLabel={l(Lingui.msgTag`Learn more about this warning`)}
                accessibilityHint=""
              >
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textLg,
                    RescriptUi.leadingSnug,
                    Style.Object(t.atoms.text_link),
                    RescriptUi.web(Style.Object(dict{"cursor": JsValue.toUnknown("pointer")})),
                  ])}
                >
                  {Lingui.trans(Lingui.msgTag`Learn More`)}
                </RescriptUi.Text>
              </Bindings.NativeControls.TouchableWithoutFeedback>
              <ModerationDetailsDialog control modcause=?blur />
            </>}
        {React.string(" ")}
      </RescriptUi.Text>
      {isMobile ? <Bindings.NativeView style=RescriptUi.flex1 /> : Bindings.ReactElements.falseNode}
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.justifyCenter,
          ModerationDialogUi.myMd,
          RescriptUi.gapMd,
        ])}
      >
        <ModerationDialogUi.Button
          variant=#solid
          color=#primary
          size=#large
          style={Style.Array([RescriptUi.roundedFull])}
          label={l(Lingui.msgTag`Go back`)}
          onPress={() =>
            if Navigation.canGoBack(navigation) {
              Navigation.goBack(navigation)
            } else {
              Navigation.dispatch(
                navigation,
                getHomeNavigationAction(Navigation.getState(navigation), #navigate),
              )
            }}
        >
          <ModerationDialogUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Go back`)}
          </ModerationDialogUi.ButtonText>
        </ModerationDialogUi.Button>
        {!Bindings.ProfileModeration.noOverride(modui)
          ? <ModerationDialogUi.Button
              variant=#solid
              color=#secondary
              size=#large
              style={Style.Array([RescriptUi.roundedFull])}
              label={l(Lingui.msgTag`Show anyway`)}
              onPress={() => setOverride(BadgeUi.Update(value => !value))}
            >
              <ModerationDialogUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Show anyway`)}
              </ModerationDialogUi.ButtonText>
            </ModerationDialogUi.Button>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    </Lists.CenteredView>
  }
})

let make = \"ScreenHider"
