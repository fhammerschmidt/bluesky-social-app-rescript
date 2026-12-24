module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// 48pt content and 1pt border on each side, in all states.
let rowHeight = 50.
let rowHitSlop = RescriptUi.createHitslop(RescriptUi.gap(RescriptUi.gapSm) /. 2.)
let borderWidth = 1.
// CSS animation works in lazy chunks too, unlike UI-runtime worklets.
let fillGrow = {"from": {"width": "0%"}}

type colors = {line: string, mineFill: string, onMineFill: string, otherFill: string}

let usePollColors = theme => {
  let t = RescriptUi.useTheme()
  let isLight = RescriptUi.themeName(t) == "light"
  let themeColors = PollThemes.getPollThemeColors(theme)
  let shades = themeColors->Option.map(colors => PollThemes.getPollThemeShades(colors, isLight))
  {
    line: switch shades {
    | Some(shades) => shades.line
    | None => RescriptUi.contrast800(t.palette)
    },
    mineFill: switch shades {
    | Some(shades) => shades.fill
    | None => RescriptUi.contrast800(t.palette)
    },
    onMineFill: themeColors->Option.isSome
      ? RescriptUi.white(t.palette)
      : RescriptUi.backgroundColor(t.atoms.bg),
    otherFill: switch themeColors {
    | Some(colors) =>
      isLight
        ? colors.tint
        : PollThemes.compositeColor(colors.strong, 0.16, RescriptUi.backgroundColor(t.atoms.bg))
    | None => RescriptUi.backgroundColor(RescriptUi.bgContrast50(t.atoms))
    },
  }
}

let formatTimeLeft = msLeft => {
  let hoursLeft = Math.floor(msLeft /. (60. *. 60. *. 1000.))
  if hoursLeft >= 24. {
    let daysLeft = Math.floor(hoursLeft /. 24.)
    React.string(Lingui.pluralText(daysLeft, {one: "# day left", other: "# days left"}))
  } else if hoursLeft >= 1. {
    React.string(Lingui.pluralText(hoursLeft, {one: "# hour left", other: "# hours left"}))
  } else {
    Lingui.trans(Lingui.msgTag`Less than an hour left`)
  }
}

module ResultRow = {
  type props = {
    text: string,
    percent: float,
    percentLabel: string,
    isMine: bool,
    colors: colors,
    animate: bool,
  }

  let make = React.component(({text, percent, percentLabel, isMine, colors, animate}: props) => {
    let t = RescriptUi.useTheme()
    let (width, setWidth) = Bindings.ReactState.useFloatState(0.)
    let reducedMotion = Bindings.Reanimated.useReducedMotion()
    let renderContent = onFill => {
      let textColor = isMine
        ? (onFill ? colors.onMineFill : RescriptUi.color(t.atoms.text))
        : RescriptUi.color(t.atoms.text_contrast_medium)
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapMd,
          RescriptUi.plMd,
          RescriptUi.prLg,
          RescriptUi.pySm,
          Style.Object(
            dict{"minHeight": Bindings.JsValue.toUnknown(rowHeight -. borderWidth *. 2.)},
          ),
        ])}
      >
        <RescriptUi.Text
          emoji=true
          numberOfLines={2.}
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.textMd,
            isMine ? RescriptUi.fontSemiBold : Style.False,
            Style.Object(dict{"color": Bindings.JsValue.toUnknown(textColor)}),
            TextDirection.isRTLText(text) ? RescriptUi.textRight : Style.False,
          ])}
        >
          {React.string(text)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            isMine ? RescriptUi.fontBold : Style.False,
            Style.Object(
              dict{
                "color": Bindings.JsValue.toUnknown(isMine && !onFill ? colors.line : textColor),
                "fontVariant": Bindings.JsValue.toUnknown(["tabular-nums"]),
              },
            ),
          ])}
        >
          {React.string(percentLabel)}
        </RescriptUi.Text>
      </Bindings.NativeView>
    }
    <Bindings.NativeView
      onLayout={(e: Bindings.NativeEvents.sizeEvent) => setWidth(e.nativeEvent["layout"].width)}
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.overflowHidden,
        RescriptUi.roundedMd,
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms.border_contrast_low),
        Style.Object(dict{"borderWidth": Bindings.JsValue.toUnknown(borderWidth)}),
      ])}
    >
      {renderContent(false)}
      <Bindings.Reanimated.View
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.overflowHidden,
          Style.Object(
            dict{
              "top": Bindings.JsValue.toUnknown(0.),
              "bottom": Bindings.JsValue.toUnknown(0.),
              "left": Bindings.JsValue.toUnknown(0.),
              "width": Bindings.JsValue.toUnknown(`${Bindings.JsValue.toString(percent)}%`),
              "backgroundColor": Bindings.JsValue.toUnknown(
                isMine ? colors.mineFill : colors.otherFill,
              ),
            },
          ),
          animate && !reducedMotion
            ? Style.Object(
                dict{
                  "animationName": Bindings.JsValue.toUnknown(fillGrow),
                  "animationDuration": Bindings.JsValue.toUnknown("600ms"),
                  "animationTimingFunction": Bindings.JsValue.toUnknown("ease-out"),
                },
              )
            : Style.False,
        ])}
      >
        <Bindings.NativeView
          style={Style.Object(
            dict{"width": Bindings.JsValue.toUnknown(Math.max(0., width -. borderWidth *. 2.))},
          )}
        >
          {renderContent(true)}
        </Bindings.NativeView>
      </Bindings.Reanimated.View>
    </Bindings.NativeView>
  })
}

