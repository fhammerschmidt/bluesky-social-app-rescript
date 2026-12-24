module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// Cuts by grapheme, not UTF-16 code unit.
let truncateOption = text => {
  let graphemes = Bindings.Grapheme.split(text)->Array.fromIterable
  graphemes->Array.length <= PollState.pollOptionMaxGraphemes
    ? text
    : graphemes->Array.slice(~start=0, ~end=PollState.pollOptionMaxGraphemes)->Array.join("")
}

module PollOptionRow = {
  type props = {
    option: PollState.pollOptionDraft,
    position: int,
    canRemove: bool,
    dragHandle: React.element,
    textColor: option<string>,
    autoFocus: bool,
    onChangeText: string => unit,
    onRemove: unit => unit,
    onMove: int => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    onMeasure: float => unit,
  }

  let make = React.component((
    {
      option,
      position,
      canRemove,
      dragHandle,
      textColor,
      autoFocus,
      onChangeText,
      onRemove,
      onMove,
      onFocus,
      onBlur,
      onMeasure,
    }: props,
  ) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let remaining = PollState.pollOptionMaxGraphemes - Bindings.Grapheme.count(option.text)
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapXs,
        RescriptUi.pyXs,
        Style.Object(t.atoms.bg),
      ])}
      onLayout={(e: Bindings.NativeEvents.sizeEvent) =>
        onMeasure(Math.ceil(e.nativeEvent["layout"].height))}
    >
      {AddMembersFlowUi.isWeb
        ? <Bindings.NativeView testID={`pollOptionReorder-${Int.toString(position)}`}>
            {dragHandle}
          </Bindings.NativeView>
        : <Bindings.NativeView.ReorderHandle
            testID={`pollOptionReorder-${Int.toString(position)}`}
            accessible=true
            accessibilityLabel={l(Lingui.msgTag`Reorder option ${Number(Int.toFloat(position))}`)}
            accessibilityHint={l(Lingui.msgTag`Changes where this option appears in the poll`)}
            accessibilityActions={[
              {name: #moveUp, label: l(Lingui.msgTag`Move up`)},
              {name: #moveDown, label: l(Lingui.msgTag`Move down`)},
            ]}
            onAccessibilityAction={e => {
              if e.nativeEvent["actionName"] == "moveUp" {
                onMove(-1)
              }
              if e.nativeEvent["actionName"] == "moveDown" {
                onMove(1)
              }
            }}
          >
            {dragHandle}
          </Bindings.NativeView.ReorderHandle>}
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
        <PollEditorUi.FieldRoot>
          <PollEditorUi.FieldInput
            testID={`pollOptionInput-${Int.toString(position)}`}
            label={l(Lingui.msgTag`Poll option ${Number(Int.toFloat(position))}`)}
            placeholder={l(Lingui.msgTag`Option ${Number(Int.toFloat(position))}`)}
            value=option.text
            style={textColor->Option.mapOr(Style.Undefined, color => Style.Object(
              dict{"color": Bindings.JsValue.toUnknown(color)},
            ))}
            autoFocus
            onChangeText={text => onChangeText(truncateOption(text))}
            onFocus
            onBlur
            onKeyPress={AddMembersFlowUi.isWeb
              ? Some(
                  e => {
                    let {nativeEvent} = e
                    if (
                      !Ime.isIMEComposing(Bindings.JsValue.toUnknown(nativeEvent)) &&
                      AltTextUi.key(nativeEvent) == "Enter" &&
                      (Bindings.JsValue.isTruthy(AltTextUi.metaKey(nativeEvent)) ||
                      Bindings.JsValue.isTruthy(AltTextUi.ctrlKey(nativeEvent)))
                    ) {
                      Bindings.EventEmitter3.emitEmpty(
                        TextInputWebEmitter.textInputWebEmitter,
                        "publish",
                      )->ignore
                    }
                  },
                )
              : None}
          />
          {option.text->String.length > 0
            ? <PollEditorUi.SuffixText
                label={Lingui.pluralText(
                  Int.toFloat(remaining),
                  {one: "# character left", other: "# characters left"},
                )}
                style={Style.Array([
                  Style.Object(RescriptUi.textContrastLow(t.atoms)),
                  Style.Object(dict{"fontVariant": Bindings.JsValue.toUnknown(["tabular-nums"])}),
                ])}
              >
                {React.int(remaining)}
              </PollEditorUi.SuffixText>
            : Bindings.ReactElements.falseNode}
        </PollEditorUi.FieldRoot>
      </Bindings.NativeView>
      {canRemove
        ? <PollEditorUi.RoundButton
            testID={`removePollOptionBtn-${Int.toString(position)}`}
            label={l(Lingui.msgTag`Remove option ${Number(Int.toFloat(position))}`)}
            size=#small
            color=#secondary
            variant=#ghost
            shape=#round
            onPress=onRemove
          >
            <PollEditorUi.ButtonIcon icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} />
          </PollEditorUi.RoundButton>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  })
}

