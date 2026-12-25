module Style = Bindings.NativeStyle

@module("#/state/queries/join-links")
external isKnownJoinLinkPreview: option<ChatInviteContext.preview> => bool =
  "isKnownJoinLinkPreview"

@get external previewCode: ChatInviteContext.preview => string = "code"

type bodyProps = {style?: Style.t, onOpen?: unit => unit}
@get external styleValue: bodyProps => Style.t = "style"

let \"JoinRequestEmbedBody" = React.component((props: bodyProps) => {
  let theme = RescriptUi.useTheme()
  let {status} = ChatInviteContext.useChatInvite()
  let box = Style.Array([
    RescriptUi.border,
    RescriptUi.roundedLg,
    Style.Object(theme.atoms.border_contrast_low),
    Style.Object(dict{"height": Bindings.JsValue.toUnknown(140)}),
  ])
  let style = styleValue(props)
  switch status {
  | #loading =>
    React.jsx(ChatInviteLoading.\"Loading", {style: Style.Array([box, RescriptUi.pLg, style])})
  | #available =>
    <Bindings.NativeView
      style={Style.Array([RescriptUi.justifyBetween, RescriptUi.pLg, RescriptUi.gapLg, box, style])}
    >
      {React.jsx(ChatInviteCard.\"Card", {size: #large})}
      {React.jsx(ChatInviteJoinButton.\"JoinButton", {onPress: ?props.onOpen})}
    </Bindings.NativeView>
  | _ =>
    React.jsx(
      ChatInviteUnavailable.\"Unavailable",
      {style: Style.Array([box, RescriptUi.pLg, Style.Object(theme.atoms.bg_contrast_25), style])},
    )
  }
})

type props = {
  code?: string,
  preview?: ChatInviteContext.preview,
  style?: Style.t,
  onOpen?: unit => unit,
}

@get @return(nullable) external codeValue: props => option<string> = "code"

let \"JoinRequestEmbed" = React.component((props: props) => {
  let resolved = switch codeValue(props) {
  | Some(code) => Some(code)
  | None if isKnownJoinLinkPreview(props.preview) => props.preview->Option.map(previewCode)
  | None => None
  }
  switch resolved {
  | Some(code) if Bindings.JsValue.isTruthy(code) =>
    React.jsx(
      ChatInviteRoot.\"Root",
      {
        code,
        initialPreview: ?props.preview,
        hasFixedHeight: true,
        children: React.jsx(\"JoinRequestEmbedBody", {style: ?props.style, onOpen: ?props.onOpen}),
      },
    )
  | _ => React.null
  }
})
