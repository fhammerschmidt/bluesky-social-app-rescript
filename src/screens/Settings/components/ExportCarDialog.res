module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Ui = AccountDataDialogsUi
type props = {control: BadgeUi.dialogControl}

let \"ExportCarDialog" = React.component(({control}: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {?currentAccount} = BadgeUi.useSession()
  let pdsClient = Ui.usePdsClient()
  let chatClient = Ui.useChatClient()
  let (loading, setLoading): (
    option<[#repo | #chat]>,
    option<[#repo | #chat]> => unit,
  ) = Bindings.ReactState.useOptionalVariantState(None)
  let success = saved => {
    if saved {
      SettingsUtilityUi.showToast(l(Lingui.msgTag`File saved successfully!`))
    }
    setLoading(None)
  }
  let failure = (message, reason) => {
    Ui.logExport(message, {message: reason})
    Ui.showError(l(Lingui.msgTag`Error occurred while saving file`), {kind: #error})
    setLoading(None)
  }
  let download = React.useCallback3(() =>
    switch currentAccount {
    | Some(account) if Bindings.JsValue.isTruthy(account) =>
      Bindings.NativeControl.createAwaitPairGuard(
        () => {
          setLoading(Some(#repo))
          RescriptAtproto.Client.call(pdsClient, Ui.getRepo, {did: account.did})
        },
        bytes => Manip.saveBytesToDisk("repo.car", bytes, "application/vnd.ipld.car"),
        success,
        failure("Error occurred while downloading CAR file", ...),
      )()
    | _ => Promise.resolve()
    }
  , (l, currentAccount, pdsClient))
  let downloadChatData = React.useCallback3(() =>
    switch currentAccount {
    | Some(account) if Bindings.JsValue.isTruthy(account) =>
      Bindings.NativeControl.createAwaitPairGuard(
        () => {
          setLoading(Some(#chat))
          RescriptAtproto.Client.callWithoutParams(chatClient, Ui.exportAccountData)
        },
        bytes => Manip.saveBytesToDisk("chat.jsonl", bytes, "application/jsonl"),
        success,
        failure("Error occurred while downloading chat data", ...),
      )()
    | _ => Promise.resolve()
    }
  , (l, currentAccount, chatClient))
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <ModerationDialogUi.Handle />
    <Ui.ScrollableInner
      accessibilityDescribedBy="dialog-description"
      accessibilityLabelledBy="dialog-title"
      style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(500)}))}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.relative, RescriptUi.wFull])}>
        <RescriptUi.Text
          nativeID="dialog-title"
          style={Style.Array([RescriptUi.mbSm, RescriptUi.text2xl, RescriptUi.fontBold])}
        >
          {Lingui.trans(Lingui.msgTag`Export my profile data`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          nativeID="dialog-description"
          style={Style.Array([
            RescriptUi.mbLg,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_high),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`Your account repository, containing all public data records, can be downloaded as a "CAR" file. This file does not include media embeds, such as images, or your private data, which must be fetched separately.`,
          )}
        </RescriptUi.Text>
        <BetaFeaturesUi.Button
          color=#primary
          size=#large
          label={l(Lingui.msgTag`Download profile data`)}
          disabled={Option.isSome(loading)}
          onPress={() => download()->ignore}
        >
          <ModerationDialogUi.ButtonIcon
            icon={loading == Some(#repo)
              ? Ui.loaderIcon
              : SvgIconDownload.\"Download_Stroke2_Corner0_Rounded"}
          />
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Download profile data", context: "button"}))}
          </BadgeUi.ButtonText>
        </BetaFeaturesUi.Button>
        <RescriptUi.Text
          nativeID="dialog-title"
          style={Style.Array([
            RescriptUi.mt2xl,
            RescriptUi.mbSm,
            RescriptUi.text2xl,
            RescriptUi.fontBold,
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Export my chat data`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.mbLg,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_high),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`You can also download your chat data as a "JSONL" file. This file only includes chat messages that you have sent and does not include chat messages that you have received.`,
          )}
        </RescriptUi.Text>
        <BetaFeaturesUi.Button
          color=#primary
          size=#large
          label={l(Lingui.msgTag`Download chat data`)}
          disabled={Option.isSome(loading)}
          onPress={() => downloadChatData()->ignore}
        >
          <ModerationDialogUi.ButtonIcon
            icon={loading == Some(#chat)
              ? Ui.loaderIcon
              : SvgIconDownload.\"Download_Stroke2_Corner0_Rounded"}
          />
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Download chat data", context: "button"}))}
          </BadgeUi.ButtonText>
        </BetaFeaturesUi.Button>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.mt2xl,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.transWithComponents(
            Lingui.msgTag`This feature is in beta. You can read more about repository exports in <0>this blogpost</0>.`,
            dict{
              "0": <ModerationDialogUi.InlineLinkText
                label={l(Lingui.msgTag`View blogpost for more details`)}
                to="https://docs.bsky.app/blog/repo-export"
                style={Style.Array([RescriptUi.textSm])}
              />,
            },
          )}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <ModerationDialogUi.Close />
    </Ui.ScrollableInner>
  </BadgeUi.DialogOuter>
})

let make = \"ExportCarDialog"
