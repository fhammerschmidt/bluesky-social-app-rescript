module Style = Bindings.NativeStyle
type props = {code: string, link: PostEmbedUi.link, onOpen?: unit => unit, style?: Style.t}
type bodyProps = {link: PostEmbedUi.link, onOpen?: unit => unit, style?: Style.t}
@get external styleValue: bodyProps => Style.t = "style"

module Body = {
  let make = React.component((props: bodyProps) => {
    let {status} = ChatInviteContext.useChatInvite()
    if status == #error {
      <PostEmbedUi.ExternalEmbed link=props.link onOpen=?props.onOpen style={styleValue(props)} />
    } else {
      React.jsx(
        JoinRequestEmbed.\"JoinRequestEmbedBody",
        {style: Style.Array([RescriptUi.mtSm, styleValue(props)]), onOpen: ?props.onOpen},
      )
    }
  })
}

let \"ChatInviteEmbed" = React.component(({code, link, ?onOpen, ?style}: props) =>
  React.jsx(
    ChatInviteRoot.\"Root",
    {code, hasFixedHeight: true, children: <Body link onOpen=?onOpen style=?style />},
  )
)
