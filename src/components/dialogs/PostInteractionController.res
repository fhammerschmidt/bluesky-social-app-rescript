type props = {
  control: BadgeUi.dialogControl,
  postUri: string,
  rootPostUri: string,
  initialThreadgateView?: Threadgate.view,
}

@get external control: props => BadgeUi.dialogControl = "control"
@get external postUri: props => string = "postUri"
@get external rootPostUri: props => string = "rootPostUri"
@get external initialView: props => Nullable.t<Threadgate.view> = "initialThreadgateView"
@get external accountDid: BadgeUi.account => Nullable.t<string> = "did"
@obj external viewOptions: (~postUri: string) => Threadgate.viewOptions = ""
@obj external recordInput: (~post: string) => PostgatePolicy.createInput = ""

type logger
@get external analyticsLogger: PostUi.analytics => logger = "logger"

@send
external logError: (logger, string, {"source": string, "safeMessage": unknown}) => unknown = "error"

type phase = [#waiting | #ready]

type state = {
  translate: Lingui.descriptor => string,
  phase: phase,
  isSaving: bool,
  isThreadgateOwnedByViewer: bool,
  postgateValue: PostgatePolicy.record,
  allowUIValue: array<ThreadgateTypes.setting>,
  setEditedPostgate: PostgatePolicy.record => unit,
  setEditedAllowUISettings: array<ThreadgateTypes.setting> => unit,
  onSave: unit => promise<unit>,
}

let useController =
  @directive("'use no memo'") (props: props) => {
    let analytics = PostUi.useAnalytics()
    let translate = Lingui.useLingui().translate
    let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
    let (isSaving, setIsSaving) = ReactState.useBoolState(false)
    let viewQuery = Threadgate.useThreadgateViewQuery(
      Some(viewOptions(~postUri=rootPostUri(props))),
    )
    let threadgateViewLoaded = ReactQuery.fullNullResultData(viewQuery)
    let isLoadingThreadgate = ReactQuery.fullLoadingObserved(viewQuery)
    let postgateQuery = Postgate.usePostgateQuery({postUri: postUri(props)})
    let postgate = ReactQuery.fullNullResultData(postgateQuery)
    let isLoadingPostgate = ReactQuery.fullLoadingObserved(postgateQuery)
    let writePostgateRecord = Postgate.useWritePostgateMutation().mutateAsync
    let setThreadgateAllow = Threadgate.useSetThreadgateAllowMutation().mutateAsync
    let (editedPostgate, setEditedPostgate) = ReactState.useUninitializedDataState()
    let (editedAllowUISettings, setEditedAllowUISettings) = ReactState.useUninitializedDataState()
    let phase = isLoadingThreadgate || isLoadingPostgate ? #waiting : #ready
    let threadgateView = if JsValue.isTruthy(threadgateViewLoaded) {
      threadgateViewLoaded
    } else {
      initialView(props)
    }
    let did = () =>
      switch currentAccount {
      | Some(account) => accountDid(account)
      | None => Nullable.undefined
      }
    let isThreadgateOwnedByViewer = React.useMemo2(
      () =>
        did() ===
          Nullable.make(RescriptAtproto.AtUri.make(rootPostUri(props))->RescriptAtproto.AtUri.host),
      (rootPostUri(props), did()),
    )
    let postgateValue = React.useMemo3(() =>
      if JsValue.isTruthy(editedPostgate) {
        Option.getUnsafe(editedPostgate)
      } else if JsValue.isTruthy(postgate) {
        Nullable.getUnsafe(postgate)
      } else {
        PostgatePolicy.createPostgateRecord(recordInput(~post=postUri(props)))
      }
    , (postgate, editedPostgate, postUri(props)))
    let allowUIValue = React.useMemo2(() =>
      if JsValue.isTruthy(editedAllowUISettings) {
        Option.getUnsafe(editedAllowUISettings)
      } else {
        Threadgate.threadgateViewToAllowUISetting(threadgateView)
      }
    , (threadgateView, editedAllowUISettings))
    let onSave = ReactState.useCallback11(
      NativeControl.createSelectedAwaitGuardAfter(() => {
        if !JsValue.isTruthy(editedPostgate) && !JsValue.isTruthy(editedAllowUISettings) {
          BadgeUi.close(control(props))
          None
        } else {
          setIsSaving(true)
          Some({
            start: () => {
              let requests = []
              if JsValue.isTruthy(editedPostgate) {
                requests
                ->Array.push(
                  writePostgateRecord({
                    postUri: postUri(props),
                    postgate: Option.getUnsafe(editedPostgate),
                  }),
                )
                ->ignore
              }
              if JsValue.isTruthy(editedAllowUISettings) && isThreadgateOwnedByViewer {
                requests
                ->Array.push(
                  setThreadgateAllow({
                    postUri: rootPostUri(props),
                    allow: Option.getUnsafe(editedAllowUISettings),
                  }),
                )
                ->ignore
              }
              Promise.all(requests)
            },
            onSuccess: () => BadgeUi.close(control(props)),
            onFailure: reason => {
              logError(
                analyticsLogger(analytics),
                "Failed to save post interaction settings",
                {
                  "source": "PostInteractionSettingsDialogControlledInner",
                  "safeMessage": JsPromise.rawMessage(reason),
                },
              )->ignore
              RescriptUi.Toast.showRaw(
                JsValue.toUnknown(
                  translate(
                    Lingui.msgTag`There was an issue. Please check your internet connection and try again.`,
                  ),
                ),
                {kind: #error},
              )
            },
            after: () => setIsSaving(false),
          })
        }
      }),
      (
        translate,
        analytics,
        postUri(props),
        rootPostUri(props),
        control(props),
        editedPostgate,
        editedAllowUISettings,
        setIsSaving,
        writePostgateRecord,
        setThreadgateAllow,
        isThreadgateOwnedByViewer,
      ),
    )
    {
      translate,
      phase,
      isSaving,
      isThreadgateOwnedByViewer,
      postgateValue,
      allowUIValue,
      setEditedPostgate,
      setEditedAllowUISettings,
      onSave,
    }
  }