type props = {
  poll: PollState.pollDraft,
  hasQuestion: bool,
  questionErrorKey?: float,
  onErrorShown?: Bindings.NativeView.node => unit,
  onAddOption: unit => unit,
  onRemoveOption: string => unit,
  onChangeOption: (string, string) => unit,
  onReorderOptions: array<string> => unit,
  onChangeEnd: PollState.pollEnd => unit,
  onChangeTheme: PollThemes.theme => unit,
  onRemove: unit => unit,
  onFocus?: unit => unit,
}

type themeButton = {bg: string, bgPressed: string}

let \"PollEditor" = React.component((
  {
    poll,
    hasQuestion,
    ?questionErrorKey,
    ?onErrorShown,
    onAddOption,
    onRemoveOption,
    onChangeOption,
    onReorderOptions,
    onChangeEnd,
    onChangeTheme,
    onRemove,
    ?onFocus,
  }: props,
) => {
  let questionErrorKey = questionErrorKey->Option.getOr(0.)
  let t = RescriptUi.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let removePromptControl = DraftUi.usePromptControl()
  let durationControl = BadgeUi.useDialogControl()
  let hasEndPassed = UseHasPollEndPassed.useHasPollEndPassed(Nullable.Value(poll.end))
  let isLight = RescriptUi.themeName(t) == "light"
  let themeColors = PollThemes.getPollThemeColors(Some(poll.theme :> string))
  let themeLine =
    themeColors->Option.map(colors => PollThemes.getPollThemeShades(colors, isLight).line)
  let themeText =
    themeLine->Option.map(line =>
      PollThemes.withContrast(
        line,
        RescriptUi.backgroundColor(RescriptUi.bgContrast50(t.atoms)),
        None,
      )
    )
  let themeButton = switch (themeColors, themeLine) {
  | (Some(colors), Some(_)) =>
    Some({
      bg: isLight
        ? colors.buttonBg
        : PollThemes.compositeColor(colors.strong, 0.2, RescriptUi.backgroundColor(t.atoms.bg)),
      bgPressed: isLight
        ? colors.buttonBgPressed
        : PollThemes.compositeColor(colors.strong, 0.28, RescriptUi.backgroundColor(t.atoms.bg)),
    })
  | _ => None
  }
  let themeButtonText = switch (themeButton, themeLine) {
  | (Some(button), Some(line)) => Some(PollThemes.withContrast(line, button.bg, None))
  | _ => None
  }
  let canAddOption = !(poll.options->Array.some(option => !PollState.hasVisibleText(option.text)))
  let themeAddOptionText = switch (themeButton, themeButtonText) {
  | (Some(button), Some(text)) =>
    Some(canAddOption ? text : PollThemes.compositeColor(text, 0.3, button.bg))
  | _ => None
  }
  let endLabel = Bindings.JsObject.hasProperty(poll.end, "duration")
    ? l(
        Lingui.msgTag`Poll ends in ${Text(
          PollDurationDialog.formatPollDuration(PollDurationDialog.durationField(poll.end)),
        )}`,
      )
    : l(
        Lingui.msgTag`Poll ends ${Text(
          PollEditorUi.formatDateTime(
            i18n,
            PollDurationDialog.endsAtField(poll.end),
            {dateStyle: #medium, timeStyle: #short},
          ),
        )}`,
      )
  let {screenReaderEnabled} = PollEditorUi.useA11y()
  let canRemoveOption = poll.options->Array.length > PollState.pollMinOptions
  let (knownOptionIds, setKnownOptionIds) = Bindings.ReactState.useLazySetState(() =>
    poll.options->Array.map(option => option.id)->Set.fromArray
  )
  let (autoFocusId, setAutoFocusId) = Bindings.ReactState.OptionalString.useLazyState(() =>
    hasQuestion ? poll.options[0]->Option.map(option => option.id) : None
  )
  switch poll.options->Array.find(option => !(knownOptionIds->Set.has(option.id))) {
  | Some(addedOption) =>
    setKnownOptionIds(poll.options->Array.map(option => option.id)->Set.fromArray)
    setAutoFocusId(Set(addedOption.id))
  | None => ()
  }
  let (focusedOptionId, setFocusedOptionId) = Bindings.ReactState.NullString.useState(Null.null)
  let (wasScreenReaderEnabled, setWasScreenReaderEnabled) = Bindings.ReactState.useBoolState(
    screenReaderEnabled,
  )
  if wasScreenReaderEnabled != screenReaderEnabled {
    setWasScreenReaderEnabled(screenReaderEnabled)
    setFocusedOptionId(Clear)
  }
  let focusedIndex =
    poll.options->Array.findIndex(option => focusedOptionId === Null.Value(option.id))
  let (rowHeights, setRowHeights) = Bindings.ReactState.useDictState(dict{})
  let measuredHeights =
    poll.options->Array.flatMap(option =>
      rowHeights->Dict.get(option.id)->Option.mapOr([], height => [height])
    )
  let rowHeight = measuredHeights->Array.length > 0 ? Math.maxMany(measuredHeights) : 56.
  let moveOption = (optionId, offset) => {
    let ids = poll.options->Array.map(option => option.id)
    let from = ids->Array.indexOf(optionId)
    let to = from + offset
    if to >= 0 && to < ids->Array.length {
      ids->Array.removeInPlace(from)
      ids->Array.splice(~start=to, ~remove=0, ~insert=[optionId])
      onReorderOptions(ids)
      Bindings.NativeApi.announceForAccessibility(
        l(Lingui.msgTag`Moved to position ${Number(Int.toFloat(to + 1))}`),
      )
    }
  }
  let renderOption = (option: PollState.pollOptionDraft, dragHandle) => {
    let index = poll.options->Array.indexOf(option)
    <PollOptionRow
      option
      position={index + 1}
      canRemove=canRemoveOption
      dragHandle
      textColor=themeText
      autoFocus={autoFocusId === Some(option.id)}
      onChangeText={text => onChangeOption(option.id, text)}
      onRemove={() => onRemoveOption(option.id)}
      onMove={offset => moveOption(option.id, offset)}
      onFocus={() => {
        setFocusedOptionId(Set(option.id))
        setAutoFocusId(Modify(id => id === Some(option.id) ? None : id))
        onFocus->Option.forEach(f => f())
      }}
      onBlur={() => setFocusedOptionId(Modify(id => id === Null.Value(option.id) ? Null.null : id))}
      onMeasure={height =>
        setRowHeights(prev =>
          prev->Dict.get(option.id) === Some(height)
            ? prev
            : Dict.fromArray(Array.concat(Dict.toArray(prev), [(option.id, height)]))
        )}
    />
  }
  let (mountErrorKey, _) = Bindings.ReactState.useFloatState(questionErrorKey)
  let hasQuestionError = questionErrorKey > mountErrorKey
  let error = if hasEndPassed {
    Some(l(Lingui.msgTag`This poll’s end time has passed. Choose a new one.`))
  } else if hasQuestionError && !hasQuestion {
    Some(l(Lingui.msgTag`Add a question to your poll.`))
  } else if !PollState.hasPollContent(poll) {
    None
  } else {
    let reached =
      focusedIndex != -1 ? poll.options->Array.slice(~start=0, ~end=focusedIndex) : poll.options
    reached->Array.some(option => !PollState.hasVisibleText(option.text))
      ? Some(l(Lingui.msgTag`Every poll option needs text.`))
      : None
  }
  let errorRef = React.useRef(Null.null)
  let revealError = React.useEffectEvent(message => {
    switch errorRef.current {
    | Null.Value(node) => onErrorShown->Option.forEach(f => f(node))
    | Null => ()
    }
    Bindings.NativeApi.announceForAccessibility(message)
  })
  React.useEffect3(() => {
    if hasQuestionError {
      revealError(l(Lingui.msgTag`Add a question to your poll.`))
    }
    None
  }, (hasQuestionError, questionErrorKey, l))
  // Match the existing React Compiler cache for the rich duration value.
  let richEndLabel = React.useMemo3(() =>
    Bindings.JsObject.hasProperty(poll.end, "duration")
      ? Lingui.transWithComponents(
          Lingui.msgTag`Poll ends in <0>${Text(
            PollDurationDialog.formatPollDuration(PollDurationDialog.durationField(poll.end)),
          )}</0>`,
          dict{
            "0": <RescriptUi.TextSlot
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text),
              ])}
            />,
          },
        )
      : Lingui.transWithComponents(
          Lingui.msgTag`Poll ends <0>${Text(
            PollEditorUi.formatDateTime(
              i18n,
              PollDurationDialog.endsAtField(poll.end),
              {dateStyle: #medium, timeStyle: #short},
            ),
          )}</0>`,
          dict{
            "0": <RescriptUi.TextSlot
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text),
              ])}
            />,
          },
        )
  , (i18n, poll.end, t.atoms.text))
  <Bindings.NativeView
    testID="pollEditor"
    style={Style.Array([
      RescriptUi.mtMd,
      RescriptUi.pMd,
      RescriptUi.gapSm,
      RescriptUi.roundedMd,
      RescriptUi.border,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <Bindings.NativeView
      style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.justifyBetween])}
    >
      <PollEditorUi.DurationButton
        testID="pollDurationBtn"
        label=endLabel
        accessibilityHint={l(Lingui.msgTag`Opens the poll duration picker`)}
        size=#tiny
        variant=#ghost
        color=#secondary
        style={Style.Object(dict{"marginLeft": Bindings.JsValue.toUnknown(-10.)})}
        onPress={() => BadgeUi.openDialog(durationControl)}
      >
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
        >
          {richEndLabel}
        </RescriptUi.Text>
        <PollEditorUi.ButtonIcon
          icon={SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded"} size=#xs
        />
      </PollEditorUi.DurationButton>
      <PollEditorUi.RoundButton
        testID="removePollBtn"
        label={l(Lingui.msgTag`Remove poll`)}
        size=#small
        color=#secondary
        shape=#round
        onPress={() =>
          PollState.hasPollContent(poll) ? BadgeUi.openDialog(removePromptControl) : onRemove()}
      >
        <PollEditorUi.ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
      </PollEditorUi.RoundButton>
    </Bindings.NativeView>
    <Bindings.NativeView
      style={Style.Object(
        dict{"marginVertical": Bindings.JsValue.toUnknown(-.RescriptUi.gap(RescriptUi.gapXs))},
      )}
    >
      {screenReaderEnabled
        ? poll.options
          ->Array.map(option =>
            <React.Fragment key=option.id>
              {renderOption(
                option,
                <Bindings.NativeView style={Style.Array([RescriptUi.pxSm, RescriptUi.pyMd])}>
                  {React.jsx(
                    SvgIconDotGrid.\"DotGrid2x3_Stroke2_Corner0_Rounded",
                    dict{
                      "size": Bindings.JsValue.toUnknown("lg"),
                      "fill": Bindings.JsValue.toUnknown(
                        RescriptUi.color(t.atoms.text_contrast_medium),
                      ),
                    },
                  )}
                </Bindings.NativeView>,
              )}
            </React.Fragment>
          )
          ->React.array
        : <PollEditorUi.SortableList
            data=poll.options
            keyExtractor={option => option.id}
            itemHeight=rowHeight
            onReorder={options => onReorderOptions(options->Array.map(option => option.id))}
            renderItem={(option, dragHandle) =>
              <Bindings.NativeView
                style={Style.Array([RescriptUi.flex1, Style.Object(t.atoms.bg)])}
              >
                <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.absolute,
                    Style.Object(
                      dict{
                        "top": Bindings.JsValue.toUnknown(0.),
                        "left": Bindings.JsValue.toUnknown(0.),
                        "right": Bindings.JsValue.toUnknown(0.),
                      },
                    ),
                  ])}
                >
                  {renderOption(option, dragHandle)}
                </Bindings.NativeView>
              </Bindings.NativeView>}
          />}
    </Bindings.NativeView>
    {poll.options->Array.length < PollState.pollMaxOptions
      ? <PollEditorUi.AddButton
          testID="addPollOptionBtn"
          label={l(Lingui.msgTag`Add poll option`)}
          size=#small
          color=#primary_subtle
          disabled={!canAddOption}
          style={themeButton->Option.mapOr(Style.Undefined, button => Style.Object(
            dict{"backgroundColor": Bindings.JsValue.toUnknown(button.bg)},
          ))}
          hoverStyle={switch themeButton {
          | None => Style.Undefined
          | Some(button) =>
            canAddOption
              ? Style.Object(dict{"backgroundColor": Bindings.JsValue.toUnknown(button.bgPressed)})
              : Style.False
          }}
          onPress=onAddOption
        >
          {switch themeAddOptionText {
          | Some(color) =>
            React.jsx(
              SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded",
              dict{
                "size": Bindings.JsValue.toUnknown("sm"),
                "fill": Bindings.JsValue.toUnknown(color),
              },
            )
          | None =>
            <PollEditorUi.ButtonIcon icon={SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded"} />
          }}
          <PollEditorUi.ButtonText
            style={themeAddOptionText->Option.mapOr(Style.Undefined, color => Style.Object(
              dict{"color": Bindings.JsValue.toUnknown(color)},
            ))}
          >
            {Lingui.trans(Lingui.msgTag`Add option`)}
          </PollEditorUi.ButtonText>
        </PollEditorUi.AddButton>
      : Bindings.ReactElements.falseNode}
    <PollColorBar value=poll.theme onChange=onChangeTheme />
    {switch error {
    | Some(error) =>
      <Bindings.NativeView.RefChildren ref=errorRef>
        <PollControlsUi.Admonition kind=#error>{React.string(error)}</PollControlsUi.Admonition>
      </Bindings.NativeView.RefChildren>
    | None => Bindings.ReactElements.undefined
    }}
    <PollDurationDialog control=durationControl end=poll.end onChangeEnd />
    <DraftUi.Prompt.Basic
      control=removePromptControl
      title={l(Lingui.msgTag`Remove poll?`)}
      description={l(
        Lingui.msgTag`This will remove the poll from your post. Your post text won’t be affected.`,
      )}
      confirmButtonCta={l(Lingui.msgTag`Remove poll`)}
      confirmButtonColor=#negative
      onConfirm=onRemove
    />
  </Bindings.NativeView>
})

let make = \"PollEditor"
