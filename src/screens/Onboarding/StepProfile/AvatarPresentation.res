module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module Title = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingTitleText"
}

module Button = {
  type props<'result> = {
    testID?: string,
    color: [#primary | #primary_subtle],
    size: [#large],
    label: string,
    onPress: unit => 'result,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

@get external openCreatorCallback: BadgeUi.dialogControl => unit => unknown = "open"

type props = {
  value: OnboardingAvatarUi.context,
  theme: RescriptUi.theme,
  gtMobile: bool,
  error: string,
  onContinue: unit => promise<unit>,
  openLibrary: unit => promise<unit>,
  creatorControl: BadgeUi.dialogControl,
  onSecondaryPress: unit => unit,
  onDoneCreating: unit => unit,
  canvasRef: React.ref<Null.t<PlaceholderCanvas.canvasRef>>,
}

@get external openLibraryCallback: props => unit => unknown = "openLibrary"

let make = React.component((props: props) => {
  let {
    value,
    theme: t,
    gtMobile,
    error,
    onContinue,
    creatorControl,
    onSecondaryPress,
    onDoneCreating,
    canvasRef,
  } = props
  let {avatar, setAvatar} = value
  let {translate: l} = Lingui.useLingui()
  React.jsxs(
    React.Context.provider(OnboardingAvatarUi.avatarContext),
    {
      value,
      children: React.array([
        <Bindings.NativeView style={Style.Array([RescriptUi.alignStart])}>
          <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
            <OnboardingContactsUi.Position />
            <Title>{Lingui.trans(Lingui.msg({message: "Give your profile a face"}))}</Title>
            <OnboardingContactsUi.Description>
              {Lingui.trans(
                Lingui.msg({
                  message: "Help people know you're not a bot by uploading a picture or creating an avatar.",
                }),
              )}
            </OnboardingContactsUi.Description>
          </Bindings.NativeView>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.wFull,
              RescriptUi.alignCenter,
              Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(gtMobile ? 80 : 60)}),
            ])}
          >
            <AvatarCircle
              openLibrary={openLibraryCallback(props)}
              openCreator={openCreatorCallback(creatorControl)}
            />
            {error != ""
              ? <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.flexRow,
                    RescriptUi.gapSm,
                    RescriptUi.alignCenter,
                    RescriptUi.mtXl,
                    RescriptUi.pyMd,
                    RescriptUi.pxLg,
                    RescriptUi.border,
                    RescriptUi.roundedMd,
                    Style.Object(t.atoms.bg_contrast_25),
                    Style.Object(t.atoms.border_contrast_low),
                  ])}
                >
                  {React.jsx(
                    SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
                    dict{"size": Bindings.JsValue.toUnknown("sm")},
                  )}
                  <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug])}>
                    {React.string(error)}
                  </RescriptUi.Text>
                </Bindings.NativeView>
              : React.string(error)}
          </Bindings.NativeView>
          <OnboardingContactsUi.Controls>
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.gapMd,
                gtMobile ? RescriptUi.flexRowReverse : Style.False,
              ])}
            >
              <Button
                testID="onboardingContinue"
                color=#primary
                size=#large
                label={l(Lingui.msgTag`Continue to next step`)}
                onPress=onContinue
              >
                <BadgeUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Continue"}))}
                </BadgeUi.ButtonText>
              </Button>
              <Button
                testID="onboardingAvatarCreator"
                color=#primary_subtle
                size=#large
                label={l(Lingui.msgTag`Open avatar creator`)}
                onPress=onSecondaryPress
              >
                <BadgeUi.ButtonText>
                  {avatar.useCreatedAvatar
                    ? Lingui.trans(Lingui.msg({message: "Upload a photo instead"}))
                    : Lingui.trans(Lingui.msg({message: "Create an avatar instead"}))}
                </BadgeUi.ButtonText>
              </Button>
            </Bindings.NativeView>
          </OnboardingContactsUi.Controls>
        </Bindings.NativeView>,
        <BadgeUi.DialogOuter control=creatorControl nativeOptions={{preventExpansion: true}}>
          <ModerationDialogUi.Handle />
          <BadgeUi.DialogScrollableInner
            label={l(Lingui.msgTag`Avatar creator`)}
            style={Style.Array([
              Style.Object(
                dict{
                  "width": Bindings.JsValue.toUnknown("auto"),
                  "maxWidth": Bindings.JsValue.toUnknown(410),
                  "marginHorizontal": Bindings.JsValue.toUnknown("auto"),
                },
              ),
            ])}
          >
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.alignCenter,
                Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(20)}),
              ])}
            >
              <AvatarCreatorCircle avatar />
            </Bindings.NativeView>
            <Bindings.NativeView style={Style.Array([RescriptUi.pt3xl, RescriptUi.gapLg])}>
              <AvatarCreatorItems kind=#emojis avatar setAvatar />
              <AvatarCreatorItems kind=#colors avatar setAvatar />
            </Bindings.NativeView>
            <Bindings.NativeView style={Style.Array([RescriptUi.pt4xl])}>
              <Button
                color=#primary size=#large label={l(Lingui.msgTag`Done`)} onPress=onDoneCreating
              >
                <BadgeUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Done"}))}
                </BadgeUi.ButtonText>
              </Button>
            </Bindings.NativeView>
          </BadgeUi.DialogScrollableInner>
        </BadgeUi.DialogOuter>,
        <PlaceholderCanvas ref=canvasRef />,
      ]),
    },
  )
})

let \"AvatarPresentation" = make
