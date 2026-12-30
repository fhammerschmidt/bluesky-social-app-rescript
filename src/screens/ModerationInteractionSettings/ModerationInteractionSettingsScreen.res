module Style = NativeStyle

type innerProps = {preferences: PreferenceQueries.response}

module Inner = {
  @react.componentWithProps
  let make = ({preferences}: innerProps) => {
    let translate = Lingui.useLingui().translate
    let {
      mutateAsync: setPostInteractionSettings,
      isPending,
    } = PostInteractionSettingsMutation.usePostInteractionSettingsMutation({})
    let (error, setError) = ReactState.useEmptyStringState()
    let allowRules = preferences.postInteractionSettings.threadgateAllowRules
    let embeddingRules = preferences.postInteractionSettings.postgateEmbeddingRules
    let allowUI = React.useMemo1(
      () => ThreadgatePolicy.allowRulesToSettings(allowRules),
      [allowRules],
    )
    let postgate = React.useMemo1(() =>
      PostgatePolicy.createPostgateRecord({
        post: "",
        embeddingRules: embeddingRules->Nullable.toOption,
      })
    , [embeddingRules])
    let (maybeEditedAllowUI, setAllowUI) = ReactState.useArrayState(allowUI)
    let (maybeEditedPostgate, setEditedPostgate) = ReactState.useDictValueState(postgate)
    let wasEdited = React.useMemo4(
      () =>
        !DeepEqual.equal(allowUI, maybeEditedAllowUI) ||
        !DeepEqual.equal(
          PostgatePolicy.recordRules(postgate),
          PostgatePolicy.recordRules(maybeEditedPostgate),
        ),
      (postgate, allowUI, maybeEditedAllowUI, maybeEditedPostgate),
    )
    let onSave = React.useCallback4(() => {
      setError(Some(""))
      let embeddingRules = PostgatePolicy.recordRules(maybeEditedPostgate)->Option.getOr([])
      NativeControl.createAwaitGuard(
        () =>
          setPostInteractionSettings({
            threadgateAllowRules: ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue(
              maybeEditedAllowUI,
            ),
            postgateEmbeddingRules: embeddingRules,
          }),
        () =>
          RescriptUi.Toast.showDefault(
            React.string(translate(Lingui.msg({message: "Settings saved", context: "toast"}))),
          ),
        reason => {
          Logger.logger.error(
            LoggerTypes.Text("Failed to save post interaction settings"),
            Some({
              "source": "ModerationInteractionSettingsScreen",
              "safeMessage": JsPromise.rawMessage(reason),
            }),
          )
          setError(Some(translate(Lingui.msgTag`Failed to save settings. Please try again.`)))
        },
      )()
    }, (translate, maybeEditedPostgate, maybeEditedAllowUI, setPostInteractionSettings))
    <>
      <PostInteractionForm
        canSave=wasEdited
        isSaving=isPending
        onSave={PostInteractionForm.saveCallback(onSave)}
        postgate=maybeEditedPostgate
        onChangePostgate=setEditedPostgate
        threadgateAllowUISettings=maybeEditedAllowUI
        onChangeThreadgateAllowUISettings=setAllowUI
      />
      {switch error {
      | Some(error) if error != "" => <Admonition kind=#error>{React.string(error)}</Admonition>
      | _ => React.null
      }}
    </>
  }
}

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let gutters = RescriptUi.useSingleBaseGutter([#base])
  let preferences = PreferenceQueries.usePreferencesQuery()->ReactQuery.fullData
  <Layout.ScreenView testID="ModerationInteractionSettingsScreen">
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        <LayoutHeader.TitleTextView>
          {Lingui.trans(Lingui.msgTag`Post Interaction Settings`)}
        </LayoutHeader.TitleTextView>
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView />
    </LayoutHeader.OuterView>
    <Layout.ContentView>
      <NativeView style={Style.Array([gutters, RescriptUi.gapXl])}>
        <Admonition kind=#tip>
          {Lingui.trans(
            Lingui.msgTag`The following settings will be used as your defaults when creating new posts. You can edit these for a specific post from the composer.`,
          )}
        </Admonition>
        {switch preferences {
        | Some(preferences) => <Inner preferences />
        | None =>
          <NativeView
            style={Style.Array([gutters, RescriptUi.justifyCenter, RescriptUi.alignCenter])}
          >
            {React.jsx(Loader.make, dict{"size": JsValue.toUnknown("xl")})}
          </NativeView>
        }}
      </NativeView>
    </Layout.ContentView>
  </Layout.ScreenView>
}

let \"Screen" = make