type props = {
  poll: PollViewTypes.t,
  isVotePending?: bool,
  onVote?: float => unit,
  onClosePoll?: unit => unit,
}

let \"PollCard" = React.component(({poll, ?isVotePending, ?onVote, ?onClosePoll}: props) => {
  let isVotePending = isVotePending->Option.getOr(false)
  let t = RescriptUi.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let closePromptControl = DraftUi.usePromptControl()
  let msLeft = Bindings.JsDate.parse(poll.endsAt) -. Date.now()
  let isEnded = Bindings.JsValue.isTruthy(poll.closedAt) || msLeft <= 0.
  PollCardUi.useTickEveryMinute(!isEnded)->ignore
  let votedOption = poll.viewer.votedOption
  let canVote = votedOption->Option.isNone && !isEnded && !poll.viewer.isCreator
  let formattedVotes = TopicPickerUi.formatCount(i18n, poll.totalVotes)
  let percents =
    poll.options->Array.map(option => option.voteCount)->PollVotePercentages.getVotePercents
  let (justVoted, setJustVoted) = Bindings.ReactState.useBoolState(false)
  let colors = usePollColors(poll.theme)
  <Bindings.NativeView testID="pollCard" style={Style.Array([RescriptUi.gapMd])}>
    <PollCardUi.Group
      kind=#radio
      label={l(Lingui.msgTag`Poll options`)}
      disabled={!canVote || isVotePending}
      values={votedOption->Option.mapOr([], option => [Bindings.JsValue.toString(option)])}
      onChange={values => {
        setJustVoted(true)
        onVote->Option.forEach(f =>
          f(
            switch values[0] {
            | Some(value) => Bindings.JsValue.toNumber(value)
            | None => Float.Constants.nan
            },
          )
        )
      }}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        {poll.options
        ->Array.mapWithIndex((option, i) => {
          // getVotePercents has one output for every input option.
          let percent = percents->Array.getUnsafe(i)
          let percentLabel = Lingui.numberPercent(i18n, percent /. 100., {style: #percent})
          let key = Bindings.JsValue.toString(option.index)
          <PollCardUi.Item
            key
            name=key
            hitSlop=rowHitSlop
            label={canVote
              ? l(Lingui.msgTag`Vote for ${Text(option.text)}`)
              : l(
                  Lingui.msg({
                    message: Lingui.pluralText(
                      option.voteCount,
                      {
                        one: `${option.text}, ${percentLabel}, # vote`,
                        other: `${option.text}, ${percentLabel}, # votes`,
                      },
                    ),
                    comment: "Poll option, its share of the votes, and its vote count, e.g. “Dogs, 42%, 389 votes”",
                  }),
                )}
          >
            {({focused}) =>
              canVote
                ? <Bindings.NativeView
                    style={Style.Array([
                      RescriptUi.flex1,
                      RescriptUi.flexRow,
                      RescriptUi.alignCenter,
                      RescriptUi.pxMd,
                      RescriptUi.pySm,
                      RescriptUi.roundedMd,
                      Style.Object(t.atoms.bg),
                      Style.Object(
                        dict{
                          "minHeight": Bindings.JsValue.toUnknown(rowHeight),
                          "borderWidth": Bindings.JsValue.toUnknown(borderWidth),
                          "borderColor": Bindings.JsValue.toUnknown(colors.line),
                        },
                      ),
                      focused
                        ? Style.Object(
                            dict{
                              "backgroundColor": Bindings.JsValue.toUnknown(
                                RescriptUi.primary25(t.palette),
                              ),
                              "borderColor": Bindings.JsValue.toUnknown(t.palette.primary_500),
                            },
                          )
                        : Style.False,
                    ])}
                  >
                    <RescriptUi.Text
                      emoji=true
                      numberOfLines={2.}
                      style={Style.Array([
                        RescriptUi.flex1,
                        RescriptUi.textMd,
                        RescriptUi.fontSemiBold,
                        Style.Object(dict{"color": Bindings.JsValue.toUnknown(colors.line)}),
                        TextDirection.isRTLText(option.text) ? RescriptUi.textRight : Style.False,
                      ])}
                    >
                      {React.string(option.text)}
                    </RescriptUi.Text>
                  </Bindings.NativeView>
                : <ResultRow
                    text=option.text
                    percent
                    percentLabel
                    isMine={Some(option.index) === votedOption}
                    colors
                    animate={justVoted && votedOption->Option.isSome}
                  />}
          </PollCardUi.Item>
        })
        ->React.array}
      </Bindings.NativeView>
    </PollCardUi.Group>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.flexWrap,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.gapSm,
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flexShrink,
          RescriptUi.textSm,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
      >
        {React.string(
          Lingui.pluralText(
            poll.totalVotes,
            {one: `${formattedVotes} vote`, other: `${formattedVotes} votes`},
          ),
        )}
        {React.string(" · ")}
        {isEnded ? Lingui.trans(Lingui.msgTag`Final results`) : formatTimeLeft(msLeft)}
      </RescriptUi.Text>
      {if poll.viewer.isCreator && !isEnded {
        switch onClosePoll {
        | Some(_) =>
          <PollEditorUi.DurationButton
            testID="closePollBtn"
            label={l(Lingui.msgTag`Close poll`)}
            accessibilityHint={l(Lingui.msgTag`Ends voting now and shows the final results`)}
            size=#tiny
            variant=#ghost
            color=#secondary
            style={Style.Object(dict{"marginHorizontal": Bindings.JsValue.toUnknown(-10.)})}
            onPress={() => BadgeUi.openDialog(closePromptControl)}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Close poll`)}</BadgeUi.ButtonText>
          </PollEditorUi.DurationButton>
        | None => Bindings.ReactElements.undefined
        }
      } else {
        Bindings.ReactElements.falseNode
      }}
    </Bindings.NativeView>
    <DraftUi.Prompt.Basic
      control=closePromptControl
      title={l(Lingui.msgTag`Close poll?`)}
      description={l(
        Lingui.msgTag`No one will be able to vote once it’s closed. Everyone will be able to see the final results.`,
      )}
      confirmButtonCta={l(Lingui.msgTag`Close poll`)}
      confirmButtonColor=#negative
      onConfirm={() => onClosePoll->Option.forEach(f => f())}
    />
  </Bindings.NativeView>
})

let make = \"PollCard"
