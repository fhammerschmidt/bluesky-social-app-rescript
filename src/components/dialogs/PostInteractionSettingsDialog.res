module Style = NativeStyle

type props = PostInteractionController.props

type composerProps = {
  control: BadgeUi.dialogControl,
  canSave?: bool,
  onSave: unit => unit,
  isSaving?: bool,
  postgate: PostgatePolicy.record,
  onChangePostgate: PostgatePolicy.record => unit,
  threadgateAllowUISettings: array<ThreadgateTypes.setting>,
  onChangeThreadgateAllowUISettings: array<ThreadgateTypes.setting> => unit,
  replySettingsDisabled?: bool,
  hasPoll?: bool,
  isDirty?: bool,
  persist?: bool,
  onChangePersist?: bool => unit,
}

@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

@get external control: props => BadgeUi.dialogControl = "control"
@get external composerControl: composerProps => BadgeUi.dialogControl = "control"

// Native and web JSX lower object spreads differently; both retain additional props.
external formPropsFromRest: dict<unknown> => PostInteractionForm.props = "%identity"
external threadPropsFromSpread: dict<unknown> => props = "%identity"

let copyFormProps = (props: PostInteractionForm.props) =>
  isNative ? JsObject.copy(props) : formPropsFromRest(JsObject.omitOwnEnumerable(props, []))

let copyThreadProps = (props: props) =>
  isNative ? JsObject.copy(props) : threadPropsFromSpread(JsObject.omitOwnEnumerable(props, []))

// The form forwards onSave directly to a void-returning React callback prop. Keep the
// original native promise as its return value rather than wrapping or discarding it.
external saveCallback: (unit => promise<unit>) => unit => unit = "%identity"

module Handle = {
  type props = {difference?: bool, fill?: string}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module Close = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Outer = {
  type nativeOptions = {preventExpansion: bool, preventDismiss?: Nullable.t<bool>}

  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: nativeOptions,
    onClose?: unit => unit,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"

  @obj
  external dismissalOptions: (
    ~preventExpansion: bool,
    ~preventDismiss: Nullable.t<bool>,
  ) => nativeOptions = ""
}

module Header = {
  @react.component
  let make =
    @directive("'use no memo'") () => {
      let style = React.useMemo0(() => Style.Array([RescriptUi.pbLg]))
      React.useMemo1(() =>
        <NativeView style>
          <RescriptUi.Text style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold])}>
            {Lingui.trans(Lingui.msgTag`Post interaction settings`)}
          </RescriptUi.Text>
        </NativeView>
      , [style])
    }
}

let dialogStyle = () => Style.Array([
  RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)})),
  RescriptUi.wFull,
])

let dialogInner =
  @directive("'use no memo'") (props: PostInteractionForm.props) => {
    let translate = Lingui.useLingui().translate
    let label = React.useMemo1(
      () => translate(Lingui.msgTag`Edit post interaction settings`),
      [translate],
    )
    let (style, header) = React.useMemo0(() => (dialogStyle(), <Header />))
    let form = React.useMemo1(
      () => React.jsx(PostInteractionForm.make, copyFormProps(props)),
      [props],
    )
    let close = React.useMemo0(() => <Close />)
    React.useMemo2(() =>
      <BadgeUi.DialogScrollableInner label style>
        {header}
        {form}
        {close}
      </BadgeUi.DialogScrollableInner>
    , (label, form))
  }

@get external rawDirty: PostInteractionForm.props => Nullable.t<bool> = "isDirty"
@get external rawPersist: PostInteractionForm.props => Nullable.t<bool> = "persist"

@get
external rawSettings: PostInteractionForm.props => Nullable.t<array<ThreadgateTypes.setting>> =
  "threadgateAllowUISettings"

@get
external rawPostgate: PostInteractionForm.props => Nullable.t<PostgatePolicy.record> = "postgate"

@get external rawRules: PostgatePolicy.record => Nullable.t<PostgatePolicy.rules> = "embeddingRules"
@get external ruleTag: PostgatePolicy.rule => string = "$type"
type metricData = {hasChanged: bool, persist: bool, replyOptions: string, quotesEnabled: bool}
@send external metric: (PostUi.analytics, string, metricData) => unknown = "metric"

let getRules = rest =>
  switch rawPostgate(rest) {
  | Nullable.Value(record) => rawRules(record)
  | _ => Nullable.undefined
  }

let replyOptions = rest =>
  switch rawSettings(rest) {
  | Nullable.Value(settings) =>
    switch Nullable.make(JsArray.map(settings, ThreadgateTypes.kind)) {
    | Nullable.Value(mapped) =>
      Nullable.make(JsArray.join(mapped, ","))->Nullable.toOption->Option.getOr("")
    | _ => ""
    }
  | _ => ""
  }

