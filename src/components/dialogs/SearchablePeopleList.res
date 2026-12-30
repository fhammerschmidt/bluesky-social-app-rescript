module U = SearchablePeopleListUi
module S = SearchablePeopleListState
module C = SearchablePeopleListCards
module A = AddMembersFlowUi
module B = InitiateChatFlowUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Lingui = Bindings.Lingui
module V = JsValue
let obj = fields => Style.Object(fields)
@tag("kind") type selection = | @as("user") User({did: string}) | @as("convo") Convo({id: string})

type props = {
  title: string,
  showRecentConvos?: bool,
  sortByMessageDeclaration?: bool,
  onSelectChat?: selection => unit,
  renderProfileCard?: S.item => React.element,
}

let \"SearchablePeopleList" = (
  {title, ?showRecentConvos, ?sortByMessageDeclaration, ?onSelectChat, ?renderProfileCard}: props,
) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let moderationOpts = DmInfoPanelUi.useModerationOpts()
  let control = A.useDialogContext()
  let (headerHeight, setHeaderHeight) = A.useNumberState(0.)
  let listRef = React.useRef(Nullable.null)
  let {currentAccount} = DmInfoPanelUi.useSession()
  let inputRef = React.useRef(Nullable.null)
  let (searchText, setSearchText) = U.useStringState("")
  let autocomplete = ActorAutocomplete.useActorAutocompleteQuery(searchText, Some(true), Some(12.))
  let {data: results, isError, isFetching} = autocomplete
  let isPlaceholderData = ReactQuery.observedPlaceholder(autocomplete)
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let {data: follows} = B.useFollows(currentDid)
  let {data: convos} = U.useConvos({
    enabled: showRecentConvos,
    status: #accepted,
    lockStatus: #unlocked,
  })
  let {groups: matchingGroups, isLoading: isLoadingGroups} = UseGroupChatSearch.useGroupChatSearch({
    searchText,
    enabled: showRecentConvos->Option.getOr(false) && renderProfileCard->Option.isNone,
    isPeopleLoading: isPlaceholderData,
  })
  let isSearchPending =
    (isPlaceholderData &&
    switch results {
    | Nullable.Value(results) => results->Array.length == 0
    | _ => true
    }) || isLoadingGroups
  let items = U.useMemo11(
    () =>
      S.buildItems(
        ~l,
        ~searchText,
        ~results,
        ~isError,
        ~currentDid,
        ~follows,
        ~convos,
        ~showRecentConvos=showRecentConvos->Option.getOr(false),
        ~sortByMessageDeclaration=sortByMessageDeclaration->Option.getOr(false),
        ~matchingGroups,
        ~isSearchPending,
      ),
    (
      l,
      searchText,
      results,
      isError,
      currentDid,
      follows,
      convos,
      showRecentConvos,
      sortByMessageDeclaration,
      matchingGroups,
      isSearchPending,
    ),
  )
  if searchText != "" && !isFetching && items->Array.length == 0 && !isError {
    items
    ->Array.push(S.Empty({key: "empty", message: l(Lingui.msg({message: "No results"}))}))
    ->ignore
  }
  let renderItems = React.useCallback4(({U.InnerFlatList.item: item}) =>
    switch item {
    | S.ExistingChat({key, convo}) =>
      switch renderProfileCard {
      | Some(_) => React.null
      | None =>
        <C.ExistingChatCard
          key
          convo
          moderationOpts={moderationOpts->Nullable.toOption->Option.getUnsafe}
          onPress={id => (onSelectChat->Option.getUnsafe)(Convo({id: id}))}
        />
      }
    | S.Profile({key, profile}) =>
      switch renderProfileCard {
      | Some(render) => React.jsxKeyed(React.fragment, {children: render(item)}, ~key, ())
      | None =>
        <C.DefaultProfileCard
          key
          profile
          moderationOpts={moderationOpts->Nullable.toOption->Option.getUnsafe}
          onPress={did => (onSelectChat->Option.getUnsafe)(User({did: did}))}
        />
      }
    | S.Placeholder({key}) => <C.Skeleton key />
    | S.Empty({key, message}) =>
      React.jsxKeyed(EmptyMemberList.\"EmptyMemberList", {message: message}, ~key, ())
    | S.Error({key}) =>
      <U.Error key message={l(Lingui.msg({message: "Failed to load profiles"}))} />
    }
  , (moderationOpts, onSelectChat, renderProfileCard, l))
  React.useLayoutEffect0(() => {
    if A.isWeb {
      A.setImmediate(() =>
        switch inputRef.current {
        | Nullable.Value(input) => input->NativeTextInput.focus
        | _ => ()
        }
      )->ignore
    }
    None
  })
  let listHeader = U.useMemo7(() =>
    <U.LayoutView
      onLayout={e => setHeaderHeight(e.nativeEvent["layout"].height)}
      style={Style.Array([
        Ui.relative,
        Ui.web(A.ptLg),
        Ui.native(A.pt4xl),
        A.android(
          obj(
            dict{
              "borderTopLeftRadius": V.toUnknown(Ui.roundedMd->A.borderRadius),
              "borderTopRightRadius": V.toUnknown(Ui.roundedMd->A.borderRadius),
            },
          ),
        ),
        Ui.pbXs,
        DmRequestListUi.pxLg,
        A.borderB,
        Style.Object(t.atoms.border_contrast_low),
        Style.Object(t.atoms.bg),
      ])}
    >
      <View style={Style.Array([Ui.relative, Ui.native(Ui.alignCenter), Ui.justifyCenter])}>
        <Ui.Text
          style={Style.Array([
            Ui.z10,
            ConversationSettingsUi.textLg,
            DmInfoPanelUi.fontBold,
            Ui.leadingTight,
            Style.Object(t.atoms.text_contrast_high),
          ])}
        >
          {React.string(title)}
        </Ui.Text>
        {A.isWeb
          ? <U.CloseButton
              label={l(Lingui.msg({message: "Close"}))}
              size=#small
              shape=#round
              variant=#ghost
              color=#secondary
              style={Style.Array([
                Ui.absolute,
                Ui.z20,
                Ui.web(obj(dict{"right": V.toUnknown(-4.)})),
                Ui.native(obj(dict{"right": V.toUnknown(0.)})),
                Ui.native(
                  obj(
                    dict{
                      "height": V.toUnknown(32.),
                      "width": V.toUnknown(32.),
                      "borderRadius": V.toUnknown(16.),
                    },
                  ),
                ),
              ])}
              onPress={() => control->BadgeUi.close}
            >
              <A.ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#md />
            </U.CloseButton>
          : React.null}
      </View>
      <View style=?{Style.optionalProp(Ui.web(Style.Array([A.ptXs])))}>
        {React.jsx(
          C.\"SearchInput",
          {
            inputRef,
            value: searchText,
            onChangeText: text => {
              setSearchText(text)
              switch listRef.current {
              | Nullable.Value(list) => list->A.scrollToOffset({offset: 0., animated: false})
              | _ => ()
              }
            },
            onEscape: control->A.rawClose,
          },
        )}
      </View>
    </U.LayoutView>
  , (
    t.atoms.border_contrast_low,
    t.atoms.bg,
    t.atoms.text_contrast_high,
    l,
    title,
    searchText,
    control,
  ))
  <U.InnerFlatList
    ref=listRef
    data=items
    renderItem=renderItems
    listHeaderComponent=listHeader
    stickyHeaderIndices={[0]}
    keyExtractor={S.itemKey}
    style={Style.Array([
      Ui.web(
        Style.Array([
          A.py0,
          obj(dict{"height": V.toUnknown("100vh"), "maxHeight": V.toUnknown(600.)}),
          A.px0,
        ]),
      ),
      Ui.native(obj(dict{"height": V.toUnknown("100%")})),
    ])}
    webInnerContentContainerStyle={A.py0}
    webInnerStyle={Style.Array([
      A.py0,
      obj(dict{"maxWidth": V.toUnknown(500.), "minWidth": V.toUnknown(200.)}),
    ])}
    scrollIndicatorInsets={{"top": headerHeight}}
    keyboardDismissMode=#"on-drag"
  />
}

let \"SearchablePeopleList" = React.component(\"SearchablePeopleList")
