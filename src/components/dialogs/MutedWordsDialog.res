module Ui = RescriptUi
module Style = NativeStyle

type duration = [#forever | #"24_hours" | #"7_days" | #"30_days"]
type target = [#content | #tag]
let oneDay = 24.0 * 60.0 * 60.0 * 1000.0
let foreverValues = ["forever"]
let dayValues = ["24_hours"]
let weekValues = ["7_days"]
let monthValues = ["30_days"]
let contentValues = ["content"]
let tagValues = ["tag"]

let durationValues = (duration: duration) =>
  switch duration {
  | #forever => foreverValues
  | #"24_hours" => dayValues
  | #"7_days" => weekValues
  | #"30_days" => monthValues
  }

let durationFromValues = values =>
  switch values[0] {
  | Some("24_hours") => #"24_hours"
  | Some("7_days") => #"7_days"
  | Some("30_days") => #"30_days"
  | _ => #forever
  }

let targetValues = (target: target) => target === #content ? contentValues : tagValues

let expiry = (now, duration: duration) => {
  let days = switch duration {
  | #forever => None
  | #"24_hours" => Some(1.0)
  | #"7_days" => Some(7.0)
  | #"30_days" => Some(30.0)
  }
  days->Option.map(days =>
    RescriptAtproto.Syntax.toDatetimeString(Date.fromTime(now + days * oneDay))
  )
}

let surfaces = (target: target) => target === #content ? ["tag", "content"] : ["tag"]
type errorDetails = {message: string}
@module("#/logger") @scope("logger") external logError: (string, errorDetails) => unit = "error"

module TargetToggle = {
  @react.component
  let make = (~children) => {
    let theme = Ui.useTheme()
    let {hovered, focused, selected, disabled} = ToggleItem.useItemContext()
    let {gtMobile} = Ui.useBreakpoints()
    <NativeView
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.justifyBetween,
        Ui.gapXs,
        Ui.flex1,
        Ui.pySm,
        Ui.pxSm,
        gtMobile ? Ui.pxMd : Style.False,
        Ui.roundedSm,
        Style.Object(theme.atoms.bg_contrast_25),
        hovered || focused ? Style.Object(Ui.bgContrast50(theme.atoms)) : Style.False,
        selected
          ? Style.Array([
              Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)}),
            ])
          : Style.False,
        disabled ? Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}) : Style.False,
      ])}
    >
      {children}
    </NativeView>
  }
}

module RadioOption = {
  @react.component
  let make = (~label, ~name, ~text, ~icon=?) => {
    let row =
      <NativeView style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
        {React.jsx(ToggleChoice.\"Radio", {})}
        {React.jsx(
          ToggleChoice.\"LabelText",
          {style: Style.Array([Ui.flex1, Ui.leadingTight]), children: React.string(text)},
        )}
      </NativeView>
    let children = switch icon {
    | Some(icon) =>
      <TargetToggle>
        {row}
        {React.jsx(icon, dict{"size": JsValue.toUnknown("sm")})}
      </TargetToggle>
    | None => <TargetToggle>{row}</TargetToggle>
    }
    React.jsx(
      ToggleItem.make,
      {
        label,
        name,
        style: Style.Array([Ui.flex1]),
        children: ReactElements.RenderChild.node(children),
      },
    )
  }
}

let labelStyle = theme => Style.Array([
  Ui.pbXs,
  Ui.textSm,
  Ui.fontSemiBold,
  Style.Object(theme.AlfSdk.atoms.text_contrast_medium),
])

let rowStyle = Style.Array([Ui.flex1, Ui.flexRow, Ui.justifyStart, Ui.alignCenter, Ui.gapSm])

let detailStyle = theme => Style.Array([
  Ui.textXs,
  Ui.leadingSnug,
  Style.Object(theme.AlfSdk.atoms.text_contrast_medium),
])

// Native and web menu trigger render-props forward real platform host fields
// to the original text control, including its ref and accessibility props.
external nativeText: MenuTypes.nativeTriggerHostProps => Typography.props = "%identity"
external webText: MenuTypes.webTriggerHostProps => Typography.props = "%identity"

let renewTrigger = (trigger, theme, text) => {
  let props = switch trigger {
  | MenuTypes.Native({props}) => nativeText(props)
  | Web({props}) => webText(props)
  }
  React.jsx(
    Typography.make,
    ObjectSpread.copyUpdate(props, (): Typography.props => {
      style: Style.Array([
        Ui.textXs,
        Ui.leadingSnug,
        Ui.fontSemiBold,
        Style.Object(dict{"color": JsValue.toUnknown(theme.AlfSdk.palette.primary_500)}),
      ]),
      children: React.string(text),
    }),
  )
}

