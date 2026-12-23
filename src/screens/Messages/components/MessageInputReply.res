module Ui = RescriptUi
module Composer = ComposerEmbedUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

@get external messageSender: DmLexicon.message => DmLexicon.sender = "sender"
type replyProps = {replyTo: DmLexicon.message}

let \"MessageInputReplyInner" = (props: replyProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let convo = Composer.useConvoActive()
  let {clearReply} = MessageReplies.useMessageReplies()
  let getReplyPreviewText = ReplyPreview.useReplyPreviewText()
  let {text, subtle} = getReplyPreviewText(props.replyTo)
  let onRemove = () => {
    Bindings.NativeApi.LayoutAnimation.configureNext(
      Bindings.NativeApi.LayoutAnimation.easeInEaseOut,
    )
    clearReply()
  }
  let displayName = switch convo
  ->Composer.relatedProfiles
  ->Map.get((props.replyTo->messageSender).did) {
  | Some(profile) =>
    Some(
      CreateSanitizedDisplayName.createSanitizedDisplayName(
        profile,
        Some(false),
        Nullable.undefined,
      ),
    )
  | None => None
  }
  <View
    style={Style.Array([
      Ui.flex1,
      Ui.flexRow,
      Ui.gapSm,
      Composer.alignStart,
      Style.Object(t.atoms->Composer.borderContrastHigh),
      Ui.roundedMd,
      Ui.border,
      Composer.pSm,
      Composer.mtSm,
      Composer.mxSm,
      Ui.gap2xs,
    ])}
  >
    <View style={Style.Array([Ui.flex1])}>
      {switch displayName {
      | Some(name) if name != "" =>
        <Ui.Text
          style={Style.Array([Ui.textXs, Style.Object(t.atoms.text_contrast_high)])}
          emoji=true
          numberOfLines=1.0
        >
          {React.string(name)}
        </Ui.Text>
      | _ => React.null
      }}
      <Ui.Text
        style={Style.Array([
          Ui.textSm,
          subtle
            ? Style.Array([Composer.italic, Style.Object(t.atoms.text_contrast_high)])
            : Style.False,
        ])}
        emoji=true
        numberOfLines=2.0
      >
        {React.string(text)}
      </Ui.Text>
    </View>
    <Composer.Button
      label={l(Lingui.msg({message: "Cancel reply"}))}
      onPress=onRemove
      style={Style.Array([Ui.px2xs, Composer.transformStyle("translateX", 2.0)])}
      hitSlop=Ui.hitSlop20
    >
      {React.jsx(
        SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("xs"),
          "style": JsValue.toUnknown(t.atoms.text_contrast_high),
        },
      )}
    </Composer.Button>
  </View>
}

let \"MessageInputReplyInner" = React.component(\"MessageInputReplyInner")

let \"MessageInputReply" = (_props: dict<unknown>) =>
  switch MessageReplies.useMessageReplies().replyTo {
  | Null.Value(replyTo) => React.jsx(\"MessageInputReplyInner", {replyTo: replyTo})
  | Null.Null => React.null
  }

let \"MessageInputReply" = React.component(\"MessageInputReply")
