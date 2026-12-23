module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module V = VerificationUi
module View = Bindings.NativeView

type imageSource

@module("../../../assets/images/initial_verification_announcement_1.png")
external announcementImage: imageSource = "default"

module Image = {
  type props = {
    accessibilityIgnoresInvertColors: bool,
    source: imageSource,
    style: Style.t,
    alt: string,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module RNText = {
  type props = {children?: React.element}
  @module("react-native") external make: React.component<props> = "Text"
}

let \"Inner" = React.component((props: V.props) => {
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let translate = Lingui.useLingui().translate
  let {gtMobile} = V.useBreakpoints()
  let isSelf = BadgeUi.useIsSelf(props.profile)
  let userName = GetUserDisplayName.getUserDisplayName(props.profile)
  let label = isSelf
    ? translate(Lingui.msg({message: "You are a trusted verifier"}))
    : translate(Lingui.msgTag`${Lingui.Text(userName)} is a trusted verifier`)
  <BadgeUi.DialogScrollableInner label style={V.scrollStyle(gtMobile)}>
    <View style={Style.Array([Ui.gapLg])}>
      <View
        style={Style.Array([
          Ui.wFull,
          Ui.roundedMd,
          Ui.overflowHidden,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(dict{"minHeight": JsValue.toUnknown(100.0)}),
        ])}
      >
        <Image
          accessibilityIgnoresInvertColors=true
          source=announcementImage
          style={Style.Array([
            Style.Object(dict{"aspectRatio": JsValue.toUnknown(353.0 /. 160.0)}),
          ])}
          alt={translate(
            Lingui.msg({
              message: "An illustration showing that Bluesky selects trusted verifiers, and trusted verifiers in turn verify individual user accounts.",
            }),
          )}
          useAppleWebpCodec=true
        />
      </View>
      <View style={Style.Array([Ui.gapSm])}>
        <Ui.Text style={V.titleStyle()}>{React.string(label)}</Ui.Text>
        <Ui.Text style={V.bodyStyle()}>
          {Lingui.transWithComponents(
            Lingui.msg({
              message: "Accounts with a scalloped blue check mark <0><1/></0> can verify others. These trusted verifiers are selected by Bluesky.",
            }),
            dict{
              "0": <RNText />,
              "1": React.jsx(
                SvgIconVerifierCheck.\"VerifierCheck",
                dict{"width": JsValue.toUnknown(14.0)},
              ),
            },
          )}
        </Ui.Text>
      </View>
      <View
        style={Style.Array([
          Ui.wFull,
          Ui.gapSm,
          Ui.justifyEnd,
          gtMobile ? Style.Array([Ui.flexRow, Ui.justifyEnd]) : Style.Array([Ui.flexCol]),
        ])}
      >
        <V.Link
          overridePresentation=true
          to=V.learnMoreUrl
          label={translate(
            Lingui.msg({
              message: "Learn more about verification on Bluesky",
              context: "english-only-resource",
            }),
          )}
          size=#small
          color=#primary
          style={Style.Array([Ui.justifyCenter])}
          onPress={() =>
            ax->PostUi.metric(
              "verification:learn-more",
              dict{"location": JsValue.toUnknown("verifierDialog")},
            )}
        >
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
          </BadgeUi.ButtonText>
        </V.Link>
        <V.Button
          label={translate(Lingui.msg({message: "Close dialog"}))}
          size=#small
          color=#secondary
          onPress={() => props.control->BadgeUi.close}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</BadgeUi.ButtonText>
        </V.Button>
      </View>
    </View>
  </BadgeUi.DialogScrollableInner>
})

let \"VerifierDialog" = React.component((props: V.props) =>
  <BadgeUi.DialogOuter control={props.control} nativeOptions={{preventExpansion: true}}>
    {React.jsx(V.DialogHandle.make, dict{})}
    {React.jsx(\"Inner", props)}
    {React.jsx(V.DialogClose.make, dict{})}
  </BadgeUi.DialogOuter>
)

let make = \"VerifierDialog"
let useDialogControl = BadgeUi.useDialogControl