module MutedWordRow = {
  type props = {word: SdkModerationTypes.mutedWord, style?: Style.t}

  @react.componentWithProps
  let make = ({word, ?style}: props) => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let removeMutation = PreferenceMutations.useRemoveMutedWordMutation()
    let isPending = ReactQuery.variablePendingObserved(removeMutation)
    let removeMutedWord = ReactQuery.variableMutateAsyncObserved(removeMutation)
    let updateMutedWord =
      PreferenceMutations.useUpdateMutedWordMutation()->ReactQuery.variableMutateAsyncObserved
    let control = Prompt.usePromptControl()
    let expiryDate = switch word.expiresAt {
    | Some(date) if date !== "" => Some(Date.fromString(date))
    | _ => None
    }
    let isExpired = expiryDate->Option.mapOr(false, date => DateFns.isBefore(date, Date.make()))
    let formatDistance = Dates.useFormatDistance()
    let remove = React.useCallback3(async _ => {
      DialogTypes.closeControl(control)
      removeMutedWord(word)->ignore
    }, (removeMutedWord, word, control))
    let renew = duration => {
      let expiresAt = duration === #forever ? None : expiry(Date.now(), duration)
      updateMutedWord(ObjectSpread.copyUpdate(word, () => {"expiresAt": expiresAt}))->ignore
    }
    let excludeFollowing = word.actorTarget === Some("exclude-following")
    let detailsStyle = detailStyle(theme)
    let wordDescription = if word.targets->Array.includes("content") {
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(
            React.string(word.value),
          )} <0>in <1>text & tags</1></0>`,
          comment: "Pattern: {wordValue} in text, tags",
        }),
        dict{
          "0": <Typography
            style={Style.Array([Ui.fontNormal, Style.Object(theme.atoms.text_contrast_medium)])}
          />,
          "1": <Typography
            style={Style.Array([Ui.fontSemiBold, Style.Object(theme.atoms.text_contrast_medium)])}
          />,
        },
      )
    } else {
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`${Lingui.Element(
            React.string(word.value),
          )} <0>in <1>tags</1></0>`,
          comment: "Pattern: {wordValue} in tags",
        }),
        dict{
          "0": <Typography
            style={Style.Array([Ui.fontNormal, Style.Object(theme.atoms.text_contrast_medium)])}
          />,
          "1": <Typography
            style={Style.Array([Ui.fontSemiBold, Style.Object(theme.atoms.text_contrast_medium)])}
          />,
        },
      )
    }
    <>
      <Prompt.BasicView
        control
        title={l(Lingui.msgTag`Are you sure?`)}
        description={l(
          Lingui.msgTag`This will delete "${Lingui.Text(
            word.value,
          )}" from your muted words. You can always add it back later.`,
        )}
        onConfirm=remove
        confirmButtonCta={l(Lingui.msgTag`Remove`)}
        confirmButtonColor=#negative
      />
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.justifyBetween,
          Ui.pyMd,
          Ui.pxLg,
          Ui.roundedMd,
          Ui.gapMd,
          style->Option.getOr(Style.Undefined),
        ])}
      >
        <NativeView style={Style.Array([Ui.flex1, Ui.gapXs])}>
          <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
            <Typography
              style={Style.Array([
                Ui.flex1,
                Ui.leadingSnug,
                Ui.fontSemiBold,
                Ui.web(
                  Style.Object(
                    dict{
                      "overflowWrap": JsValue.toUnknown("break-word"),
                      "wordBreak": JsValue.toUnknown("break-word"),
                    },
                  ),
                ),
              ])}
            >
              {wordDescription}
            </Typography>
          </NativeView>
          {if expiryDate->Option.isSome || excludeFollowing {
            <NativeView style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, Ui.flexWrap])}>
              {switch expiryDate {
              | Some(_) if isExpired =>
                <>
                  <Typography style=detailsStyle>
                    {React.string(l(Lingui.msgTag`Expired`))}
                  </Typography>
                  <Typography style=detailsStyle>{React.string(" · ")}</Typography>
                  <Menu.RootView>
                    <Menu.TriggerView label={l(Lingui.msgTag`Renew mute word`)}>
                      {trigger => renewTrigger(trigger, theme, l(Lingui.msgTag`Renew`))}
                    </Menu.TriggerView>
                    <Menu.OuterView>
                      <Menu.LabelTextView>
                        {React.string(l(Lingui.msgTag`Renew duration`))}
                      </Menu.LabelTextView>
                      <Menu.GroupView>
                        <Menu.ItemView
                          label={l(Lingui.msgTag`24 hours`)} onPress={_ => renew(#"24_hours")}
                        >
                          <Menu.ItemTextView>
                            {React.string(l(Lingui.msgTag`24 hours`))}
                          </Menu.ItemTextView>
                        </Menu.ItemView>
                        <Menu.ItemView
                          label={l(Lingui.msgTag`7 days`)} onPress={_ => renew(#"7_days")}
                        >
                          <Menu.ItemTextView>
                            {React.string(l(Lingui.msgTag`7 days`))}
                          </Menu.ItemTextView>
                        </Menu.ItemView>
                        <Menu.ItemView
                          label={l(Lingui.msgTag`30 days`)} onPress={_ => renew(#"30_days")}
                        >
                          <Menu.ItemTextView>
                            {React.string(l(Lingui.msgTag`30 days`))}
                          </Menu.ItemTextView>
                        </Menu.ItemView>
                        <Menu.ItemView
                          label={l(Lingui.msgTag`Forever`)} onPress={_ => renew(#forever)}
                        >
                          <Menu.ItemTextView>
                            {React.string(l(Lingui.msgTag`Forever`))}
                          </Menu.ItemTextView>
                        </Menu.ItemView>
                      </Menu.GroupView>
                    </Menu.OuterView>
                  </Menu.RootView>
                </>
              | Some(date) =>
                <Typography style=detailsStyle>
                  {React.string(
                    l(
                      Lingui.msgTag`Expires ${Lingui.Text(
                        formatDistance(date, Date.make(), {addSuffix: true}),
                      )}`,
                    ),
                  )}
                </Typography>
              | None => ReactElements.undefined
              }}
              {excludeFollowing
                ? <Typography style=detailsStyle>
                    {React.string(expiryDate->Option.isSome ? " · " : "")}
                    {React.string(l(Lingui.msgTag`Excludes users you follow`))}
                  </Typography>
                : ReactElements.falseNode}
            </NativeView>
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
        <Button
          label={l(Lingui.msgTag`Remove mute word from your list`)}
          size=#tiny
          shape=#round
          variant=#outline
          color=#secondary
          onPress={_ => DialogTypes.openControl(control)}
          style={Style.Array([Ui.mlSm])}
        >
          <Button.Icon
            icon={isPending ? Loader.\"Loader" : SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"}
          />
        </Button>
      </NativeView>
    </>
  }
}

type preferencesPhase = Loading | Unavailable | Empty | Words(array<SdkModerationTypes.mutedWord>)

module Inner = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let {gtMobile} = Ui.useBreakpoints()
    let preferencesQuery = PreferenceQueries.usePreferencesQuery()
    let loading = ReactQuery.fullLoadingObserved(preferencesQuery)
    let preferences = ReactQuery.fullData(preferencesQuery)
    let queryError = ReactQuery.fullRawError(preferencesQuery)
    let phase = if loading {
      Loading
    } else if JsValue.isTruthy(queryError) {
      Unavailable
    } else {
      switch preferences {
      | Some(preferences) =>
        let words = preferences.moderationPrefs.mutedWords
        words->Array.length === 0 ? Empty : Words(words)
      | None => Unavailable
      }
    }
    let mutation = PreferenceMutations.useUpsertMutedWordsMutation()
    let pending = ReactQuery.variablePendingObserved(mutation)
    let addMutedWord = ReactQuery.variableMutateAsyncObserved(mutation)
    let (field, setField) = ReactState.useStringState("")
    let (target, setTarget) = ReactState.useVariantState((#content: target))
    let (error, setError) = ReactState.useStringState("")
    let (duration, setDuration) = ReactState.useVariantState((#forever: duration))
    let (excludeFollowing, setExcludeFollowing) = ReactState.useBoolState(false)
    let submit = React.useCallback7(() => {
      let sanitizedValue = MutedWords.sanitizeMutedWordValue(field)
      let targets = surfaces(target)
      let actorTarget = excludeFollowing ? "exclude-following" : "all"
      let expiresAt = expiry(Date.now(), duration)
      if sanitizedValue === "" {
        setField("")
        setError(l(Lingui.msgTag`Please enter a valid word, tag, or phrase to mute`))
        Promise.resolve()
      } else {
        let word: SdkModerationTypes.mutedWord = {value: field, targets, actorTarget, ?expiresAt}
        NativeControl.createAwaitGuard(
          addMutedWord,
          () => setField(""),
          e => {
            let message = JsPromise.errorMessageProperty(e)
            logError("Failed to save muted word", {message: message})
            setError(message)
          },
        )([word])
      }
    }, (l, field, target, addMutedWord, setField, duration, excludeFollowing))
    let textStyle = labelStyle(theme)
    <Dialog.ScrollableInnerView label={l(Lingui.msgTag`Manage your muted words and tags`)}>
      <NativeView>
        <Typography
          style={Style.Array([
            Ui.textMd,
            Ui.fontSemiBold,
            Ui.pbSm,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {React.string(l(Lingui.msgTag`Add muted words and tags`))}
        </Typography>
        <Typography
          style={Style.Array([
            Ui.pbLg,
            Ui.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {React.string(
            l(
              Lingui.msgTag`Posts can be muted based on their text, their tags, or both. We recommend avoiding common words that appear in many posts, since it can result in no posts being shown.`,
            ),
          )}
        </Typography>
        <NativeView style={Style.Array([Ui.pbSm])}>
          <Dialog.InputView
            autoCorrect=false
            autoCapitalize=#none
            autoComplete=#off
            returnKeyType=#done
            label={l(Lingui.msgTag`Enter a word or tag`)}
            placeholder={Null.make(l(Lingui.msgTag`Enter a word or tag`))}
            value=field
            onChangeText={value => {
              if JsValue.isTruthy(error) {
                setError("")
              }
              setField(value)
            }}
            onSubmitEditing={_ => submit()->ignore}
          />
        </NativeView>
        <NativeView style={Style.Array([Ui.pbXl, Ui.gapSm])}>
          <ToggleGroup
            label={l(Lingui.msgTag`Select how long to mute this word for.`)}
            kind=#radio
            values={durationValues(duration)}
            onChange={values => setDuration(durationFromValues(values))}
          >
            <Typography style=textStyle>{React.string(l(Lingui.msgTag`Duration:`))}</Typography>
            <NativeView
              style={Style.Array([
                gtMobile ? Style.Array([Ui.flexRow, Ui.alignCenter, Ui.justifyStart]) : Style.False,
                Ui.gapSm,
              ])}
            >
              <NativeView style=rowStyle>
                <RadioOption
                  label={l(Lingui.msgTag`Mute this word until you unmute it`)}
                  name="forever"
                  text={l(Lingui.msgTag`Forever`)}
                />
                <RadioOption
                  label={l(Lingui.msgTag`Mute this word for 24 hours`)}
                  name="24_hours"
                  text={l(Lingui.msgTag`24 hours`)}
                />
              </NativeView>
              <NativeView style=rowStyle>
                <RadioOption
                  label={l(Lingui.msgTag`Mute this word for 7 days`)}
                  name="7_days"
                  text={l(Lingui.msgTag`7 days`)}
                />
                <RadioOption
                  label={l(Lingui.msgTag`Mute this word for 30 days`)}
                  name="30_days"
                  text={l(Lingui.msgTag`30 days`)}
                />
              </NativeView>
            </NativeView>
          </ToggleGroup>
          <ToggleGroup
            label={l(Lingui.msgTag`Select what content this mute word should apply to.`)}
            kind=#radio
            values={targetValues(target)}
            onChange={values => setTarget(values->Array.includes("content") ? #content : #tag)}
          >
            <Typography style=textStyle>{React.string(l(Lingui.msgTag`Mute in:`))}</Typography>
            <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm, Ui.flexWrap])}>
              <RadioOption
                label={l(Lingui.msgTag`Mute this word in post text and tags`)}
                name="content"
                text={l(Lingui.msgTag`Text & tags`)}
                icon={SvgIconPageText.\"PageText_Stroke2_Corner0_Rounded"}
              />
              <RadioOption
                label={l(Lingui.msgTag`Mute this word in tags only`)}
                name="tag"
                text={l(Lingui.msgTag`Tags only`)}
                icon={SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded"}
              />
            </NativeView>
          </ToggleGroup>
          <NativeView>
            <Typography style=textStyle>{React.string(l(Lingui.msgTag`Options:`))}</Typography>
            {React.jsx(
              ToggleItem.make,
              {
                label: l(Lingui.msgTag`Do not apply this mute word to users you follow`),
                name: "exclude_following",
                style: Style.Array([Ui.flexRow, Ui.justifyBetween]),
                value: excludeFollowing,
                onChange: setExcludeFollowing,
                children: ReactElements.RenderChild.node(
                  <TargetToggle>
                    <NativeView
                      style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, Ui.gapSm])}
                    >
                      {React.jsx(ToggleChoice.\"Checkbox", {})}
                      {React.jsx(
                        ToggleChoice.\"LabelText",
                        {
                          style: Style.Array([Ui.flex1, Ui.leadingTight]),
                          children: React.string(l(Lingui.msgTag`Exclude users you follow`)),
                        },
                      )}
                    </NativeView>
                  </TargetToggle>,
                ),
              },
            )}
          </NativeView>
          <NativeView style={Style.Array([Ui.ptXs])}>
            <Button.Async
              disabled={pending || field === ""}
              label={l(Lingui.msgTag`Add mute word with chosen settings`)}
              size=#large
              color=#primary
              variant=#solid
              style={Style.Array([])}
              onPress=submit
            >
              <Button.Text>{React.string(l(Lingui.msgTag`Add`))}</Button.Text>
              <Button.Icon
                icon={pending ? Loader.\"Loader" : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"}
                position=#right
              />
            </Button.Async>
          </NativeView>
          {JsValue.isTruthy(error)
            ? <NativeView
                style={Style.Array([
                  Ui.mbLg,
                  Ui.flexRow,
                  Ui.roundedSm,
                  Ui.pMd,
                  Ui.mbXs,
                  Style.Object(theme.atoms.bg_contrast_25),
                  Style.Object(
                    dict{"backgroundColor": JsValue.toUnknown(Ui.negative400(theme.palette))},
                  ),
                ])}
              >
                <Typography
                  style={Style.Array([
                    Ui.italic,
                    Style.Object(dict{"color": JsValue.toUnknown(Ui.white(theme.palette))}),
                    Ui.native(Style.Object(dict{"marginTop": JsValue.toUnknown(2)})),
                  ])}
                >
                  {React.string(error)}
                </Typography>
              </NativeView>
            : React.string(error)}
        </NativeView>
        <Divider />
        <NativeView style={Style.Array([Ui.pt2xl])}>
          <Typography
            style={Style.Array([
              Ui.textMd,
              Ui.fontSemiBold,
              Ui.pbMd,
              Style.Object(theme.atoms.text_contrast_high),
            ])}
          >
            {React.string(l(Lingui.msgTag`Your muted words`))}
          </Typography>
          {switch phase {
          | Loading => React.jsx(Loader.make, dict{})
          | Unavailable =>
            <NativeView
              style={Style.Array([
                Ui.pyMd,
                Ui.pxLg,
                Ui.roundedMd,
                Style.Object(theme.atoms.bg_contrast_25),
              ])}
            >
              <Typography
                style={Style.Array([Ui.italic, Style.Object(theme.atoms.text_contrast_high)])}
              >
                {React.string(
                  l(
                    Lingui.msgTag`We're sorry, but we weren't able to load your muted words at this time. Please try again.`,
                  ),
                )}
              </Typography>
            </NativeView>
          | Empty =>
            <NativeView
              style={Style.Array([
                Ui.pyMd,
                Ui.pxLg,
                Ui.roundedMd,
                Style.Object(theme.atoms.bg_contrast_25),
              ])}
            >
              <Typography
                style={Style.Array([Ui.italic, Style.Object(theme.atoms.text_contrast_high)])}
              >
                {React.string(l(Lingui.msgTag`You haven't muted any words or tags yet`))}
              </Typography>
            </NativeView>
          | Words(words) =>
            let reversed = Array.copy(words)
            reversed->Array.reverse
            React.array(
              reversed->Array.mapWithIndex((word, i) =>
                <MutedWordRow
                  key={word.value ++ Int.toString(i)}
                  word
                  style={Style.Array([
                    mod(i, 2) === 0 ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
                  ])}
                />
              ),
            )
          }}
        </NativeView>
        {AppEnv.isNative
          ? <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(20)})} />
          : ReactElements.falseNode}
      </NativeView>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  }
}

@react.component
let make = () => {
  let control = GlobalDialogControls.useGlobalDialogsControlContext().mutedWordsDialogControl
  <Dialog.OuterView control nativeOptions={{fullHeight: true}}>
    <Dialog.HandleView />
    <Inner />
  </Dialog.OuterView>
}

let \"MutedWordsDialog" = make
