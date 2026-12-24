module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module Canvas = Bindings.BrowserCanvas
module Shot = Bindings.ViewShot
module ShareUi = StarterPackShareUi

let getCanvas = base64 =>
  Promise.make((resolve, _) => {
    let image = Canvas.makeImage()
    image->Canvas.setImageOnLoad(() => {
      let canvas = Canvas.createElement(#canvas)
      canvas->Canvas.setWidth(Canvas.imageWidth(image))
      canvas->Canvas.setHeight(Canvas.imageHeight(image))
      canvas
      ->Canvas.getContext(#"2d")
      ->Option.forEach(ctx => ctx->Canvas.drawImageAt(Image(image), 0., 0.))
      resolve(canvas)
    })
    image->Canvas.setImageSrc(base64)
  })

// Optional capture calls keep their receiver and evaluate the method once.
let thenCapture = (ref: React.ref<Nullable.t<Shot.instance>>, callback) =>
  switch ref.current {
  | Nullable.Value(instance) =>
    switch Shot.captureMethod(instance) {
    | Some(capture) =>
      Shot.callCapture(capture, instance, [])->Bindings.JsPromise.thenMap(callback)->ignore
    | None => ()
    }
  | _ => ()
  }

module Loading = {
  @react.component
  let make = () =>
    <Bindings.NativeView
      style={Style.Array([
        Ui.alignCenter,
        Ui.justifyCenter,
        Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(400)}),
      ])}
    >
      <AddMembersFlowUi.Loader size=#xl />
    </Bindings.NativeView>
}

type props = {
  starterPack: StarterPackQueryContext.pack,
  link?: string,
  control: BadgeUi.dialogControl,
}