let quotesEnabled = rest =>
  switch getRules(rest) {
  | Nullable.Value(rules) =>
    !JsValue.isTruthy(
      JsArray.findRaw(rules, rule =>
        ruleTag(rule) === PostgatePolicy.embeddingRules["disableRule"]["$type"]
      ),
    )
  | _ => true
  }

let controlledDialog =
  @directive("'use no memo'") (props: composerProps) => {
    let (control, rest) = React.useMemo1(() => {
      let control = composerControl(props)
      let rest =
        (
          isNative
            ? JsObject.omitBabelRest(props, ["control"])
            : JsObject.omitOwnEnumerable(props, ["control"])
        )->formPropsFromRest
      (control, rest)
    }, [props])
    let analytics = PostUi.useAnalytics()
    let closeCallback = React.useMemo5(() =>
      () => {
        metric(
          analytics,
          "composer:threadgate:save",
          {
            hasChanged: JsValue.isTruthy(rawDirty(rest)),
            persist: JsValue.isTruthy(rawPersist(rest)),
            replyOptions: replyOptions(rest),
            quotesEnabled: quotesEnabled(rest),
          },
        )->ignore
      }
    , (analytics, rawDirty(rest), rawPersist(rest), getRules(rest), rawSettings(rest)))
    let onClose = useNonReactiveCallback(closeCallback)
    let dirty = rawDirty(rest)
    let preventDismiss = JsValue.isTruthy(dirty) ? rawPersist(rest) : dirty
    let nativeOptions = React.useMemo1(
      () => Outer.dismissalOptions(~preventExpansion=true, ~preventDismiss),
      [preventDismiss],
    )
    let handle = React.useMemo0(() => <Handle />)
    let inner = React.useMemo1(
      () => React.jsx(React.component(dialogInner), copyFormProps(rest)),
      [rest],
    )
    React.useMemo4(() =>
      <Outer control nativeOptions onClose>
        {handle}
        {inner}
      </Outer>
    , (control, onClose, nativeOptions, inner))
  }

// Preserve the original JSX own-property and evaluation order through the typed form boundary.
@obj
external controlledFormProps: (
  ~replySettingsDisabled: bool,
  ~isSaving: bool,
  ~onSave: unit => unit,
  ~postgate: PostgatePolicy.record,
  ~onChangePostgate: PostgatePolicy.record => unit,
  ~threadgateAllowUISettings: array<ThreadgateTypes.setting>,
  ~onChangeThreadgateAllowUISettings: array<ThreadgateTypes.setting> => unit,
) => PostInteractionForm.props = ""

let controlledInner =
  @directive("'use no memo'") (props: props) => {
    let state = PostInteractionController.useController(props)
    <BadgeUi.DialogScrollableInner
      label={state.translate(Lingui.msgTag`Edit post interaction settings`)} style={dialogStyle()}
    >
      {switch state.phase {
      | #waiting =>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.py5xl,
            RescriptUi.gapMd,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
          ])}
        >
          <Loader size=#xl />
          <RescriptUi.Text style={Style.Array([RescriptUi.italic, RescriptUi.textCenter])}>
            {Lingui.trans(Lingui.msgTag`Loading post interaction settings...`)}
          </RescriptUi.Text>
        </NativeView>
      | #ready =>
        <>
          <Header />
          {React.jsx(
            PostInteractionForm.make,
            controlledFormProps(
              ~replySettingsDisabled=!state.isThreadgateOwnedByViewer,
              ~isSaving=state.isSaving,
              ~onSave=saveCallback(state.onSave),
              ~postgate=state.postgateValue,
              ~onChangePostgate=state.setEditedPostgate,
              ~threadgateAllowUISettings=state.allowUIValue,
              ~onChangeThreadgateAllowUISettings=state.setEditedAllowUISettings,
            ),
          )}
        </>
      }}
      <Close />
    </BadgeUi.DialogScrollableInner>
  }

let threadDialog =
  @directive("'use no memo'") (props: props) => {
    let postThreadContext = Context.usePostThreadContext()
    let (nativeOptions, handle) = React.useMemo0(() => ({Outer.preventExpansion: true}, <Handle />))
    let inner = React.useMemo1(
      () => React.jsx(React.component(controlledInner), copyThreadProps(props)),
      [props],
    )
    let provider = React.useMemo2(
      () => <Context context={postThreadContext}>{inner}</Context>,
      (postThreadContext, inner),
    )
    React.useMemo2(() =>
      <Outer control={control(props)} nativeOptions>
        {handle}
        {provider}
      </Outer>
    , (control(props), provider))
  }

let \"PostInteractionSettingsControlledDialog" = React.component(controlledDialog)
let \"PostInteractionSettingsDialog" = React.component(threadDialog)
let \"PostInteractionSettingsDialogControlledInner" = React.component(controlledInner)
let \"PostInteractionSettingsForm" = PostInteractionForm.make
let usePrefetchPostInteractionSettings = PostInteractionPrefetch.usePrefetchPostInteractionSettings
