module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module ShareUi = StarterPackShareUi
module View = Bindings.NativeView

type props = {
  starterPack: StarterPackQueryContext.pack,
  link?: string,
  imageLoaded?: bool,
  qrDialogControl: BadgeUi.dialogControl,
  control: BadgeUi.dialogControl,
}

let \"ShareDialogInner" = React.component((
  {starterPack, ?link, ?imageLoaded, qrDialogControl, control}: props,
) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let t = Ui.useTheme()
  let {gtMobile} = Ui.useBreakpoints()
  let imageUrl = StarterPackCardUi.getStarterPackOgCard(starterPack)
  let onShareLink = () =>
    switch link {
    | Some(link) if Bindings.JsValue.isTruthy(link) =>
      ax->PostUi.metric(
        "starterPack:share",
        dict{
          "starterPack": Bindings.JsValue.toUnknown(
            RescriptAtproto.StarterPackView.uri(starterPack),
          ),
          "shareType": Bindings.JsValue.toUnknown("link"),
        },
      )
      BadgeUi.closeThen(control, () => InviteLinkUi.shareUrl(link)->ignore)
    | _ => ()
    }
  let saveImageToAlbum = SaveImage.useSaveImageToMediaLibrary()
  let onSave = async () => {
    let _ = await saveImageToAlbum(imageUrl)
  }
  let web = ProfileFollowListUi.isWeb
  <ShareUi.ScrollableInner label={l(Lingui.msgTag`Share link dialog`)}>
    {!Bindings.JsValue.isTruthy(imageLoaded) || !Bindings.JsValue.isTruthy(link)
      ? <View
          style={Style.Array([
            Ui.alignCenter,
            Ui.justifyCenter,
            Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(350)}),
          ])}
        >
          <AddMembersFlowUi.Loader size=#xl />
        </View>
      : <View style={Style.Array([!gtMobile ? Ui.gapLg : Style.False])}>
          <View style={Style.Array([Ui.gapSm, gtMobile ? Ui.pbLg : Style.False])}>
            <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.text2xl])}>
              {Lingui.trans(Lingui.msgTag`Invite people to this Starter Pack!`)}
            </Ui.Text>
            <Ui.Text style={Style.Array([Ui.textMd, Style.Object(t.atoms.text_contrast_medium)])}>
              {Lingui.trans(
                Lingui.msgTag`Share this Starter Pack and help people join your community on Bluesky.`,
              )}
            </Ui.Text>
          </View>
          <Bindings.ExpoImage.Uri
            source={{uri: imageUrl}}
            style={Style.Array([
              Ui.roundedSm,
              Ui.aspectCard,
              Style.Object(
                dict{
                  "transform": Bindings.JsValue.toUnknown([{"scale": gtMobile ? 0.85 : 1.}]),
                  "marginTop": Bindings.JsValue.toUnknown(gtMobile ? -20 : 0),
                },
              ),
            ])}
            accessibilityIgnoresInvertColors=true
          />
          <View
            style={Style.Array([
              Ui.gapMd,
              gtMobile
                ? Style.Array([Ui.gapSm, Ui.justifyCenter, Ui.flexRow, Ui.flexWrap])
                : Style.False,
            ])}
          >
            <ShareUi.Button
              label={web ? l(Lingui.msgTag`Copy link`) : l(Lingui.msgTag`Share link`)}
              color=#primary_subtle
              size=#large
              onPress=onShareLink
            >
              <ShareUi.ButtonIcon icon=SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded" />
              <BadgeUi.ButtonText>
                {web
                  ? Lingui.trans(Lingui.msgTag`Copy Link`)
                  : Lingui.trans(Lingui.msgTag`Share link`)}
              </BadgeUi.ButtonText>
            </ShareUi.Button>
            <ShareUi.Button
              label={l(Lingui.msgTag`Share QR code`)}
              color=#primary_subtle
              size=#large
              onPress={() => BadgeUi.closeThen(control, () => BadgeUi.openDialog(qrDialogControl))}
            >
              <ShareUi.ButtonIcon icon=SvgIconQrCode.\"QrCode_Stroke2_Corner0_Rounded" />
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Share QR code`)}</BadgeUi.ButtonText>
            </ShareUi.Button>
            {ProfileFollowListUi.isNative
              ? <ShareUi.Button
                  label={l(Lingui.msgTag`Save image`)} color=#secondary size=#large onPress=onSave
                >
                  <ShareUi.ButtonIcon icon=SvgIconDownload.\"Download_Stroke2_Corner0_Rounded" />
                  <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Save image`)}</BadgeUi.ButtonText>
                </ShareUi.Button>
              : React.null}
          </View>
        </View>}
    <CreateListFromStarterPackUi.Close />
  </ShareUi.ScrollableInner>
})

let \"ShareDialog" = React.component((props: props) =>
  <BadgeUi.DialogOuter control={props.control} nativeOptions={{preventExpansion: true}}>
    <ListAddRemoveUsersDialog.DialogHandle />
    {React.jsx(\"ShareDialogInner", props)}
  </BadgeUi.DialogOuter>
)

let make = \"ShareDialog"
