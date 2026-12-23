module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

type label = {@as("val") value: string, src: string}
@get external labels: Profile.view => Nullable.t<array<label>> = "labels"

let isBotAccount = profile =>
  profile
  ->labels
  ->Nullable.toOption
  ->Option.map(labels =>
    labels->Array.some(label => label.value == "bot" && label.src == Profile.did(profile))
  )
  ->Option.getOr(false)

let robot = (width, fill) =>
  React.jsx(
    SvgIconBot.\"Bot_Filled_Corner0_Rounded",
    dict{"width": JsValue.toUnknown(width), "fill": JsValue.toUnknown(fill)},
  )

type props = {profile: Profile.view, width: float, alwaysShow?: bool}
type buttonProps = {profile: Profile.view, width: float, hitSlop: Ui.hitSlop}

let \"BotBadge" = React.component((props: props) => {
  let t = Ui.useTheme()
  if !isBotAccount(props.profile) && !(props.alwaysShow->Option.getOr(false)) {
    React.null
  } else {
    <Bindings.NativeView>
      {robot(props.width, t.atoms.text_contrast_medium->Ui.color)}
    </Bindings.NativeView>
  }
})

let \"BotBadgeButton" = React.component((props: buttonProps) => {
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let control = BadgeUi.useDialogControl()
  if !isBotAccount(props.profile) {
    React.null
  } else {
    <>
      <BadgeUi.RenderBadgeButton
        label={l(Lingui.msg({message: "Automated account"}))}
        hitSlop={props.hitSlop}
        onPress={evt => {
          evt->BadgeUi.preventDefault
          ax->PostUi.metric("bot:badge:click", dict{})
          control->BadgeUi.openDialog
        }}
      >
        {state =>
          <Bindings.NativeView
            style={Style.Array([
              Ui.justifyEnd,
              Ui.alignEnd,
              Ui.transitionTransform,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(props.width),
                  "height": JsValue.toUnknown(props.width),
                  "transform": JsValue.toUnknown([{"scale": state.hovered ? 1.1 : 1.0}]),
                },
              ),
            ])}
          >
            {robot(props.width, t.atoms.text_contrast_medium->Ui.color)}
          </Bindings.NativeView>}
      </BadgeUi.RenderBadgeButton>
      <BotAccountAlert control profile={props.profile} />
    </>
  }
})
