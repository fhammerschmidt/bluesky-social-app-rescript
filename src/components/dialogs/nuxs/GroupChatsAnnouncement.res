module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let enabled = NuxUtils.createIsEnabledCheck((props: NuxDialogUi.enabledProps) =>
  !NuxDialogUi.isE2e &&
  NuxUtils.isExistingUserAsOf("2026-06-11T00:00:00.000Z", props.currentProfile.createdAt)
)

let getHero = theme =>
  switch theme {
  | "light" =>
    Some(
      Bindings.ExpoImage.requireAsset(
        "../../../../assets/images/groupchats_announcement_light.webp",
      ),
    )
  | "dark" =>
    Some(
      Bindings.ExpoImage.requireAsset(
        "../../../../assets/images/groupchats_announcement_dark.webp",
      ),
    )
  | "dim" =>
    Some(
      Bindings.ExpoImage.requireAsset("../../../../assets/images/groupchats_announcement_dim.webp"),
    )
  | _ => None
  }

module Feature = {
  type props = {
    icon: TEMPLATE.icon,
    titleText: React.element,
    descriptionText: React.element,
    style?: Style.t,
  }

  let make = React.component(({icon, titleText, descriptionText, ?style}: props) => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.gapMd,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {React.jsx(
        icon,
        dict{
          "size": Bindings.JsValue.toUnknown("md"),
          "style": Bindings.JsValue.toUnknown(Style.Array([Style.Object(t.atoms.text)])),
        },
      )}
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
          {titleText}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
        >
          {descriptionText}
        </RescriptUi.Text>
      </Bindings.NativeView>
    </Bindings.NativeView>
  })
}

let \"GroupChatsAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  let {bottom} = Bindings.NativeSafeArea.useInsets()
  // The measured footer pads the absolutely positioned bottom content.
  let (footerHeight, setFooterHeight) = Bindings.ReactState.useFloatState(
    NuxDialogUi.platformHeight({native: 124. +. bottom, web: 128., default_: 0.}),
  )
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  let onPressStartGroupChat = React.useCallback2(() => {
    BadgeUi.closeThen(
      control,
      () =>
        navigation->Bindings.ReactNavigation.dispatch(
          NuxDialogUi.groupChatAction({pushToNewGroupChat: true}),
        ),
    )
  }, (control, navigation))
  <NuxDialogUi.FullHeightOuter control onClose nativeOptions={{fullHeight: true}}>
    <NuxDialogUi.Handle />
    <NuxDialogUi.WithFooter
      showsVerticalScrollIndicator=false
      label={l(Lingui.msgTag`Introducing group chats`)}
      style={Style.Array([
        RescriptUi.native(RescriptUi.hFull),
        RescriptUi.web(
          Style.Array([
            Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(440.)}),
            RescriptUi.overflowHidden,
            Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(32.)}),
          ]),
        ),
      ])}
      contentContainerStyle={Style.Array([
        RescriptUi.native(RescriptUi.p0),
        RescriptUi.web(RescriptUi.pMd),
        Style.Object(dict{"paddingBottom": Bindings.JsValue.toUnknown(footerHeight)}),
      ])}
      footer={<NuxDialogUi.Footer
        onLayout={evt => setFooterHeight(evt.nativeEvent.layout.height)} border=false
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.gapMd,
            RescriptUi.native(RescriptUi.pxLg),
            RescriptUi.web(Style.Array([RescriptUi.pxLg, RescriptUi.pb2xl, RescriptUi.ptXl])),
          ])}
        >
          <NuxDialogUi.Button
            label={l(Lingui.msgTag`Got it`)}
            size=#large
            color=#primary
            onPress={() => BadgeUi.close(control)}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Got it"}))}</BadgeUi.ButtonText>
          </NuxDialogUi.Button>
          <NuxDialogUi.Button
            label={l(Lingui.msgTag`Start a group chat`)}
            size=#large
            color=#secondary
            onPress=onPressStartGroupChat
          >
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msg({message: "Start a group chat"}))}
            </BadgeUi.ButtonText>
          </NuxDialogUi.Button>
        </Bindings.NativeView>
      </NuxDialogUi.Footer>}
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.platform({
            web: Style.Array([RescriptUi.ptXl, RescriptUi.px4xl]),
            native: Style.Array([RescriptUi.ptXl, RescriptUi.pbMd, RescriptUi.pxSm]),
          }),
        ])}
      >
        <Bindings.ExpoImage.AccessibleOptionalAsset
          accessibilityIgnoresInvertColors=true
          source={getHero(RescriptUi.themeName(t))}
          style={Style.Array([
            RescriptUi.wFull,
            Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(343. /. 230.)}),
          ])}
          alt={l(
            Lingui.msg({
              message: `Four message bubbles representing a group chat. First message: "Did you hear the news? Bluesky has group chats now!" Second message: "omg, no way" Third message: "Wow, 50 people in one chat!" Fourth message: "You can send invite links too!"`,
              comment: "This is alt text for a marketing image which transcribes English text that appears in the image",
            }),
          )}
          useAppleWebpCodec=true
        />
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([RescriptUi.pxXl, RescriptUi.pt2xl, RescriptUi.gap2xl])}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapSm])}>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapXs,
              Style.Object(dict{"left": Bindings.JsValue.toUnknown(-6.)}),
            ])}
          >
            {React.jsx(
              SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded",
              dict{
                "fill": Bindings.JsValue.toUnknown(t.palette.primary_500),
                "size": Bindings.JsValue.toUnknown("sm"),
              },
            )}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontMedium,
                Style.Object(dict{"color": Bindings.JsValue.toUnknown(t.palette.primary_500)}),
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "New", context: "nux-description"}))}
            </RescriptUi.Text>
          </Bindings.NativeView>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textCenter,
              RescriptUi.fontBold,
              RescriptUi.leadingTight,
              Style.Object(
                dict{"fontSize": Bindings.JsValue.toUnknown(NuxDialogUi.isWeb ? 32. : 36.)},
              ),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Group Chats"}))}
          </RescriptUi.Text>
          <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.textCenter])}>
            {Lingui.trans(Lingui.msg({message: "Take the conversation private."}))}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <Bindings.NativeView
          style={Style.Array([RescriptUi.gapXl, RescriptUi.ptSm, RescriptUi.pbMd])}
        >
          <Feature
            icon=SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
            titleText={Lingui.trans(Lingui.msg({message: "Add people with a link"}))}
            descriptionText={Lingui.trans(
              Lingui.msg({message: "Post it to Bluesky or share anywhere."}),
            )}
          />
          <Feature
            icon=SvgIconGroup.\"Group3_Stroke2_Corner0_Rounded"
            titleText={Lingui.trans(Lingui.msg({message: "Up to 50 people"}))}
            descriptionText={Lingui.trans(
              Lingui.msg({message: "Bring up to 50 friends together in one chat."}),
            )}
          />
          <Feature
            icon=SvgIconShield.\"Shield_Stroke2_Corner0_Rounded"
            titleText={Lingui.trans(Lingui.msg({message: "You’re in control"}))}
            descriptionText={Lingui.trans(
              Lingui.msg({message: "Mute, leave, or remove people anytime. It’s your chat."}),
            )}
          />
        </Bindings.NativeView>
      </Bindings.NativeView>
    </NuxDialogUi.WithFooter>
  </NuxDialogUi.FullHeightOuter>
})

let make = \"GroupChatsAnnouncement"
