module Style = NativeStyle
module Ui = RescriptUi

let borderForInteraction = (theme: Ui.theme, hovered, pressed) => Style.Array([
  Style.Object(
    hovered || pressed ? Ui.borderContrastHigh(theme.atoms) : theme.atoms.border_contrast_low,
  ),
])

/**
 * Opt-in for attaching how far the viewer had watched to a video report. Only
 * rendered once we have a position and the report is going to Bluesky.
 */
module VideoTimestampToggle = {
  type props = {seconds: float, selected: bool, onChange: bool => unit}

  @react.componentWithProps
  let make = ({seconds, selected, onChange}: props) => {
    let {translate: l} = Lingui.useLingui()
    let videoTimestamp = FormatTime.formatTime(seconds)
    let label = l(
      Lingui.msg({
        message: `Include video timestamp (${videoTimestamp})`,
        comment: "Checkbox shown when reporting a video. The value is the current playback position, formatted as minutes:seconds.",
      }),
    )
    React.jsxs(
      ToggleItem.make,
      {
        testID: "report:includeVideoTimestamp",
        name: "includeVideoTimestamp",
        kind: #checkbox,
        label,
        value: selected,
        onChange,
        children: ReactElements.RenderChild.node(
          React.array([
            React.jsx(ToggleChoice.\"Checkbox", {}),
            React.jsx(
              ToggleChoice.\"LabelText",
              {
                style: Style.Array([Ui.flex1, Ui.fontNormal, Ui.leadingSnug]),
                children: React.string(label),
              },
            ),
          ]),
        ),
      },
    )
  }
}

let \"IncludeVideoTimestampToggle" = VideoTimestampToggle.make

module ActionOnceView = {
  type props = {check: unit => bool, callback: unit => unit}

  @react.componentWithProps
  let make = ({check, callback}: props) => {
    React.useEffect2(() => {
      if check() {
        callback()
      }
      None
    }, (check, callback))
    React.null
  }
}

let \"ActionOnce" = ActionOnceView.make

module StepOuterView = {
  type props = {children: React.element}

  @react.componentWithProps
  let make = ({children}: props) =>
    <NativeView style={Style.Array([Ui.gapMd, Ui.wFull])}>{children}</NativeView>
}

let \"StepOuter" = StepOuterView.make

type stepPhase = Active | Completed | Upcoming

module StepTitleView = {
  type props = {index: int, title: string, activeIndex1: int}

  @react.componentWithProps
  let make = ({index, title, activeIndex1}: props) => {
    let theme = Ui.useTheme()
    let phase = if activeIndex1 === index {
      Active
    } else if activeIndex1 > index {
      Completed
    } else {
      Upcoming
    }
    let (backgroundColor, borderColor) = switch phase {
    | Active => (theme.palette.primary_500, theme.palette.primary_500)
    | Completed => (theme.palette.primary_100, theme.palette->Ui.primary400)
    | Upcoming => (
        theme.atoms.bg_contrast_25->Ui.backgroundColor,
        theme.atoms.border_contrast_low->Ui.borderColor,
      )
    }
    <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.pr3xl])}>
      <NativeView
        style={Style.Array([
          Ui.justifyCenter,
          Ui.alignCenter,
          Ui.roundedFull,
          Ui.border,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(24),
              "height": JsValue.toUnknown(24),
              "backgroundColor": JsValue.toUnknown(backgroundColor),
              "borderColor": JsValue.toUnknown(borderColor),
            },
          ),
        ])}
      >
        {switch phase {
        | Completed =>
          React.jsx(
            SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
            dict{"width": JsValue.toUnknown(12)},
          )
        | Active | Upcoming =>
          let color = phase === Active ? "white" : theme.atoms.text_contrast_medium->Ui.color
          <Typography
            style={Style.Array([
              Ui.fontBold,
              Ui.textCenter,
              Style.Object(theme.atoms.text),
              Style.Object(
                dict{
                  "color": JsValue.toUnknown(color),
                  "fontVariant": JsValue.toUnknown(["tabular-nums"]),
                  "width": JsValue.toUnknown(24),
                  "height": JsValue.toUnknown(24),
                  "lineHeight": JsValue.toUnknown(24),
                },
              ),
            ])}
          >
            {React.int(index)}
          </Typography>
        }}
      </NativeView>
      <Typography
        style={Style.Array([
          Ui.flex1,
          Ui.fontBold,
          Ui.textLg,
          Ui.leadingSnug,
          Style.Object(phase === Active ? theme.atoms.text : theme.atoms.text_contrast_medium),
          Style.Object(dict{"top": JsValue.toUnknown(1)}),
        ])}
      >
        {React.string(title)}
      </Typography>
    </NativeView>
  }
}

