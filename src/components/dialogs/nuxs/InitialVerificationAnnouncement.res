module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let \"InitialVerificationAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {gtMobile} = VerificationUi.useBreakpoints()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  let illustrationStyle = Style.Array([
    RescriptUi.wFull,
    RescriptUi.roundedMd,
    RescriptUi.overflowHidden,
    Style.Object(t.atoms.bg_contrast_25),
    Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(100.)}),
  ])
  <NuxDialogUi.PlainOuter control onClose>
    <NuxDialogUi.Handle />
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`Announcing verification on Bluesky`)}
      style={VerificationUi.scrollStyle(gtMobile)}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.alignStart, RescriptUi.gapXl])}>
        <Bindings.NativeView style={NuxDialogUi.featureBadge(RescriptUi.primary25(t.palette))}>
          {React.jsx(
            SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded",
            dict{
              "fill": Bindings.JsValue.toUnknown(RescriptUi.primary700(t.palette)),
              "size": Bindings.JsValue.toUnknown("sm"),
            },
          )}
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontSemiBold,
              Style.Object(
                dict{"color": Bindings.JsValue.toUnknown(RescriptUi.primary700(t.palette))},
              ),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "New Feature"}))}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <Bindings.NativeView style=illustrationStyle>
          <Bindings.ExpoImage.AccessibleAsset
            accessibilityIgnoresInvertColors=true
            source={Bindings.ExpoImage.requireAsset(
              "../../../../assets/images/initial_verification_announcement_1.png",
            )}
            style={Style.Array([
              Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(353. /. 160.)}),
            ])}
            alt={l(
              Lingui.msgTag`An illustration showing that Bluesky selects trusted verifiers, and trusted verifiers in turn verify individual user accounts.`,
            )}
            useAppleWebpCodec=true
          />
        </Bindings.NativeView>
        <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.text2xl,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "A new form of verification"}))}
          </RescriptUi.Text>
          <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug, RescriptUi.textMd])}>
            {Lingui.trans(
              Lingui.msg({
                message: "We’re introducing a new layer of verification on Bluesky — an easy-to-see checkmark.",
              }),
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <Bindings.NativeView style=illustrationStyle>
          <Bindings.ExpoImage.AccessibleAsset
            accessibilityIgnoresInvertColors=true
            source={Bindings.ExpoImage.requireAsset(
              "../../../../assets/images/initial_verification_announcement_2.png",
            )}
            style={Style.Array([
              Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(353. /. 196.)}),
            ])}
            alt={l(
              Lingui.msgTag`An mockup of a iPhone showing the Bluesky app open to the profile of a verified user with a blue checkmark next to their display name.`,
            )}
            useAppleWebpCodec=true
          />
        </Bindings.NativeView>
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          <Bindings.NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
          >
            {React.jsx(
              SvgIconVerifierCheck.\"VerifierCheck",
              dict{"width": Bindings.JsValue.toUnknown(14.)},
            )}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textLg,
                RescriptUi.fontSemiBold,
                RescriptUi.leadingSnug,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Who can verify?"}))}
            </RescriptUi.Text>
          </Bindings.NativeView>
          <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug, RescriptUi.textMd])}>
              {Lingui.trans(
                Lingui.msg({
                  message: "Bluesky will proactively verify notable and authentic accounts.",
                }),
              )}
            </RescriptUi.Text>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug, RescriptUi.textMd])}>
              {Lingui.transWithComponents(
                Lingui.msg({
                  message: "Trust emerges from relationships, communities, and shared context, so we’re also enabling <0>trusted verifiers</0>: organizations that can directly issue verification.",
                }),
                dict{"0": <RescriptUi.Span style={Style.Array([RescriptUi.fontSemiBold])} />},
              )}
            </RescriptUi.Text>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug, RescriptUi.textMd])}>
              {Lingui.trans(
                Lingui.msg({
                  message: "When you tap on a check, you’ll see which organizations have granted verification.",
                }),
              )}
            </RescriptUi.Text>
          </Bindings.NativeView>
        </Bindings.NativeView>
        <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.gapMd])}>
          <VerificationUi.Link
            overridePresentation=true
            to=VerificationUi.learnMoreUrl
            label={l(Lingui.msgTag`Read blog post`)}
            size=#small
            variant=#solid
            color=#primary
            style={Style.Array([RescriptUi.justifyCenter, RescriptUi.wFull])}
            onPress={() =>
              PostUi.metric(
                ax,
                "verification:learn-more",
                dict{"location": Bindings.JsValue.toUnknown("initialAnnouncementeNux")},
              )}
          >
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msg({message: "Read blog post"}))}
            </BadgeUi.ButtonText>
          </VerificationUi.Link>
          {NuxDialogUi.isNative
            ? <NuxDialogUi.SolidButton
                label={l(Lingui.msgTag`Close`)}
                size=#small
                variant=#solid
                color=#secondary
                style={Style.Array([RescriptUi.justifyCenter, RescriptUi.wFull])}
                onPress={() => BadgeUi.close(control)}
              >
                <BadgeUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Close"}))}
                </BadgeUi.ButtonText>
              </NuxDialogUi.SolidButton>
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
      </Bindings.NativeView>
      <NuxDialogUi.Close />
    </BadgeUi.DialogScrollableInner>
  </NuxDialogUi.PlainOuter>
})
