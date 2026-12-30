type statefulControl<'a> = {
  control: DialogTypes.control,
  @as("open") open_: 'a => unit,
  clear: unit => unit,
  value: option<'a>,
}

type linkWarning = {href: string, displayText: string, share?: bool}
// The dialog provider stores these SDK/domain values without inspecting them.
type emailScreen = EmailDialogTypes.screen
type reportSubject = ReportSubject.source
type submitted = {reason: option<string>}
type report = {subject: reportSubject, onAfterSubmit?: submitted => unit}

type controls = {
  mutedWordsDialogControl: DialogTypes.control,
  signinDialogControl: DialogTypes.control,
  inAppBrowserConsentControl: statefulControl<string>,
  emailDialogControl: statefulControl<emailScreen>,
  linkWarningDialogControl: statefulControl<linkWarning>,
  ageAssuranceRedirectDialogControl: statefulControl<AgeAssuranceRedirectCore.state>,
  reportDialogControl: statefulControl<report>,
  atmosphereFirstActionWelcomeDialogControl: statefulControl<AtmosphereContent.actionSubject>,
}

let controlsContext: React.Context.t<Null.t<controls>> = React.createContext(Null.null)
ReactState.setContextDisplayName(controlsContext, "GlobalDialogControlsContext")

let useGlobalDialogsControlContext = () =>
  switch React.useContext(controlsContext)->Null.toOption {
  | Some(controls) => controls
  | None =>
    JsExn.throw(JsError.make("useGlobalDialogsControlContext must be used within a Provider"))
  }

let useEmailDialogControl = () => useGlobalDialogsControlContext().emailDialogControl

let useStatefulDialogControl = (initialValue: option<'a>): statefulControl<'a> => {
  let (value, setValue) = ReactState.useOptionalDataState(initialValue)
  let control = DialogContext.useDialogControl()
  React.useMemo3((): statefulControl<'a> => {
    control,
    open_: v => {
      setValue(Some(v))
      DialogTypes.openControl(control)
    },
    clear: () => setValue(initialValue),
    value,
  }, (control, value, initialValue))
}

module ControlsProvider = {
  let make = React.Context.provider(controlsContext)
}

@react.component
let make = (~children) => {
  let mutedWordsDialogControl = DialogContext.useDialogControl()
  let signinDialogControl = DialogContext.useDialogControl()
  let inAppBrowserConsentControl = useStatefulDialogControl(None)
  let emailDialogControl = useStatefulDialogControl(None)
  let linkWarningDialogControl = useStatefulDialogControl(None)
  let ageAssuranceRedirectDialogControl = useStatefulDialogControl(None)
  let reportDialogControl = useStatefulDialogControl(None)
  let atmosphereFirstActionWelcomeDialogControl = useStatefulDialogControl(None)
  let controls = ReactState.useMemo8((): controls => {
    mutedWordsDialogControl,
    signinDialogControl,
    inAppBrowserConsentControl,
    emailDialogControl,
    linkWarningDialogControl,
    ageAssuranceRedirectDialogControl,
    reportDialogControl,
    atmosphereFirstActionWelcomeDialogControl,
  }, (
    mutedWordsDialogControl,
    signinDialogControl,
    inAppBrowserConsentControl,
    emailDialogControl,
    linkWarningDialogControl,
    ageAssuranceRedirectDialogControl,
    reportDialogControl,
    atmosphereFirstActionWelcomeDialogControl,
  ))
  <ControlsProvider value={Null.make(controls)}>{children}</ControlsProvider>
}

let \"Provider" = make
