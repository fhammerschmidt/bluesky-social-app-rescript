module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

type preferencesState = {isBetaUser: Nullable.t<bool>}
type preferences = {bskyAppState: Nullable.t<preferencesState>}
type query = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

let useIsBetaBadgeVisible = profile => {
  let {?currentAccount} = BadgeUi.useSession()
  let {data} = usePreferencesQuery()
  let isBetaUser =
    data
    ->Nullable.toOption
    ->Option.flatMap(p => p.bskyAppState->Nullable.toOption)
    ->Option.flatMap(state => state.isBetaUser->Nullable.toOption)
    ->Option.getOr(false)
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
    <Bindings.NativeView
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
    </Bindings.NativeView>
  }
})

module TooltipOuter = {
  type props = {
    color: [#primary],
    visible: bool,
    onVisibleChange: BadgeUi.boolUpdate => unit,
    children: React.element,
  }

  @module("#/components/Tooltip") external make: React.component<props> = "Outer"
}

module TooltipTarget = {
  type props = {children: React.element}
  @module("#/components/Tooltip") external make: React.component<props> = "Target"
}

module TooltipBubbleText = {
  type props = {label: string, children: React.element}
  @module("#/components/Tooltip") external make: React.component<props> = "BubbleText"
}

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
  let (tooltipVisible, setTooltipVisible) = BadgeUi.useBoolState(false)
  if !visible {
    React.null
  } else {
    <TooltipOuter color=#primary visible=tooltipVisible onVisibleChange=setTooltipVisible>
      <TooltipTarget>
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
          onPress={() => setTooltipVisible(BadgeUi.Update(value => !value))}
        >
          {beaker(props.width, t.palette.primary_500)}
        </BadgePressable>
      </TooltipTarget>
      <TooltipBubbleText label={l(Lingui.msg({message: "Beta features enabled"}))}>
        {Lingui.trans(Lingui.msg({message: "Beta features enabled"}))}
      </TooltipBubbleText>
    </TooltipOuter>
  }
})