let \"StepTitle" = StepTitleView.make

let cardStyle = (theme: Ui.theme, gutters, hovered, pressed) => Style.Array([
  Ui.wFull,
  gutters,
  Ui.pySm,
  Ui.roundedSm,
  Ui.border,
  Style.Object(theme.atoms.bg_contrast_25),
  borderForInteraction(theme, hovered, pressed),
])

module CategoryCardView = {
  type props = {option: UseReportOptions.category, onSelect?: UseReportOptions.category => unit}

  @react.componentWithProps
  let make = ({option, ?onSelect}: props) => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let gutters = Ui.useCompactGutters([#compact])
    let onPress = React.useCallback2(
      _ => onSelect->Option.forEach(select => select(option)),
      (onSelect, option),
    )
    <Button.Render
      testID={`report:category:${option.title}`}
      label={l(Lingui.msgTag`Create report for ${Lingui.Text(option.title)}`)}
      onPress
      disabled={onSelect->Option.isNone}
    >
      {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
        <NativeView style={cardStyle(theme, gutters, hovered, pressed)}>
          <Typography style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])}>
            {React.string(option.title)}
          </Typography>
          <Typography
            style={Style.Array([
              Ui.textSm,
              Style.Undefined,
              Ui.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.string(option.description)}
          </Typography>
        </NativeView>
      )}
    </Button.Render>
  }
}

let \"CategoryCard" = CategoryCardView.make

module OptionCardView = {
  type props = {
    option: UseReportOptions.reportOption,
    onSelect?: UseReportOptions.reportOption => unit,
  }

  @react.componentWithProps
  let make = ({option, ?onSelect}: props) => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let gutters = Ui.useCompactGutters([#compact])
    let onPress = React.useCallback2(
      _ => onSelect->Option.forEach(select => select(option)),
      (onSelect, option),
    )
    <Button.Render
      testID={`report:option:${option.title}`}
      label={l(
        Lingui.msg({
          message: `Create report for ${option.title}`,
          comment: "Accessibility label for button to create a moderation report for the selected option",
        }),
      )}
      onPress
      disabled={Option.isNone(onSelect)}
    >
      {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
        <NativeView style={cardStyle(theme, gutters, hovered, pressed)}>
          <Typography style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])}>
            {React.string(option.title)}
          </Typography>
        </NativeView>
      )}
    </Button.Render>
  }
}

let \"OptionCard" = OptionCardView.make

module YesNoQuestion = {
  type props = {question: string, value?: bool, onAnswer: bool => unit, testID?: string}

  @react.componentWithProps
  let make = ({question, ?value, onAnswer, ?testID}: props) => {
    let {translate: l} = Lingui.useLingui()
    let yes = l(Lingui.msg({message: "Yes", context: "Answer to a yes/no question"}))
    let no = l(Lingui.msg({message: "No", context: "Answer to a yes/no question"}))
    <NativeView style={Style.Array([Ui.gapSm])}>
      <Typography style={Style.Array([Ui.textSm, Ui.leadingSnug])}>
        {React.string(question)}
      </Typography>
      <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm])}>
        <NativeView style={Style.Array([Ui.flex1])}>
          <Button
            testID=?{testID->Option.map(id => `${id}:yes`)}
            label=yes
            accessibilityHint=question
            size=#small
            color={value === Some(true) ? #primary : #secondary}
            onPress={_ => onAnswer(true)}
          >
            <Button.Text>{React.string(yes)}</Button.Text>
          </Button>
        </NativeView>
        <NativeView style={Style.Array([Ui.flex1])}>
          <Button
            testID=?{testID->Option.map(id => `${id}:no`)}
            label=no
            accessibilityHint=question
            size=#small
            color={value === Some(false) ? #primary : #secondary}
            onPress={_ => onAnswer(false)}
          >
            <Button.Text>{React.string(no)}</Button.Text>
          </Button>
        </NativeView>
      </NativeView>
    </NativeView>
  }
}

