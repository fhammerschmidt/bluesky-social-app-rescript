module U = AddMembersFlowUi
module S = AddMembersFlowState
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module Picker = DmProfilePickerUi
module Dm = DmRequestListUi
module Settings = ConversationSettingsUi

type props = {
  convo: Util.convoWithDetails,
  title: string,
  onAddMembers: (array<string>, array<Profile.view>) => unit,
}

let obj = fields => Style.Object(fields)
let txt = React.string

let \"AddMembersFlow" = ({convo, title, onAddMembers}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let moderationOpts = DmInfoPanelUi.useModerationOpts()
  let {currentAccount} = DmInfoPanelUi.useSession()
  let control = U.useDialogContext()
  let (headerHeight, setHeaderHeight) = U.useNumberState(0.)
  let (footerHeight, setFooterHeight) = U.useNumberState(0.)
  let listRef = React.useRef(Nullable.null)
  let inputRef = React.useRef(Nullable.null)
  let (state, dispatch) = React.useReducer(
    S.reducer,
    {groupChatDids: [], groupChatProfiles: [], searchText: ""},
  )
  let {groupChatDids, groupChatProfiles, searchText} = state
  let {data: autocompleteResults, isError, isFetching: isAutocompleteFetching} = U.useAutocomplete(
    searchText,
    true,
    12.,
  )
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let {data: follows} = U.useFollows(currentDid)
  let {data: ?memberListData, isPending: isMemberListPending} = U.useMembers({
    convoId: convo.view.id,
    placeholderData: convo.members,
  })
  let memberListData = memberListData->Option.getOr([])
  let memberDidSet = React.useMemo1(
    () => memberListData->Array.map(Profile.did)->Set.fromArray,
    [memberListData],
  )
  let remainingSlots = U.max(
    0.,
    (convo->Settings.details).memberLimit -. Int.toFloat(memberListData->Array.length),
  )
  let onRemoveDid = React.useCallback2(did => {
    Bindings.NativeApi.LayoutAnimation.configureNext(
      Bindings.NativeApi.LayoutAnimation.easeInEaseOut,
    )
    dispatch(S.removeDid(state, did))
  }, (groupChatDids, groupChatProfiles))
  let items = U.useMemo9(
    () =>
      S.buildItems(
        ~autocompleteResults,
        ~currentDid,
        ~follows,
        ~isAutocompleteFetching,
        ~isError,
        ~isMemberListPending,
        ~l,
        ~memberDidSet,
        ~searchText,
      ),
    (
      autocompleteResults,
      currentDid,
      follows,
      isAutocompleteFetching,
      isError,
      isMemberListPending,
      l,
      memberDidSet,
      searchText,
    ),
  )
  let handlePressBack = React.useCallback1(() => control->BadgeUi.close, [control])
  let handlePressAdd = React.useCallback3(
    () => onAddMembers(groupChatDids, groupChatProfiles),
    (groupChatDids, groupChatProfiles, onAddMembers),
  )
  let renderItems = React.useCallback1(({U.InnerFlatList.item: item}) =>
    switch item {
    | S.Label({key, message}) =>
      React.jsxKeyed(UserLabel.\"UserLabel", {message: message}, ~key, ())
    | S.Profile({key, profile}) =>
      React.jsxKeyed(
        GroupChatProfileCard.\"GroupChatProfileCard",
        {profile, moderationOpts: moderationOpts->Nullable.toOption->Option.getUnsafe},
        ~key,
        (),
      )
    | S.Placeholder({key}) =>
      React.jsxKeyed(ProfileCardSkeleton.\"ProfileCardSkeleton", dict{}, ~key, ())
    | S.Loading(_) =>
      <View style={Style.Array([Dm.pxLg, Picker.pyXl, Ui.alignCenter])}>
        <U.Loader size=#lg />
      </View>
    | S.Empty({key, message}) =>
      React.jsxKeyed(EmptyMemberList.\"EmptyMemberList", {message: message}, ~key, ())
    }
  , [moderationOpts])
  React.useLayoutEffect0(() => {
    if U.isWeb {
      U.setImmediate(() =>
        switch inputRef.current {
        | Nullable.Value(input) => input->Bindings.NativeTextInput.focus
        | _ => ()
        }
      )->ignore
    }
    None
  })
  let buttonLabel = l(Lingui.msg({message: "Continue to group name"}))
  let buttonText = l(Lingui.msg({message: "Next"}))
  let showButton = groupChatProfiles->Array.length > 0
  let isButtonDisabled = !showButton
  let showChatProfileTabs = showButton
  let listHeader = U.useMemo15(() =>
    <U.LayoutView onLayout={e => setHeaderHeight(e.nativeEvent["layout"].height)}>
      <View
        style={Style.Array([
          Ui.relative,
          Ui.web(U.ptLg),
          Ui.native(U.pt4xl),
          U.android(
            obj(
              dict{
                "borderTopLeftRadius": JsValue.toUnknown(Ui.roundedMd->U.borderRadius),
                "borderTopRightRadius": JsValue.toUnknown(Ui.roundedMd->U.borderRadius),
              },
            ),
          ),
          Dm.pxLg,
          U.borderB,
          Style.Object(t.atoms.border_contrast_low),
          Style.Object(t.atoms.bg),
        ])}
      >
        <View
          style={Style.Array([
            Ui.flexRow,
            Ui.gapSm,
            Ui.relative,
            Ui.alignCenter,
            InviteTextButtonUi.justifyBetween,
            Ui.web(Ui.pbLg),
          ])}
        >
          {U.isNative
            ? <U.Button
                label={l(Lingui.msg({message: "Back"}))}
                size=#large
                shape=#round
                variant=#ghost
                color=#secondary
                style={Style.Array([Ui.native(Style.Array([Ui.absolute, Ui.z20]))])}
                onPress=handlePressBack
              >
                <U.ButtonIcon icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} size=#lg />
              </U.Button>
            : React.null}
          <Ui.Text
            style={Style.Array([
              Picker.flexGrow,
              Ui.z10,
              Settings.textLg,
              DmInfoPanelUi.fontBold,
              Ui.leadingTight,
              Style.Object(t.atoms.text_contrast_high),
              Ui.textCenter,
              U.px5xl,
            ])}
          >
            {txt(title)}
          </Ui.Text>
          {U.isWeb
            ? <U.Button
                label={l(Lingui.msg({message: "Close"}))}
                size=#small
                shape=#round
                variant=#ghost
                color=#secondary
                style={Style.Array([
                  Ui.absolute,
                  Ui.z20,
                  obj(dict{"right": JsValue.toUnknown(-4.)}),
                ])}
                onPress={() => control->BadgeUi.close}
              >
                <U.ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#lg />
              </U.Button>
            : showButton
            ? <U.Button
              label=buttonLabel
              size=#small
              color=#primary
              style={Style.Array([
                Ui.native(
                  Style.Array([Ui.absolute, Ui.z20, obj(dict{"right": JsValue.toUnknown(8.)})]),
                ),
              ])}
              disabled=isButtonDisabled
              onPress=handlePressAdd
            >
              <DmRequestListUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Add"}))}
              </DmRequestListUi.ButtonText>
            </U.Button>
            : React.null}
        </View>
        <View style={Style.Array([Ui.web(U.ptXs), Ui.native(U.ptMd)])}>
          {React.jsx(
            UserSearchInput.\"UserSearchInput",
            {
              inputRef,
              value: searchText,
              onChangeText: text => {
                dispatch(S.SetSearchText({searchText: text}))
                switch listRef.current {
                | Nullable.Value(list) => list->U.scrollToOffset({offset: 0., animated: false})
                | _ => ()
                }
              },
              onEscape: control->U.rawClose,
            },
          )}
        </View>
      </View>
      {showChatProfileTabs
        ? <View
            style={Style.Array([InviteTextButtonUi.padBottomSm, U.ptMd, Style.Object(t.atoms.bg)])}
          >
            {React.jsx(
              ChatProfileTabs.\"ChatProfileTabs",
              {testID: "newGroupChatMembers", profiles: groupChatProfiles, onRemove: onRemoveDid},
            )}
          </View>
        : React.null}
    </U.LayoutView>
  , (
    buttonLabel,
    control,
    groupChatProfiles,
    handlePressAdd,
    handlePressBack,
    isButtonDisabled,
    l,
    onRemoveDid,
    searchText,
    showButton,
    showChatProfileTabs,
    t.atoms.bg,
    t.atoms.border_contrast_low,
    t.atoms.text_contrast_high,
    title,
  ))
  let setGroupChatMembers = dids => {
    Bindings.NativeApi.LayoutAnimation.configureNext(
      Bindings.NativeApi.LayoutAnimation.easeInEaseOut,
    )
    dispatch(S.setMembers(state, items, dids))
  }
  <U.ToggleGroup
    values=groupChatDids
    onChange=setGroupChatMembers
    kind=#checkbox
    maxSelections=remainingSlots
    label={l(Lingui.msg({message: "Add group chat members"}))}
    style={Ui.web(Style.Array([U.contents]))}
  >
    <U.InnerFlatList
      ref=listRef
      data=items
      renderItem=renderItems
      listHeaderComponent=listHeader
      stickyHeaderIndices={[0]}
      listEmptyComponent={isMemberListPending || isAutocompleteFetching
        ? Some(
            <View style={Style.Array([Ui.flex1, Ui.alignCenter, Ui.justifyCenter])}>
              <U.Loader size=#xl />
            </View>,
          )
        : None}
      keyExtractor=S.itemKey
      style={Style.Array([
        Ui.web(
          Style.Array([
            U.py0,
            obj(dict{"height": JsValue.toUnknown("100vh"), "maxHeight": JsValue.toUnknown(600.)}),
            U.px0,
          ]),
        ),
        Ui.native(obj(dict{"height": JsValue.toUnknown("100%")})),
      ])}
      contentContainerStyle={items->Array.length == 0
        ? Some(obj(dict{"flexGrow": JsValue.toUnknown(1.)}))
        : None}
      webInnerContentContainerStyle={Style.Array([
        U.py0,
        obj(dict{"paddingBottom": JsValue.toUnknown(footerHeight)}),
        items->Array.length == 0 ? obj(dict{"flexGrow": JsValue.toUnknown(1.)}) : Style.False,
      ])}
      webInnerStyle={Style.Array([
        U.py0,
        obj(dict{"maxWidth": JsValue.toUnknown(500.), "minWidth": JsValue.toUnknown(200.)}),
      ])}
      scrollIndicatorInsets={{top: headerHeight, bottom: footerHeight}}
      keyboardDismissMode=#"on-drag"
      footer={U.isWeb
        ? <U.FlatListFooter onLayout={e => setFooterHeight(e.nativeEvent["layout"].height)}>
            <View
              style={Style.Array([Ui.flexRow, Ui.alignCenter, InviteTextButtonUi.justifyBetween])}
            >
              <U.Button
                label={l(Lingui.msg({message: "Back"}))}
                size=#small
                color=#secondary
                onPress=handlePressBack
              >
                <U.ButtonIcon icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} size=#md />
                <DmRequestListUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Back"}))}
                </DmRequestListUi.ButtonText>
              </U.Button>
              <U.Button
                label=buttonLabel
                size=#small
                color=#primary
                disabled=isButtonDisabled
                onPress=handlePressAdd
              >
                <DmRequestListUi.ButtonText>
                  {txt(buttonText)}
                  {txt(" ")}
                </DmRequestListUi.ButtonText>
              </U.Button>
            </View>
          </U.FlatListFooter>
        : React.null}
    />
  </U.ToggleGroup>
}

let \"AddMembersFlow" = React.component(\"AddMembersFlow")
