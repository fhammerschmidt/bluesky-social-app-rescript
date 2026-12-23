module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type author = Bindings.ProfileModeration.view
type post = {author: author, uri: string}
type iconProps = {post: post, linkDisabled?: bool}
type labelProps = {post: post}
@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/lib/routes/links") @variadic
external makeProfileLink: (author, array<string>) => string = "makeProfileLink"

let makeEditHistoryLink = post =>
  makeProfileLink(
    post.author,
    ["post", post.uri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkey, "edit-history"],
  )

module TooltipView = {
  type props = {
    accessible?: bool,
    accessibilityLabel?: string,
    accessibilityHint?: string,
    dataSet: option<{"tooltip": string}>,
    style?: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

let pencil = (~width, ~fill, ~hidden=false, ()) => {
  let props = dict{"width": JsValue.toUnknown(width), "fill": JsValue.toUnknown(fill)}
  if hidden {
    props->Dict.set("aria-hidden", JsValue.toUnknown(true))
  }
  React.jsx(SvgIconPencil.\"Pencil_Stroke2_Corner2_Rounded", props)
}

let getHoverBlue = (theme: Ui.theme) =>
  theme.scheme == #dark ? theme.palette.primary_600 : theme.palette.primary_500

let \"EditedIcon" = React.component((props: iconProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let style = Style.Array([Ui.selfCenter, Ui.plXs])
  if props.linkDisabled->Option.getOr(false) || !isWeb {
    <TooltipView
      accessible=true
      accessibilityLabel={l(Lingui.msg({message: "Edited"}))}
      accessibilityHint=""
      dataSet={isWeb ? Some({"tooltip": l(Lingui.msg({message: "Edited"}))}) : None}
      style
    >
      {pencil(~width=14.0, ~fill=t.atoms.text_contrast_medium->Ui.color, ())}
    </TooltipView>
  } else {
    <Ui.RenderLink
      to={makeEditHistoryLink(props.post)}
      label={l(Lingui.msg({message: "Edited, view edit history"}))}
      hitSlop=Ui.hitSlop10
      style
    >
      {state =>
        <TooltipView dataSet={Some({"tooltip": l(Lingui.msg({message: "Edited"}))})}>
          {pencil(
            ~width=14.0,
            ~fill={
              state.hovered || state.focused
                ? getHoverBlue(t)
                : t.atoms.text_contrast_medium->Ui.color
            },
            (),
          )}
        </TooltipView>}
    </Ui.RenderLink>
  }
})

let \"EditedLabel" = React.component((props: labelProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let style = Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gap2xs])
  <Ui.RenderLink
    to={makeEditHistoryLink(props.post)}
    label={l(Lingui.msg({message: "Edited, view edit history"}))}
    hitSlop=Ui.hitSlop10
    style
  >
    {state => {
      let active = state.hovered || state.focused || state.pressed
      <Bindings.NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.gap2xs,
          active ? Ui.native(Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})) : Style.False,
        ])}
      >
        {pencil(~width=12.0, ~fill=t.atoms.text_contrast_medium->Ui.color, ~hidden=true, ())}
        <Ui.Text
          style={Style.Array([
            Ui.textSm,
            Style.Object(t.atoms.text_contrast_medium),
            active ? Ui.web(Ui.underline) : Style.False,
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Edited"}))}
        </Ui.Text>
      </Bindings.NativeView>
    }}
  </Ui.RenderLink>
})
