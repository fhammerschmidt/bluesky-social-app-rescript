module Style = NativeStyle

type props = {
  current: float,
  total: float,
  title: string,
  subtitle?: string,
  tabularNumsTitle?: bool,
}

@react.componentWithProps
let make = ({current, total, title, ?subtitle, ?tabularNumsTitle}: props) => {
  let theme = RescriptUi.useTheme()
  let hasSubtitle = subtitle->Option.mapOr(false, JsValue.isTruthy)
  let subtitleAdjustment = switch subtitle {
  | Some(text) if JsValue.isTruthy(text) => Style.Object(dict{"marginTop": JsValue.toUnknown(-2)})
  | Some(_) => Style.False
  | None => Style.Undefined
  }
  let tabularStyle = switch tabularNumsTitle {
  | Some(true) => Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])})
  | Some(false) => Style.False
  | None => Style.Undefined
  }
  <NativeView.Styled
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.gapSm,
      hasSubtitle ? Style.False : RescriptUi.alignCenter,
    ])}
  >
    {current === total
      ? <ProgressGuideCheck playOnMount=true fill={theme.palette.primary_500} width=20. />
      : <NativeProgress.UnfilledCircle
          progress={current / total}
          color={theme.palette->RescriptUi.primary400}
          size=20.
          thickness=3.
          borderWidth=0.
          unfilledColor={theme.palette->RescriptUi.contrast100}
        />}
    <NativeView.Styled
      style={Style.Array([RescriptUi.flexCol, RescriptUi.gapXs, subtitleAdjustment])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.fontSemiBold,
          RescriptUi.leadingTight,
          tabularStyle,
        ])}
      >
        {React.string(title)}
      </RescriptUi.Text>
      {switch subtitle {
      | Some(text) if JsValue.isTruthy(text) =>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            Style.Object(theme.atoms.text_contrast_medium),
            RescriptUi.leadingTight,
          ])}
        >
          {React.string(text)}
        </RescriptUi.Text>
      | _ => React.null
      }}
    </NativeView.Styled>
  </NativeView.Styled>
}

let \"ProgressGuideTask" = make
