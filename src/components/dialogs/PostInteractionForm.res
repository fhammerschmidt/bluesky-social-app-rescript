module Style = NativeStyle
module RenderChild = ReactElements.RenderChild

type props = {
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

@get external rawCanSave: props => option<bool> = "canSave"
@get external rawOnSave: props => unit => unit = "onSave"
@get external rawSaving: props => Nullable.t<bool> = "isSaving"
@get external rawPostgate: props => PostgatePolicy.record = "postgate"
@get external rawOnChangePostgate: props => PostgatePolicy.record => unit = "onChangePostgate"
@get external rawSettings: props => array<ThreadgateTypes.setting> = "threadgateAllowUISettings"

@get
external rawOnChangeSettings: props => array<ThreadgateTypes.setting> => unit =
  "onChangeThreadgateAllowUISettings"

@get external rawReplyDisabled: props => Nullable.t<bool> = "replySettingsDisabled"
@get external rawHasPoll: props => option<bool> = "hasPoll"
@get external rawDirty: props => Nullable.t<bool> = "isDirty"
@get external rawPersist: props => option<bool> = "persist"
@get external rawChangePersist: props => Nullable.t<bool => unknown> = "onChangePersist"

@module("#/lib/haptics")
external useHaptics: unit => PostInteractionListChoices.haptics = "useHaptics"

@get
external listsData: ReactQuery.observedQueryResult<
  array<RescriptAtproto.Graph.listView>,
> => Nullable.t<array<RescriptAtproto.Graph.listView>> = "data"

@get
external listsPending: ReactQuery.observedQueryResult<
  array<RescriptAtproto.Graph.listView>,
> => bool = "isPending"

@get
external listsError: ReactQuery.observedQueryResult<array<RescriptAtproto.Graph.listView>> => bool =
  "isError"

@obj
external radioGroupProps: (
  ~label: string,
  ~\"type": ToggleGroup.mode,
  ~maxSelections: float,
  ~disabled: Nullable.t<bool>,
  ~values: array<string>,
  ~onChange: array<string> => unit,
  ~children: React.element,
) => ToggleGroup.props = ""

@obj
external preciseGroupProps: (
  ~label: string,
  ~values: array<string>,
  ~onChange: array<string> => unit,
  ~disabled: Nullable.t<bool>,
  ~children: React.element,
) => ToggleGroup.props = ""

module SaveButton = {
  type props = {
    disabled: Nullable.t<bool>,
    label: string,
    onPress: unit => unit,
    color: [#primary],
    size: [#large],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SaveButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module SaveButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

let anyoneChild = RenderChild.renderer((state: ToggleItem.state) =>
  <Panel active={state.selected}>
    {React.jsx(ToggleChoice.\"Radio", {})}
    <Panel.Text>{Lingui.trans(Lingui.msgTag`Anyone`)}</Panel.Text>
  </Panel>
)

let nobodyChild = RenderChild.renderer((state: ToggleItem.state) =>
  <Panel active={state.selected}>
    {React.jsx(ToggleChoice.\"Radio", {})}
    <Panel.Text>{Lingui.trans(Lingui.msgTag`Nobody`)}</Panel.Text>
  </Panel>
)

let followersChild = RenderChild.renderer((state: ToggleItem.state) =>
  <Panel active={state.selected} adjacent=#trailing>
    {React.jsx(ToggleChoice.\"Checkbox", {})}
    <Panel.Text>{Lingui.trans(Lingui.msgTag`Your followers`)}</Panel.Text>
  </Panel>
)

let followingChild = RenderChild.renderer((state: ToggleItem.state) =>
  <Panel active={state.selected} adjacent=#both>
    {React.jsx(ToggleChoice.\"Checkbox", {})}
    <Panel.Text>{Lingui.trans(Lingui.msgTag`People you follow`)}</Panel.Text>
  </Panel>
)

let mentionChild = RenderChild.renderer((state: ToggleItem.state) =>
  <Panel active={state.selected} adjacent=#both>
    {React.jsx(ToggleChoice.\"Checkbox", {})}
    <Panel.Text>{Lingui.trans(Lingui.msgTag`People you mention`)}</Panel.Text>
  </Panel>
)

let quoteChild = RenderChild.renderer((state: ToggleItem.state) =>
  <Panel active={state.selected}>
    <Panel.Text icon={SvgIconQuote.\"CloseQuote_Stroke2_Corner1_Rounded"}>
      {Lingui.trans(Lingui.msgTag`Allow quote posts`)}
    </Panel.Text>
    <ToggleSwitch />
  </Panel>
)

let make = React.component(@directive("'use no memo'") (props: props) => {
  let canSave = rawCanSave(props)
  let onSave = rawOnSave(props)
  let isSaving = rawSaving(props)
  let postgate = rawPostgate(props)
  let onChangePostgate = rawOnChangePostgate(props)
  let settings = rawSettings(props)
  let onChangeSettings = rawOnChangeSettings(props)
  let replySettingsDisabled = rawReplyDisabled(props)
  let hasPoll = rawHasPoll(props)
  let isDirty = rawDirty(props)
  let persist = rawPersist(props)
  let onChangePersist = rawChangePersist(props)
  let canSave = canSave->Option.getOr(true)
  let hasPoll = hasPoll->Option.getOr(false)
  let theme = RescriptUi.useTheme()
  let translate = Lingui.useLingui().translate
  let haptics = useHaptics()
  let (showLists, setShowLists) = ReactState.useBoolUpdaterState(false)
  let listQuery = MyListsQueries.useMyListsQuery("curate")
  let lists = listsData(listQuery)
  let isListsPending = listsPending(listQuery)
  let isListsError = listsError(listQuery)
  let {
    quotesEnabled,
    onChangeQuotesEnabled,
    noOneCanReply,
    everyoneCanReply,
    numberOfListsSelected,
    toggleGroupValues,
    toggleGroupOnChange,
  } = PostInteractionFormState.useFormState(postgate, onChangePostgate, settings, onChangeSettings)
  let outerStyle = React.useMemo0(() => Style.Array([RescriptUi.flex1, RescriptUi.gapLg]))
  let sectionStyle = React.useMemo0(() => Style.Array([RescriptUi.gapLg]))
  let repliesDisabled = JsValue.isTruthy(replySettingsDisabled)
  let notice = React.useMemo2(() =>
    if repliesDisabled {
      <NativeView
        style={Style.Array([
          RescriptUi.pxMd,
          RescriptUi.pySm,
          RescriptUi.roundedSm,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          Style.Object(theme.atoms.bg_contrast_25),
        ])}
      >
        {React.jsx(
          SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
          dict{
            "fill": JsValue.toUnknown(RescriptUi.color(RescriptUi.textContrastLow(theme.atoms))),
          },
        )}
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Reply settings are chosen by the author of the thread`)}
        </RescriptUi.Text>
      </NativeView>
    } else {
      ReactElements.FalsyChild.make(JsValue.toUnknown(replySettingsDisabled))
    }
  , (replySettingsDisabled, theme))
  let opacity = repliesDisabled ? 0.3 : 1.0
  let replyStyle = React.useMemo1(
    () => Style.Array([
      RescriptUi.gapSm,
      Style.Object(dict{"opacity": JsValue.toUnknown(opacity)}),
    ]),
    [opacity],
  )
  let headingStyle = React.useMemo0(() => Style.Array([RescriptUi.textMd, RescriptUi.fontMedium]))
  let heading = React.useMemo1(
    () =>
      <RescriptUi.Text style=headingStyle>
        {hasPoll
          ? Lingui.trans(Lingui.msgTag`Who can reply and vote`)
          : Lingui.trans(Lingui.msgTag`Who can reply`)}
      </RescriptUi.Text>,
    [hasPoll],
  )
  let radioLabel = React.useMemo2(
    () =>
      hasPoll
        ? translate(Lingui.msgTag`Set who can reply to and vote on your post`)
        : translate(Lingui.msgTag`Set who can reply to your post`),
    (translate, hasPoll),
  )
  let radioValues = React.useMemo2(() =>
    switch (everyoneCanReply, noOneCanReply) {
    | (true, _) => ["everyone"]
    | (_, true) => ["nobody"]
    | _ => []
    }
  , (everyoneCanReply, noOneCanReply))
  let onChangeRadio = React.useCallback1(values => {
    if values->Array.includes("everyone") {
      onChangeSettings([ThreadgateTypes.Everybody({})])->ignore
    } else if values->Array.includes("nobody") {
      onChangeSettings([ThreadgateTypes.Nobody({})])->ignore
    } else {
      onChangeSettings([ThreadgateTypes.Mention({})])->ignore
    }
  }, [onChangeSettings])
  let radioStyle = React.useMemo0(() => Style.Array([RescriptUi.flexRow, RescriptUi.gapSm]))
  let anyoneLabel = React.useMemo1(
    () => translate(Lingui.msgTag`Allow anyone to reply`),
    [translate],
  )
  let anyoneStyle = React.useMemo0(() => Style.Array([RescriptUi.flex1]))
  let anyone = React.useMemo1(
    () =>
      React.jsx(
        ToggleItem.make,
        ToggleItem.styledProps(
          ~name="everyone",
          ~\"type"=#checkbox,
          ~label=anyoneLabel,
          ~style=anyoneStyle,
          ~children=anyoneChild,
        ),
      ),
    [anyoneLabel],
  )
  let nobodyLabel = React.useMemo1(
    () => translate(Lingui.msgTag`Disable replies entirely`),
    [translate],
  )
  let nobodyStyle = React.useMemo0(() => Style.Array([RescriptUi.flex1]))
  let nobody = React.useMemo1(
    () =>
      React.jsx(
        ToggleItem.make,
        ToggleItem.styledProps(
          ~name="nobody",
          ~\"type"=#checkbox,
          ~label=nobodyLabel,
          ~style=nobodyStyle,
          ~children=nobodyChild,
        ),
      ),
    [nobodyLabel],
  )
  let radios = React.useMemo2(() =>
    <NativeView style=radioStyle>
      {anyone}
      {nobody}
    </NativeView>
  , (anyone, nobody))
  let radioGroup = React.useMemo5(
    () =>
      React.jsx(
        ToggleGroup.make,
        radioGroupProps(
          ~label=radioLabel,
          ~\"type"=#radio,
          ~maxSelections=1.0,
          ~disabled=replySettingsDisabled,
          ~values=radioValues,
          ~onChange=onChangeRadio,
          ~children=radios,
        ),
      ),
    (replySettingsDisabled, radioLabel, radios, onChangeRadio, radioValues),
  )
  let preciseLabel = React.useMemo1(
    () => translate(Lingui.msgTag`Set precisely which groups of people can reply to your post`),
    [translate],
  )
  let followersLabel = React.useMemo1(
    () => translate(Lingui.msgTag`Allow your followers to reply`),
    [translate],
  )
  let followers = React.useMemo1(
    () =>
      React.jsx(
        ToggleItem.make,
        ToggleItem.hitSlopProps(
          ~name="followers",
          ~\"type"=#checkbox,
          ~label=followersLabel,
          ~hitSlop=NativeEvents.Pixels(0.0),
          ~children=followersChild,
        ),
      ),
    [followersLabel],
  )
  let followingLabel = React.useMemo1(
    () => translate(Lingui.msgTag`Allow people you follow to reply`),
    [translate],
  )
  let following = React.useMemo1(
    () =>
      React.jsx(
        ToggleItem.make,
        ToggleItem.hitSlopProps(
          ~name="following",
          ~\"type"=#checkbox,
          ~label=followingLabel,
          ~hitSlop=NativeEvents.Pixels(0.0),
          ~children=followingChild,
        ),
      ),
    [followingLabel],
  )
  let mentionLabel = React.useMemo1(
    () => translate(Lingui.msgTag`Allow people you mention to reply`),
    [translate],
  )
  let mention = React.useMemo1(
    () =>
      React.jsx(
        ToggleItem.make,
        ToggleItem.hitSlopProps(
          ~name="mention",
          ~\"type"=#checkbox,
          ~label=mentionLabel,
          ~hitSlop=NativeEvents.Pixels(0.0),
          ~children=mentionChild,
        ),
      ),
    [mentionLabel],
  )
  let listChoices = ReactState.useMemo8(
    () =>
      <PostInteractionListChoices
        showLists
        numberOfListsSelected
        lists
        isListsPending
        isListsError
        translate
        haptics
        setShowLists
      />,
    (
      translate,
      haptics,
      isListsError,
      isListsPending,
      lists,
      numberOfListsSelected,
      showLists,
      setShowLists,
    ),
  )
  let preciseChoices = React.useMemo4(() =>
    <Panel.Group>
      {followers}
      {following}
      {mention}
      {listChoices}
    </Panel.Group>
  , (followers, following, mention, listChoices))
  let preciseGroup = React.useMemo5(
    () =>
      React.jsx(
        ToggleGroup.make,
        preciseGroupProps(
          ~label=preciseLabel,
          ~values=toggleGroupValues,
          ~onChange=toggleGroupOnChange,
          ~disabled=replySettingsDisabled,
          ~children=preciseChoices,
        ),
      ),
    (replySettingsDisabled, preciseLabel, preciseChoices, toggleGroupOnChange, toggleGroupValues),
  )
  let replies = React.useMemo4(() =>
    <NativeView style=replyStyle>
      {heading}
      {radioGroup}
      {preciseGroup}
    </NativeView>
  , (radioGroup, preciseGroup, replyStyle, heading))
  let replySection = React.useMemo2(() =>
    <NativeView style=sectionStyle>
      {notice}
      {replies}
    </NativeView>
  , (replies, notice))
  let quotesLabel = React.useMemo2(
    () =>
      quotesEnabled
        ? translate(Lingui.msgTag`Disable quote posts of this post`)
        : translate(Lingui.msgTag`Enable quote posts of this post`),
    (translate, quotesEnabled),
  )
  let quotes = React.useMemo3(
    () =>
      React.jsx(
        ToggleItem.make,
        ToggleItem.valueProps(
          ~name="quoteposts",
          ~\"type"=#checkbox,
          ~label=quotesLabel,
          ~value=quotesEnabled,
          ~onChange=onChangeQuotesEnabled,
          ~children=quoteChild,
        ),
      ),
    (onChangeQuotesEnabled, quotesEnabled, quotesLabel),
  )
  let persistChoice = React.useMemo5(() =>
    switch persist {
    | None => ReactElements.falseNode
    | Some(persist) =>
      <NativeView
        style={Style.Array([
          Style.Object(dict{"minHeight": JsValue.toUnknown(24)}),
          RescriptUi.justifyCenter,
        ])}
      >
        {if JsValue.isTruthy(isDirty) {
          React.jsxs(
            ToggleItem.make,
            ToggleItem.valueProps(
              ~name="persist",
              ~\"type"=#checkbox,
              ~label=translate(Lingui.msgTag`Save these options for next time`),
              ~value=persist,
              ~onChange=_ =>
                switch onChangePersist {
                | Nullable.Value(callback) => callback(!persist)
                | _ => JsValue.toUnknown(Nullable.undefined)
                },
              ~children=RenderChild.node(
                React.array([
                  React.jsx(ToggleChoice.\"Checkbox", {}),
                  React.jsx(
                    ToggleChoice.\"LabelText",
                    {
                      style: Style.Array([
                        RescriptUi.textMd,
                        RescriptUi.fontNormal,
                        Style.Object(theme.atoms.text),
                      ]),
                      children: Lingui.trans(Lingui.msgTag`Save these options for next time`),
                    },
                  ),
                ]),
              ),
            ),
          )
        } else {
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textMd, Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {Lingui.trans(Lingui.msgTag`These are your default settings`)}
          </RescriptUi.Text>
        }}
      </NativeView>
    }
  , (translate, isDirty, onChangePersist, persist, theme))
  let saveDisabled = JsValue.isTruthy(canSave) ? isSaving : Nullable.make(true)
  let saveLabel = React.useMemo1(() => translate(Lingui.msgTag`Save`), [translate])
  let saveText = React.useMemo0(() =>
    <SaveButtonText>{Lingui.trans(Lingui.msgTag`Save`)}</SaveButtonText>
  )
  let saveIcon = React.useMemo1(
    () =>
      JsValue.isTruthy(isSaving)
        ? <SaveButtonIcon icon=loaderIcon />
        : ReactElements.FalsyChild.make(JsValue.toUnknown(isSaving)),
    [isSaving],
  )
  let save = React.useMemo4(() =>
    <SaveButton disabled=saveDisabled label=saveLabel onPress=onSave color=#primary size=#large>
      {saveText}
      {saveIcon}
    </SaveButton>
  , (onSave, saveDisabled, saveLabel, saveIcon))
  React.useMemo4(() =>
    <NativeView style=outerStyle>
      {replySection}
      {quotes}
      {persistChoice}
      {save}
    </NativeView>
  , (replySection, quotes, persistChoice, save))
})
