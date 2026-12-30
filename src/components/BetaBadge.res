module Ui = RescriptUi
module Style = NativeStyle
module Profile = ProfileModeration

let useIsBetaBadgeVisible = profile => {
  let {?currentAccount} = BadgeUi.useSession()
  let isBetaUser = BetaPreferences.useIsBetaUser()
  let isSelf =
    currentAccount->Option.map(account => account.did == Profile.did(profile))->Option.getOr(false)
  isSelf && isBetaUser
}

type props = {profile: Profile.view, width: float, padding: float}
type buttonProps = {profile: Profile.view, width: float, padding: float, hitSlop: Ui.hitSlop}

let beaker = (width, fill) =>
  React.jsx(
    SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded",
    dict{"width": JsValue.toUnknown(width), "fill": JsValue.toUnknown(fill)},
  )

let \"BetaBadge" = React.component((props: props) => {
  let t = Ui.useTheme()
  let visible = useIsBetaBadgeVisible(props.profile)
  if !visible {
    React.null
  } else {
    <NativeView
      style={Style.Array([
        Ui.roundedFull,
        Style.Object(
          dict{
            "backgroundColor": JsValue.toUnknown(t.palette.primary_50),
            "padding": JsValue.toUnknown(props.padding),
          },
        ),
      ])}
    >
      {beaker(props.width, t.palette.primary_500)}
    </NativeView>
  }
})

module BadgePressable = {
  type pressState = {hovered?: bool}

  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    hitSlop: Ui.hitSlop,
    style: pressState => Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Pressable") external make: React.component<props> = "Pressable"
}

let \"BetaBadgeButton" = React.component((props: buttonProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let visible = useIsBetaBadgeVisible(props.profile)
  let (tooltipVisible, dispatchTooltip) = ReactState.useDataDispatchState(false)
  let setTooltipVisible = ReactState.dispatchValue(dispatchTooltip)
  if !visible {
    React.null
  } else {
    <Tooltip.OuterView color=#primary visible=tooltipVisible onVisibleChange=setTooltipVisible>
      <Tooltip.TargetView>
        <BadgePressable
          accessibilityRole=#button
          accessibilityLabel={l(Lingui.msg({message: "Beta features enabled"}))}
          accessibilityHint=""
          hitSlop={props.hitSlop}
          style={state => Style.Array([
            Ui.roundedFull,
            Ui.transitionTransform,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown(t.palette.primary_50),
                "padding": JsValue.toUnknown(props.padding),
                "transform": JsValue.toUnknown([
                  {"scale": state.hovered->Option.getOr(false) ? 1.1 : 1.0},
                ]),
              },
            ),
          ])}
          onPress={() => ReactState.dispatchUpdate(dispatchTooltip)(value => !value)}
        >
          {beaker(props.width, t.palette.primary_500)}
        </BadgePressable>
      </Tooltip.TargetView>
      <Tooltip.BubbleTextView label={l(Lingui.msg({message: "Beta features enabled"}))}>
        {Lingui.trans(Lingui.msg({message: "Beta features enabled"}))}
      </Tooltip.BubbleTextView>
    </Tooltip.OuterView>
  }
})
