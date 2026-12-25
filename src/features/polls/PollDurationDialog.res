module Style = NativeStyle
module Lingui = Bindings.Lingui

let custom = "custom"

let formatPollDuration = duration =>
  duration < PollState.day
    ? Lingui.pluralText(duration /. PollState.hour, {one: "# hour", other: "# hours"})
    : Lingui.pluralText(duration /. PollState.day, {one: "# day", other: "# days"})

// PollEnd is a discriminated property-presence union at the TS boundary.
@get external durationField: PollState.pollEnd => float = "duration"
@get external endsAtField: PollState.pollEnd => string = "endsAt"

module Inner = {
  type props = {
    control: BadgeUi.dialogControl,
    initialEnd: PollState.pollEnd,
    onChangeEnd: PollState.pollEnd => unit,
  }

  let make = React.component(({control, initialEnd, onChangeEnd}: props) => {
    let {translate: l} = Lingui.useLingui()
    let (openedAt, _) = React.useState(() => Date.now())
    // Fixed at mount, rounded up to the next whole minute.
    let earliest = Math.floor(openedAt /. PollState.minute) *. PollState.minute +. PollState.minute
    let (isCustom, setIsCustom) = ReactState.useBoolState(
      JsObject.hasProperty(initialEnd, "endsAt"),
    )
    let (duration, setDuration) = ReactState.useFloatState(
      JsObject.hasProperty(initialEnd, "duration")
        ? durationField(initialEnd)
        : PollState.pollDefaultDuration,
    )
    let (pickedDate, setPickedDate) = ReactState.useLazyOptionalDateState(() =>
      JsObject.hasProperty(initialEnd, "endsAt")
        ? Some(
            Date.fromTime(
              Math.max(Date.getTime(Date.fromString(endsAtField(initialEnd))), earliest),
            ),
          )
        : None
    )
    let customDate = switch pickedDate {
    | Some(date) => date
    | None =>
      Date.fromTime(Math.ceil((openedAt +. duration) /. PollState.minute) *. PollState.minute)
    }
    let (customError, setCustomError) = ReactState.useOptionalVariantState(None)
    let closeWithEnd = end => BadgeUi.closeThen(control, () => onChangeEnd(end))
    let onDone = () =>
      if isCustom {
        if customError !== Some(#skipped) {
          if Date.getTime(customDate) <= Date.now() {
            setCustomError(Some(#past))
          } else {
            closeWithEnd({endsAt: Date.toISOString(customDate)})
          }
        }
      } else {
        closeWithEnd({duration: duration})
      }
    <LanguagePickerUi.ScrollableInner
      label={l(Lingui.msgTag`Poll duration`)}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400.)}))}
    >
      <NativeView style={Style.Array([RescriptUi.gapLg])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textXl, RescriptUi.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Poll duration`)}
        </RescriptUi.Text>
        <SettingsScreenUi.Toggle.Group
          kind=#radio
          label={l(Lingui.msgTag`Poll duration`)}
          values={[isCustom ? custom : JsValue.toString(duration)]}
          onChange={values => {
            setCustomError(None)
            switch values[0] {
            | Some(value) if value == custom => setIsCustom(true)
            | Some(value) =>
              setIsCustom(false)
              setDuration(JsValue.toNumber(value))
            | None =>
              setIsCustom(false)
              setDuration(Float.Constants.nan)
            }
          }}
        >
          <NativeView style={Style.Array([RescriptUi.gapSm])}>
            {PollState.pollDurations
            ->Array.map(option => {
              let label = formatPollDuration(option)
              let value = JsValue.toString(option)
              <PollControlsUi.RadioItem key=value highlightRow=true name=value label>
                {({selected}) => <InviteLinkUi.RadioWithLabel label selected />}
              </PollControlsUi.RadioItem>
            })
            ->React.array}
            <PollControlsUi.RadioItem
              highlightRow=true name=custom label={l(Lingui.msgTag`Custom date and time`)}
            >
              {({selected}) =>
                <InviteLinkUi.RadioWithLabel
                  label={l(Lingui.msgTag`Custom date and time`)} selected
                />}
            </PollControlsUi.RadioItem>
          </NativeView>
        </SettingsScreenUi.Toggle.Group>
        {isCustom
          ? <EndDatePicker
              value=customDate
              onChange={(date, options) => {
                setPickedDate(date)
                let skipped = options->Option.flatMap(({?skipped}) => skipped)->Option.getOr(false)
                setCustomError(
                  skipped ? Some(#skipped) : Date.getTime(date) <= Date.now() ? Some(#past) : None,
                )
              }}
              minimumDate={Date.fromTime(earliest)}
            />
          : ReactElements.falseNode}
        {customError === Some(#past)
          ? <PollControlsUi.Admonition kind=#error>
              {Lingui.trans(Lingui.msgTag`Choose a time in the future.`)}
            </PollControlsUi.Admonition>
          : ReactElements.falseNode}
        {customError === Some(#skipped)
          ? <PollControlsUi.Admonition kind=#error>
              {Lingui.trans(
                Lingui.msgTag`That time doesn’t exist in your time zone because of a clock change. Choose another time.`,
              )}
            </PollControlsUi.Admonition>
          : ReactElements.falseNode}
        <PollControlsUi.SaveButton
          testID="pollDurationDoneBtn"
          label={l(Lingui.msgTag`Save poll duration`)}
          size=#large
          color=#primary
          onPress=onDone
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Done`)}</BadgeUi.ButtonText>
        </PollControlsUi.SaveButton>
      </NativeView>
      <NuxDialogUi.Close />
    </LanguagePickerUi.ScrollableInner>
  })
}

type props = {
  control: BadgeUi.dialogControl,
  end: PollState.pollEnd,
  onChangeEnd: PollState.pollEnd => unit,
}

let \"PollDurationDialog" = React.component(({control, end, onChangeEnd}: props) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <NuxDialogUi.Handle />
    <Inner control initialEnd=end onChangeEnd />
  </BadgeUi.DialogOuter>
)

let make = \"PollDurationDialog"