module NciiQualificationView = {
  type props = {ncii: ReportState.nciiQualification, dispatch: ReportState.action => unit}

  @react.componentWithProps
  let make = ({ncii, dispatch}: props) => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let outcome = ReportState.getNciiQualificationOutcome(Some(ncii))
    <NativeView style={Style.Array([Ui.gapMd])}>
      <YesNoQuestion
        testID="report:ncii:isDepicted"
        question={l(
          Lingui.msgTag`Are you the person depicted, or an authorized representative acting on behalf of the person depicted?`,
        )}
        value=?ncii.isDepicted
        onAnswer={answer => dispatch(AnswerNciiQuestion({question: #isDepicted, answer}))}
      />
      {if outcome === Some(#externalForm) {
        <Link.Render
          to={Link.Path(ReportConstants.\"NCII_FORM")}
          label={l(
            Lingui.msg({
              message: "Submit your report through the Report non-consensual intimate imagery (NCII) form",
              context: "english-only-resource",
            }),
          )}
        >
          {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
            <NativeView
              style={Style.Array([
                Ui.flexRow,
                Ui.alignCenter,
                Ui.wFull,
                Ui.pxMd,
                Ui.pySm,
                Ui.roundedSm,
                Ui.border,
                borderForInteraction(theme, hovered, pressed),
              ])}
            >
              <Typography style={Style.Array([Ui.flex1, Ui.italic, Ui.leadingSnug])}>
                {React.string(
                  l(
                    Lingui.msg({
                      message: "Please submit your report through the Report non-consensual intimate imagery (NCII) form.",
                      context: "english-only-resource",
                    }),
                  ),
                )}
              </Typography>
              {React.jsx(
                SvgIconSquare.\"SquareArrowTopRight_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown("sm"),
                  "fill": JsValue.toUnknown(theme.atoms.text->Ui.color),
                },
              )}
            </NativeView>
          )}
        </Link.Render>
      } else {
        React.null
      }}
    </NativeView>
  }
}

let \"NciiQualification" = NciiQualificationView.make

module OptionCardSkeletonView = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Ui.wFull,
        Ui.roundedSm,
        Ui.border,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(dict{"height": JsValue.toUnknown(55)}),
      ])}
    />
  }
}

let \"OptionCardSkeleton" = OptionCardSkeletonView.make

module LabelerCardView = {
  type props = {labeler: ProfileModeration.labeler, onSelect?: ProfileModeration.labeler => unit}

  @react.componentWithProps
  let make = ({labeler, ?onSelect}: props) => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let onPress = React.useCallback2(
      _ => onSelect->Option.forEach(select => select(labeler)),
      (onSelect, labeler),
    )
    let creator = ProfileModeration.labelerCreator(labeler)
    let title = Moderation.getLabelingServiceTitle({
      displayName: ProfileModeration.displayName(creator)->Nullable.fromOption,
      handle: ProfileModeration.handle(creator),
    })
    <Button.Render
      testID={`report:labeler:${ProfileModeration.handle(creator)}`}
      label={l(Lingui.msgTag`Send report to ${Lingui.Text(title)}`)}
      onPress
      disabled={Option.isNone(onSelect)}
    >
      {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
        <NativeView
          style={Style.Array([
            Ui.wFull,
            Ui.pSm,
            Ui.flexRow,
            Ui.alignCenter,
            Ui.gapSm,
            Ui.roundedMd,
            Ui.border,
            Style.Object(theme.atoms.bg_contrast_25),
            borderForInteraction(theme, hovered, pressed),
          ])}
        >
          <UserAvatar
            kind=#labeler
            size=36.
            avatar=?{ProfileModeration.avatar(creator)->ReactElements.optionalNullProp}
          />
          <NativeView style={Style.Array([Ui.flex1])}>
            <Typography style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])}>
              {React.string(title)}
            </Typography>
            <Typography
              style={Style.Array([
                Ui.textSm,
                Ui.leadingSnug,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {React.string(
                l(
                  Lingui.msgTag`By ${Lingui.Text(
                    Handles.sanitizeHandle(ProfileModeration.handle(creator), Some("@"), None),
                  )}`,
                ),
              )}
            </Typography>
          </NativeView>
        </NativeView>
      )}
    </Button.Render>
  }
}

let \"LabelerCard" = LabelerCardView.make
