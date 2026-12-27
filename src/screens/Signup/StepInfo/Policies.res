module Style = NativeStyle

let validWebLink = url =>
  url->Option.filter(url => String.startsWith(url, "http://") || String.startsWith(url, "https://"))

type props = {serviceDescription: SignupInfoUi.serviceDescription}

@react.componentWithProps
let make = ({serviceDescription}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  if !JsValue.isTruthy(serviceDescription) {
    <NativeView />
  } else {
    let tos = serviceDescription.links->Option.flatMap(links => links.termsOfService)->validWebLink
    let pp = serviceDescription.links->Option.flatMap(links => links.privacyPolicy)->validWebLink
    let body = switch (tos, pp) {
    | (None, None) => React.null
    | (Some(tos), Some(pp)) =>
      Lingui.transWithComponents(
        Lingui.msgTag`By creating an account you agree to the <0>Terms of Service</0> and <1>Privacy Policy</1>.`,
        dict{
          "0": <SignupInfoUi.LinkSlot
            key="tos" label={translate(Lingui.msgTag`Read the Bluesky Terms of Service`)} to=tos
          />,
          "1": <SignupInfoUi.LinkSlot
            key="pp" label={translate(Lingui.msgTag`Read the Bluesky Privacy Policy`)} to=pp
          />,
        },
      )
    | (Some(tos), None) =>
      Lingui.transWithComponents(
        Lingui.msgTag`By creating an account you agree to the <0>Terms of Service</0>.`,
        dict{
          "0": <SignupInfoUi.LinkSlot
            key="tos" label={translate(Lingui.msgTag`Read the Bluesky Terms of Service`)} to=tos
          />,
        },
      )
    | (None, Some(pp)) =>
      Lingui.transWithComponents(
        Lingui.msgTag`By creating an account you agree to the <0>Privacy Policy</0>.`,
        dict{
          "0": <SignupInfoUi.LinkSlot
            key="pp" label={translate(Lingui.msgTag`Read the Bluesky Privacy Policy`)} to=pp
          />,
        },
      )
    }
    switch (tos, pp) {
    | (None, None) =>
      <NativeView style={Style.Array([RescriptUi.gapSm])}>
        <SignupInfoUi.Admonition kind=#info>
          {Lingui.trans(
            Lingui.msgTag`This service has not provided terms of service or a privacy policy.`,
          )}
        </SignupInfoUi.Admonition>
      </NativeView>
    | _ =>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {body}
      </RescriptUi.Text>
    }
  }
}

let \"Policies" = make
