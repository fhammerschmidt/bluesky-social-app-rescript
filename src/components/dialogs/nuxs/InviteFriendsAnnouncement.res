module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let enabled = NuxUtils.createIsEnabledCheck((_props: NuxDialogUi.enabledProps) =>
  !NuxDialogUi.isE2e && NuxDialogUi.isNative
)

type announcementProps = {inviteFriendsControl: BadgeUi.dialogControl}

module Announcement = {
  let make = React.component(({inviteFriendsControl}: announcementProps) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let nuxDialogs = NuxDialogUi.useNuxDialogContext()
    let control = BadgeUi.useDialogControl()
    NuxDialogUi.useAutoOpen(control)
    Once.useCallOnce(Some(() => PostUi.metric(ax, "invite:nux:presented", dict{})))(None)
    let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
    let onPressTryIt = React.useCallback3(() => {
      PostUi.metric(ax, "invite:nux:tryItPressed", dict{})
      BadgeUi.closeThen(
        control,
        () => {
          Bindings.NativeView.requestAnimationFrame(
            () => {
              PostUi.metric(
                ax,
                "invite:dialog:open",
                dict{"logContext": Bindings.JsValue.toUnknown("NuxAnnouncement")},
              )
              BadgeUi.openDialog(inviteFriendsControl)
            },
          )->ignore
        },
      )
    }, (ax, control, inviteFriendsControl))
    <NuxDialogUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
      <NuxDialogUi.Handle fill={RescriptUi.primary400(t.palette)} />
      <NuxDialogUi.ScrollableInner
        label={l(Lingui.msgTag`Invite your friends`)}
        style={NuxDialogUi.headerMaxWidth()}
        contentContainerStyle={NuxDialogUi.noPadding()}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.relative,
            RescriptUi.overflowHidden,
            NuxDialogUi.headerRounded(),
          ])}
        >
          <Bindings.ExpoImage.AccessibleAsset
            accessibilityIgnoresInvertColors=true
            source={Bindings.ExpoImage.requireAsset(
              "../../../../assets/images/invite_friends_announcement_nux.webp",
            )}
            style={Style.Array([
              RescriptUi.wFull,
              Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(754. /. 440.)}),
            ])}
            alt={l(
              Lingui.msgTag`An illustration of the Bluesky app with a paper airplane flying out of it, representing inviting friends`,
            )}
          />
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.alignCenter,
              Style.Object(
                dict{
                  "top": Bindings.JsValue.toUnknown(0.),
                  "left": Bindings.JsValue.toUnknown(0.),
                  "right": Bindings.JsValue.toUnknown(0.),
                  "paddingTop": Bindings.JsValue.toUnknown(NuxDialogUi.isWeb ? 24. : 20.),
                },
              ),
            ])}
          >
            <Bindings.NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
            >
              {React.jsx(
                SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded",
                dict{
                  "fill": Bindings.JsValue.toUnknown(NuxDialogUi.lightPrimary800),
                  "size": Bindings.JsValue.toUnknown("sm"),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.fontSemiBold,
                  Style.Object(
                    dict{"color": Bindings.JsValue.toUnknown(NuxDialogUi.lightPrimary800)},
                  ),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "New Feature"}))}
              </RescriptUi.Text>
            </Bindings.NativeView>
          </Bindings.NativeView>
        </Bindings.NativeView>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.pxXl,
            RescriptUi.ptXl,
            RescriptUi.gap2xl,
            RescriptUi.pbSm,
          ])}
        >
          <Bindings.NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.alignCenter])}>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.text3xl,
                RescriptUi.leadingTight,
                RescriptUi.fontBold,
                RescriptUi.textCenter,
                NuxDialogUi.titleWidth(),
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Invite your friends"}))}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.leadingSnug,
                RescriptUi.textCenter,
                Style.Object(t.atoms.text_contrast_medium),
                NuxDialogUi.descriptionWidth(),
              ])}
            >
              {Lingui.trans(
                Lingui.msg({
                  message: "You can now invite friends with a link or QR code. Share the link anywhere, or let them scan the code to join you on Bluesky.",
                }),
              )}
            </RescriptUi.Text>
          </Bindings.NativeView>
          {!NuxDialogUi.isWeb
            ? <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.gapSm])}>
                <NuxDialogUi.Button
                  label={l(Lingui.msgTag`Try it`)}
                  size=#large
                  color=#primary
                  onPress=onPressTryIt
                  style={Style.Array([RescriptUi.wFull])}
                >
                  <BadgeUi.ButtonText>
                    {Lingui.trans(Lingui.msg({message: "Try it"}))}
                  </BadgeUi.ButtonText>
                </NuxDialogUi.Button>
                <NuxDialogUi.Button
                  label={l(Lingui.msgTag`Cancel`)}
                  size=#large
                  color=#secondary
                  onPress={() => BadgeUi.close(control)}
                  style={Style.Array([RescriptUi.wFull])}
                >
                  <BadgeUi.ButtonText>
                    {Lingui.trans(Lingui.msg({message: "Cancel"}))}
                  </BadgeUi.ButtonText>
                </NuxDialogUi.Button>
              </Bindings.NativeView>
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
        <NuxDialogUi.Close />
      </NuxDialogUi.ScrollableInner>
    </NuxDialogUi.Outer>
  })
}

let \"InviteFriendsAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {activeNux} = NuxDialogUi.useNuxDialogContext()
  // Keep this control mounted throughout the announcement-to-dialog handoff.
  let inviteFriendsControl = BadgeUi.useDialogControl()
  <>
    {activeNux === Some(NuxDialogUi.inviteNux)
      ? <Announcement inviteFriendsControl />
      : Bindings.ReactElements.falseNode}
    <NuxDialogUi.InviteFriendsDialog control=inviteFriendsControl />
  </>
})

let make = \"InviteFriendsAnnouncement"
