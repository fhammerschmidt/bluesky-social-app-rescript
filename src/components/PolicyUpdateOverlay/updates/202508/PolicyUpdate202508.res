module Style = NativeStyle
module Ui = RescriptUi

type link = {to: Link.destination, label: string}
type props = {state: UsePolicyUpdateState.state}

@react.componentWithProps
let make = ({state}: props) => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let {screenReaderEnabled} = A11y.useA11y()
  let handleClose = React.useCallback1(_ => state.complete(), [state])
  let linkStyle = Style.Array([Ui.textMd])
  let terms = {
    to: Link.Path("https://bsky.social/about/support/tos"),
    label: translate(Lingui.msgTag`Terms of Service`),
  }
  let privacy = {
    to: Link.Path("https://bsky.social/about/support/privacy-policy"),
    label: translate(Lingui.msgTag`Privacy Policy`),
  }
  let copyright = {
    to: Link.Path("https://bsky.social/about/support/copyright"),
    label: translate(Lingui.msgTag`Copyright Policy`),
  }
  let guidelines = {
    to: Link.Path("https://bsky.social/about/support/community-guidelines"),
    label: translate(Lingui.msgTag`Community Guidelines`),
  }
  let blog = {
    to: Link.Path("https://bsky.social/about/blog/08-14-2025-updated-terms-and-policies"),
    label: translate(Lingui.msgTag`Our blog post`),
  }
  let inlineLink = ({to, label}: link) =>
    <Link.InlineText to label overridePresentation=false style=linkStyle />
  let linkButton = ({to, label}: link, children) =>
    <Link to label overridePresentation=false color=#secondary size=#small>
      <Button.Text>{children}</Button.Text>
    </Link>
  let label = if AppEnv.isAndroid {
    translate(
      Lingui.msgTag`We’re updating our Terms of Service, Privacy Policy, and Copyright Policy, effective September 15th, 2025. We're also updating our Community Guidelines, and we want your input! These new guidelines will take effect on October 15th, 2025. Learn more about these changes and how to share your thoughts with us by reading our blog post.`,
    )
  } else {
    translate(Lingui.msgTag`We're updating our policies`)
  }
  <PolicyUpdateOverlayView label>
    <NativeView style={Style.Array([Ui.alignStart, Ui.gapXl])}>
      <PolicyUpdateBadge />
      <NativeView style={Style.Array([Ui.gapSm])}>
        <Ui.Text emoji=true style={Style.Array([Ui.text2xl, Ui.fontSemiBold, Ui.leadingSnug])}>
          {Lingui.trans(Lingui.msgTag`Hey there 👋`)}
        </Ui.Text>
        {if screenReaderEnabled {
          <>
            <Ui.Text style={Style.Array([Ui.leadingSnug, Ui.textMd])}>
              {Lingui.trans(
                Lingui.msgTag`We’re updating our Terms of Service, Privacy Policy, and Copyright Policy, effective September 15th, 2025.`,
              )}
            </Ui.Text>
            <Ui.Text style={Style.Array([Ui.leadingSnug, Ui.textMd])}>
              {Lingui.trans(
                Lingui.msgTag`We're also updating our Community Guidelines, and we want your input! These new guidelines will take effect on October 15th, 2025.`,
              )}
            </Ui.Text>
            <Ui.Text style={Style.Array([Ui.leadingSnug, Ui.textMd])}>
              {Lingui.trans(
                Lingui.msgTag`Learn more about these changes and how to share your thoughts with us by reading our blog post.`,
              )}
            </Ui.Text>
            {linkButton(terms, Lingui.trans(Lingui.msgTag`Terms of Service`))}
            {linkButton(privacy, Lingui.trans(Lingui.msgTag`Privacy Policy`))}
            {linkButton(copyright, Lingui.trans(Lingui.msgTag`Copyright Policy`))}
            {linkButton(blog, Lingui.trans(Lingui.msgTag`Read our blog post`))}
          </>
        } else {
          <>
            <Ui.Text style={Style.Array([Ui.leadingSnug, Ui.textMd])}>
              {Lingui.transWithComponents(
                Lingui.msgTag`We’re updating our <0>Terms of Service</0>, <1>Privacy Policy</1>, and <2>Copyright Policy</2>, effective September 15th, 2025.`,
                dict{
                  "0": inlineLink(terms),
                  "1": inlineLink(privacy),
                  "2": inlineLink(copyright),
                },
              )}
            </Ui.Text>
            <Ui.Text style={Style.Array([Ui.leadingSnug, Ui.textMd])}>
              {Lingui.transWithComponents(
                Lingui.msgTag`We're also updating our <0>Community Guidelines</0>, and we want your input! These new guidelines will take effect on October 15th, 2025.`,
                dict{"0": inlineLink(guidelines)},
              )}
            </Ui.Text>
            <Ui.Text style={Style.Array([Ui.leadingSnug, Ui.textMd])}>
              {Lingui.transWithComponents(
                Lingui.msgTag`Learn more about these changes and how to share your thoughts with us by <0>reading our blog post.</0>`,
                dict{"0": inlineLink(blog)},
              )}
            </Ui.Text>
          </>
        }}
      </NativeView>
      <NativeView style={Style.Array([Ui.wFull, Ui.gapMd])}>
        <Button
          label={translate(Lingui.msgTag`Continue`)}
          accessibilityHint={translate(
            Lingui.msgTag`Tap to acknowledge that you understand and agree to these updates and continue using Bluesky`,
          )}
          color=#primary
          size=#large
          onPress=handleClose
        >
          <Button.Text>{Lingui.trans(Lingui.msgTag`Continue`)}</Button.Text>
        </Button>
        <Ui.Text
          style={Style.Array([
            Ui.leadingSnug,
            Ui.textSm,
            Ui.italic,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`By clicking "Continue" you acknowledge that you understand and agree to these updates.`,
          )}
        </Ui.Text>
      </NativeView>
    </NativeView>
  </PolicyUpdateOverlayView>
}
