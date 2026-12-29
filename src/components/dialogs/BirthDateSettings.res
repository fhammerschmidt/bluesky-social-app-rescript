module Style = NativeStyle
module Ui = RescriptUi

@module("#/lib/strings/time") external getDateAgo: float => Date.t = "getDateAgo"
@module("#/lib/strings/time") external getAge: Date.t => float = "getAge"

let birthDate = (preferences: PreferenceQueries.response) =>
  switch preferences.birthDate {
  | Some(JsDate.Date(date)) => Some(date)
  | Some(Text(date)) => Some(Date.fromString(date)) // Persisted query dates are normalized by the query.
  | None => None
  }

let errorText = (error, cleanError) =>
  if JsValue.isTruthy(error) {
    let {UseCleanError.raw: raw, clean} = cleanError(error)
    switch clean {
    | Some(clean) if clean !== "" => Some(clean)
    | _ => raw
    }
  } else {
    None
  }

module BirthdayInner = {
  @react.component
  let make = (~control: DialogTypes.control, ~preferences: PreferenceQueries.response) => {
    let {translate: l} = Lingui.useLingui()
    let cleanError = UseCleanError.useCleanError()
    let originalDate = birthDate(preferences)
    let (date, setDate) = ReactState.useDataDispatchState(
      switch originalDate {
      | Some(date) => date
      | None => getDateAgo(18.)
      },
    )
    let mutation = Birthdate.useBirthdateMutation()
    let {isPending, mutateAsync: setBirthDate} = mutation
    let error = ReactQuery.mutationRawReason(mutation)
    let hasChanged = switch originalDate {
    | Some(originalDate) => Date.getTime(date) !== Date.getTime(originalDate)
    | None => true
    }
    let errorMessage = React.useMemo2(() => errorText(error, cleanError), (error, cleanError))
    let age = getAge(JsDate.clone(date))
    let ageGroup = if age < 13. {
      #under13
    } else if age >= 13. && age < 18. {
      #under18
    } else {
      #adult
    }
    let onSave = React.useCallback4(async () => {
      let onFailure = reason =>
        Logger.logger.error(
          LoggerTypes.Text("setBirthDate failed"),
          Some({"message": JsPromise.rawMessage(reason)}),
        )
      if hasChanged {
        await NativeControl.createAwaitGuard(
          () => setBirthDate({birthDate: date}),
          () => DialogTypes.closeControl(control),
          onFailure,
        )()
      } else {
        NativeControl.tryCatchSync(() => DialogTypes.closeControl(control), onFailure)
      }
    }, (date, setBirthDate, control, hasChanged))
    <NativeView style=Ui.gapLg testID="birthDateSettingsDialog">
      <NativeView style={AppEnv.isIos ? Style.Array([Ui.wFull, Ui.alignCenter]) : Style.False}>
        <DateField
          testID="birthdayInput"
          value={JsDate.Date(date)}
          onChangeDate={newDate => ReactState.dispatchValue(setDate)(Date.fromString(newDate))}
          label={l(Lingui.msgTag`Birthdate`)}
          accessibilityHint={l(Lingui.msgTag`Enter your birthdate`)}
        />
      </NativeView>
      {switch ageGroup {
      | #under18 if hasChanged =>
        <Admonition.OuterView kind=#info>
          {Lingui.trans(
            Lingui.msg({
              message: "The birthdate you've entered means you are under 18 years old. Certain content and features may be unavailable to you.",
            }),
          )}
        </Admonition.OuterView>
      | #under13 =>
        <Admonition.OuterView kind=#error>
          {Lingui.transWithComponents(
            Lingui.msg({
              message: "You must be at least 13 years old to use Bluesky. Read our <0>Terms of Service</0> for more information.",
            }),
            dict{
              "0": <Link.SimpleInlineText
                to="https://bsky.social/about/support/tos"
                label={l(Lingui.msgTag`Terms of Service`)}
              />,
            },
          )}
        </Admonition.OuterView>
      | _ => ReactElements.falseNode
      }}
      {switch errorMessage {
      | Some(message) if message !== "" =>
        <ErrorMessage message style={Style.Array([Ui.roundedSm])} />
      | _ => ReactElements.undefined
      }}
      <NativeView style={AppEnv.isWeb ? Style.Array([Ui.flexRow, Ui.justifyEnd]) : Style.False}>
        <Button
          label={hasChanged ? l(Lingui.msgTag`Save birthdate`) : l(Lingui.msgTag`Done`)}
          size=#large
          onPress={_ => onSave()->ignore}
          variant=#solid
          color=#primary
          disabled={ageGroup === #under13}
        >
          <Button.Text>
            {hasChanged ? Lingui.trans(Lingui.msgTag`Save`) : Lingui.trans(Lingui.msgTag`Done`)}
          </Button.Text>
          {isPending ? <Button.Icon icon={Loader.make} /> : ReactElements.falseNode}
        </Button>
      </NativeView>
    </NativeView>
  }
}

type content = Loading | Failed(string) | AppPassword | Ready(PreferenceQueries.response)
type props = {control: DialogTypes.control}

@react.componentWithProps
let make = ({control}: props) => {
  let theme = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let query = PreferenceQueries.usePreferencesQuery()
  let isLoading = ReactQuery.fullLoadingObserved(query)
  let error = ReactQuery.fullRawReason(query)
  let preferences = ReactQuery.fullData(query)
  let isBirthdateUpdateAllowed = Birthdate.useIsBirthdateUpdateAllowed()
  let {currentAccount} = SessionContexts.useSession()
  let isUsingAppPassword = Jwt.isAppPassword(
    currentAccount->Option.flatMap(account => account.accessJwt)->Option.getOr(""),
  )
  let cleanError = UseCleanError.useCleanError()
  let defaultErrorMessage = l(
    Lingui.msgTag`We were unable to load your birthdate preferences. Please try again.`,
  )
  let fetchErrorMessage = React.useMemo2(() => errorText(error, cleanError), (error, cleanError))
  let content = if isLoading {
    Loading
  } else {
    switch (fetchErrorMessage, preferences) {
    | (Some(message), _) if message !== "" => Failed(message)
    | (_, None) => Failed(defaultErrorMessage)
    | (_, Some(_)) if isUsingAppPassword => AppPassword
    | (_, Some(preferences)) => Ready(preferences)
    }
  }
  let innerStyle = Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400.)}))
  <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
    <Dialog.HandleView />
    {if isBirthdateUpdateAllowed {
      <Dialog.ScrollableInnerView label={l(Lingui.msgTag`My birthdate`)} style=innerStyle>
        <NativeView style={Style.Array([Ui.gapMd])}>
          <Typography.TextView style={Style.Array([Ui.textXl, Ui.fontSemiBold])}>
            {Lingui.trans(Lingui.msgTag`My birthdate`)}
          </Typography.TextView>
          <Typography.TextView
            style={Style.Array([
              Ui.textMd,
              Ui.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`This information is private and not shared with other users.`,
            )}
          </Typography.TextView>
          {switch content {
          | Loading => React.jsx(Loader.make, dict{"size": JsValue.toUnknown("xl")})
          | Failed(message) => <ErrorMessage message style={Style.Array([Ui.roundedSm])} />
          | AppPassword =>
            <Admonition.OuterView kind=#info>
              {Lingui.transWithComponents(
                Lingui.msg({
                  message: "Hmm, it looks like you're signed in with an <0>App Password</0>. To set your birthdate, you'll need to sign in with your main account password, or ask whomever controls this account to do so.",
                }),
                dict{"0": <NativeControls.TextStyleSlot style={Style.Array([Ui.italic])} />},
              )}
            </Admonition.OuterView>
          | Ready(preferences) => <BirthdayInner control preferences />
          }}
        </NativeView>
        <Dialog.CloseView />
      </Dialog.ScrollableInnerView>
    } else {
      <Dialog.ScrollableInnerView
        label={l(Lingui.msgTag`You recently changed your birthdate`)} style=innerStyle
      >
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Typography.TextView
            style={Style.Array([
              Ui.textXl,
              Ui.fontSemiBold,
              Ui.leadingSnug,
              Style.Object(dict{"paddingRight": JsValue.toUnknown(32.)}),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`You recently changed your birthdate`)}
          </Typography.TextView>
          <Typography.TextView
            style={Style.Array([
              Ui.textMd,
              Ui.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`There is a limit to how often you can change your birthdate. You may need to wait a day or two before updating it again.`,
            )}
          </Typography.TextView>
        </NativeView>
        <Dialog.CloseView />
      </Dialog.ScrollableInnerView>
    }}
  </Dialog.OuterView>
}

let \"BirthDateSettingsDialog" = make