let \"QrCodeDialog" = React.component(({starterPack, ?link, control}: props) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {gtMobile} = Ui.useBreakpoints()
  let (isSaveProcessing, setIsSaveProcessing) = Bindings.ReactState.useBoolState(false)
  let (isCopyProcessing, setIsCopyProcessing) = Bindings.ReactState.useBoolState(false)
  let ref = React.useRef((Nullable.null: Nullable.t<Shot.instance>))
  let web = ProfileFollowListUi.isWeb

  let shareMetric = qrShareType =>
    ax->PostUi.metric(
      "starterPack:share",
      dict{
        "starterPack": Bindings.JsValue.toUnknown(RescriptAtproto.StarterPackView.uri(starterPack)),
        "shareType": Bindings.JsValue.toUnknown("qrcode"),
        "qrShareType": Bindings.JsValue.toUnknown(qrShareType),
      },
    )
  let finishSave = () => {
    shareMetric("save")
    setIsSaveProcessing(false)
    ListAddRemoveUsersDialog.toast(
      web
        ? l(Lingui.msgTag`QR code has been downloaded!`)
        : l(Lingui.msgTag`QR code saved to your camera roll!`),
    )
    BadgeUi.close(control)
  }
  let saveWeb = async uri => {
    setIsSaveProcessing(true)
    switch LexiconBindings.asMatch(
      LexiconBindings.starterPack,
      RescriptAtproto.StarterPackView.record(starterPack),
    ) {
    | Nullable.Value(record) =>
      let canvas = await getCanvas(uri)
      let imgHref =
        canvas->Canvas.toDataURL("image/png")->String.replace("image/png", "image/octet-stream")
      let anchor = Bindings.BrowserMedia.createAnchor(#a)
      anchor->Bindings.BrowserMedia.setAnchorAttribute(
        "download",
        record.name->String.replaceAll(" ", "_") ++ "_Share_Card.png",
      )
      anchor->Bindings.BrowserMedia.setAnchorAttribute("href", imgHref)
      anchor->Bindings.BrowserMedia.clickAnchor
      finishSave()
    | _ => ()
    }
  }
  // The press resolves without waiting for capture, permission or save, as
  // in the original handler. The .then callback adopts the native/web promise.
  let onSavePress = async () => {
    thenCapture(ref, uri =>
      ProfileFollowListUi.isNative
        ? ShareUi.saveNativeQrCode(
            uri,
            () =>
              ListAddRemoveUsersDialog.toast(
                l(Lingui.msgTag`You must grant access to your photo library to save a QR code`),
              ),
            error => {
              ListAddRemoveUsersDialog.toastWithOptions(
                l(Lingui.msgTag`An error occurred while saving the QR code!`),
                {kind: #error},
              )
              ShareUi.logSaveError("Failed to save QR code", {error: error})
            },
            finishSave,
          )
        : saveWeb(uri)
    )
  }
  let onCopyPress = async () => {
    setIsCopyProcessing(true)
    thenCapture(ref, async uri => {
      let canvas = await getCanvas(uri)
      canvas->Canvas.toBlobDefault(
        blob => {
          let item = Bindings.BrowserMedia.makeClipboardItem(dict{"image/png": blob})
          Bindings.BrowserMedia.writeClipboard([item])->ignore
        },
      )
      shareMetric("copy")
      ListAddRemoveUsersDialog.toast(l(Lingui.msgTag`QR code copied to your clipboard!`))
      setIsCopyProcessing(false)
      BadgeUi.close(control)
    })
  }
  let onSharePress = async () => {
    thenCapture(ref, async uri => {
      BadgeUi.closeThen(
        control,
        () => {
          Bindings.ExpoSharing.shareAsync(uri, {mimeType: "image/png", uti: "image/png"})
          ->Bindings.JsPromise.thenDo(_ => shareMetric("share"))
          ->ignore
        },
      )
    })
  }
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <ListAddRemoveUsersDialog.DialogHandle />
    <ShareUi.ScrollableInner label={l(Lingui.msgTag`Create a QR code for a Starter Pack`)}>
      <Bindings.NativeView style={Style.Array([Ui.flex1, Ui.alignCenter, Ui.gap5xl])}>
        <React.Suspense fallback={<Loading />}>
          {switch link {
          | Some(link) if Bindings.JsValue.isTruthy(link) =>
            <>
              <QrCode starterPack link ref={Bindings.ReactRef.Object(ref)} />
              <Bindings.NativeView
                style={Style.Array([
                  Ui.wFull,
                  Ui.gapMd,
                  gtMobile ? Style.Array([Ui.flexRow, Ui.justifyCenter, Ui.flexWrap]) : Style.False,
                ])}
              >
                <ShareUi.Button
                  label={l(Lingui.msgTag`Copy QR code`)}
                  color=#primary_subtle
                  size=#large
                  onPress={web ? onCopyPress : onSharePress}
                >
                  <ShareUi.ButtonIcon
                    icon={isCopyProcessing
                      ? StarterPackWizardUi.loaderIcon
                      : web
                      ? SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
                      : SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"}
                  />
                  <BadgeUi.ButtonText>
                    {web ? Lingui.trans(Lingui.msgTag`Copy`) : Lingui.trans(Lingui.msgTag`Share`)}
                  </BadgeUi.ButtonText>
                </ShareUi.Button>
                <ShareUi.Button
                  label={l(Lingui.msgTag`Save QR code`)}
                  color=#secondary
                  size=#large
                  onPress=onSavePress
                >
                  <ShareUi.ButtonIcon
                    icon={isSaveProcessing
                      ? StarterPackWizardUi.loaderIcon
                      : SvgIconFloppyDisk.\"FloppyDisk_Stroke2_Corner0_Rounded"}
                  />
                  <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Save`)}</BadgeUi.ButtonText>
                </ShareUi.Button>
              </Bindings.NativeView>
            </>
          | _ => <Loading />
          }}
        </React.Suspense>
      </Bindings.NativeView>
      <CreateListFromStarterPackUi.Close />
    </ShareUi.ScrollableInner>
  </BadgeUi.DialogOuter>
})

let make = \"QrCodeDialog"
