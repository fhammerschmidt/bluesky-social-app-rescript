module U = InitiateChatFlowUi
module A = AddMembersFlowUi
module S = InitiateChatFlowState
module C = InitiateChatFlowCards
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module V = Bindings.JsValue
module P = DmProfilePickerUi
module Profile = Bindings.ProfileModeration
module Settings = ConversationSettingsUi
let obj = fields => Style.Object(fields)
let txt = React.string
let \"MAX_GROUP_NAME_GRAPHEME_LENGTH" = Settings.maxGroupNameLength

type props = {
  title: string,
  onSelectChat: string => unit,
  onSelectGroupChat: (array<string>, string) => unit,
  startInGroupChat?: bool,
  showRecentConvos?: bool,
  onSelectExistingChat?: string => unit,
  sortByMessageDeclaration?: bool,
}

let \"InitiateChatFlow" = (
  {
    title,
    onSelectChat,
    onSelectGroupChat,
    ?startInGroupChat,
    ?showRecentConvos,
    ?onSelectExistingChat,
    ?sortByMessageDeclaration,
  }: props,
) => {
  let startInGroupChat = startInGroupChat->Option.getOr(false)
  let showRecentConvos = showRecentConvos->Option.getOr(false)
  let sortByMessageDeclaration = sortByMessageDeclaration->Option.getOr(false)
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let moderationOpts = DmInfoPanelUi.useModerationOpts()
  let control = A.useDialogContext()
  let (headerHeight, setHeaderHeight) = A.useNumberState(0.)
  let (footerHeight, setFooterHeight) = A.useNumberState(0.)
  let listRef = React.useRef(Nullable.null)
  let {currentAccount} = DmInfoPanelUi.useSession()
  let aa = U.useAgeAssurance()
  let inputRef = React.useRef(Nullable.null)
  let accountTooNewPromptControl = U.useDialogControl()
  let {data: convos, isError: isConvosError} = U.useConvos({
    enabled: showRecentConvos,
    status: #accepted,
    lockStatus: #unlocked,
  })
  let {data: chatStatus} = U.useStatus()
  let canCreateGroups =
    chatStatus
    ->Nullable.toOption
    ->Option.flatMap(status => status.canCreateGroups->Nullable.toOption)
    ->Option.getOr(true)
  let groupMemberLimit =
    chatStatus
    ->Nullable.toOption
    ->Option.flatMap(status => status.groupMemberLimit->Nullable.toOption)
  let (state, dispatch) = React.useReducer(
    S.reducer,
    {
      chatState: startInGroupChat ? S.NewGroupChat : S.NewChat,
      screenTitle: startInGroupChat ? l(Lingui.msg({message: "New group chat"})) : title,
      groupChatDids: [],
      groupChatProfiles: [],
      groupName: "",
      searchText: "",
    },
  )
  let {chatState, screenTitle, groupChatDids, groupChatProfiles, groupName, searchText} = state
  let {data: results, isError, isFetching, isPlaceholderData} = U.useAutocomplete(
    searchText,
    true,
    12.,
  )
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let {data: follows} = U.useFollows(currentDid)
  let {groups: matchingGroups, isLoading: isLoadingGroups} = UseGroupChatSearch.useGroupChatSearch({
    searchText,
    enabled: showRecentConvos && onSelectExistingChat->Option.isSome && chatState == S.NewChat,
    isPeopleLoading: isPlaceholderData,
  })
  let isSearchPending =
    (isPlaceholderData &&
    switch results {
    | Nullable.Value(results) => results->Array.length == 0
    | _ => true
    }) || isLoadingGroups
  let newGroupChatTitle = l(Lingui.msg({message: "New group chat"}))
  let groupNameTitle = l(Lingui.msg({message: "Group name"}))
  let animate = () =>
    Bindings.NativeApi.LayoutAnimation.configureNext(
      Bindings.NativeApi.LayoutAnimation.easeInEaseOut,
    )
  let onRemoveDid = React.useCallback2(did => {
    animate()
    dispatch(S.removeDid(state, did))
  }, (groupChatDids, groupChatProfiles))
  let items = U.useMemo15(
    () =>
      S.buildItems(
        ~state,
        ~isError,
        ~convos,
        ~l,
        ~results,
        ~currentDid,
        ~follows,
        ~groupChatDisabled=aa.flags.groupChatDisabled,
        ~showRecentConvos,
        ~isConvosError,
        ~sortByMessageDeclaration,
        ~matchingGroups,
        ~isSearchPending,
      ),
    (
      isError,
      chatState,
      convos,
      searchText,
      l,
      groupChatProfiles,
      results,
      currentDid,
      follows,
      aa.flags.groupChatDisabled,
      showRecentConvos,
      isConvosError,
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
  let handlePressBack = React.useCallback4(() =>
    switch chatState {
    | S.NewChat => control->BadgeUi.close
    | S.NewGroupChat =>
      animate()
      dispatch(S.GoBackFromNewGroupChat({screenTitle: title}))
    | S.GroupName =>
      animate()
      dispatch(S.GoBackFromGroupName({screenTitle: newGroupChatTitle}))
    }
  , (chatState, control, newGroupChatTitle, title))
  let handlePressNewGroupChat = React.useCallback3(() =>
    if !canCreateGroups {
      accountTooNewPromptControl->BadgeUi.openDialog
    } else {
      animate()
      dispatch(S.StartNewGroupChat({screenTitle: newGroupChatTitle}))
    }
  , (accountTooNewPromptControl, canCreateGroups, newGroupChatTitle))
  let handlePressNext = React.useCallback1(() => {
    animate()
    dispatch(S.StartNameGroup({screenTitle: groupNameTitle}))
  }, [groupNameTitle])
  let handlePressConfirm = React.useCallback3(
    () => onSelectGroupChat(groupChatDids, groupName),
    (groupChatDids, groupName, onSelectGroupChat),
  )
  let setGroupName = newGroupName => dispatch(S.NameGroup({groupName: newGroupName}))
  let renderItems = U.useCallback7(({U.InnerFlatList.item: item}) =>
    switch item {
    | S.NewGroupChat({key}) =>
      <C.NewGroupChatButton key onPress=handlePressNewGroupChat dimmed={!canCreateGroups} />
    | S.Label({key, message}) =>
      React.jsxKeyed(UserLabel.\"UserLabel", {message: message}, ~key, ())
    | S.ExistingChat({key, convo}) =>
      switch onSelectExistingChat {
      | Some(onPress) if showRecentConvos =>
        <C.ExistingChatCard
          key convo moderationOpts={moderationOpts->Nullable.toOption->Option.getUnsafe} onPress
        />
      | _ => React.null
      }
    | S.Profile({key, profile}) =>
      switch chatState {
      | S.NewChat =>
        <C.DefaultProfileCard
          key
          profile
          moderationOpts={moderationOpts->Nullable.toOption->Option.getUnsafe}
          onPress=onSelectChat
        />
      | S.NewGroupChat =>
        React.jsxKeyed(
          GroupChatProfileCard.\"GroupChatProfileCard",
          {profile, moderationOpts: moderationOpts->Nullable.toOption->Option.getUnsafe},
          ~key,
          (),
        )
      | S.GroupName =>
        <C.GroupChatMemberProfileCard
          key profile moderationOpts={moderationOpts->Nullable.toOption->Option.getUnsafe}
        />
      }
    | S.Placeholder({key}) =>
      React.jsxKeyed(ProfileCardSkeleton.\"ProfileCardSkeleton", dict{}, ~key, ())
    | S.Empty({key, message}) =>
      React.jsxKeyed(EmptyMemberList.\"EmptyMemberList", {message: message}, ~key, ())
    | S.Error(_) => React.null
    }
  , (
    canCreateGroups,
    chatState,
    handlePressNewGroupChat,
    moderationOpts,
    onSelectChat,
    onSelectExistingChat,
    showRecentConvos,
  ))
  React.useLayoutEffect0(() => {
    if A.isWeb {
      A.setImmediate(() =>
        switch inputRef.current {
        | Nullable.Value(input) => input->Bindings.NativeTextInput.focus
        | _ => ()
        }
      )->ignore
    }
    None
  })
  let groupNameTooLong = Settings.isOverMaxGraphemeCount({
    text: groupName,
    maxCount: \"MAX_GROUP_NAME_GRAPHEME_LENGTH",
  })
  let buttonLabel = l(Lingui.msg({message: "Continue to group name"}))
  let buttonText = l(Lingui.msg({message: "Next"}))
  let showButton = chatState == S.NewGroupChat && groupChatProfiles->Array.length > 0
  let (
    buttonLabel,
    buttonText,
    handleButtonPress,
    showButton,
    isButtonDisabled,
  ) = switch chatState {
  | S.GroupName => (
      l(Lingui.msg({message: "Create group chat"})),
      l(Lingui.msg({message: "Create"})),
      handlePressConfirm,
      true,
      groupName == "" || groupNameTooLong,
    )
  | _ => (buttonLabel, buttonText, handlePressNext, showButton, !showButton)
  }
  let showChatProfileTabs = chatState == S.NewGroupChat && groupChatProfiles->Array.length > 0
  let listHeader = U.useMemo21(() =>
    <A.LayoutView onLayout={e => setHeaderHeight(e.nativeEvent["layout"].height)}>
      <View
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
          DmRequestListUi.pxLg,
          chatState != S.GroupName ? Ui.pbXs : Ui.pbLg,
          chatState != S.GroupName ? A.borderB : Style.False,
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
          ])}
        >
          {A.isNative
            ? <A.Button
                label={l(Lingui.msg({message: "Back"}))}
                size=#large
                shape=#round
                variant=#ghost
                color=#secondary
                style={Style.Array([Ui.native(Style.Array([Ui.absolute, Ui.z20]))])}
                onPress=handlePressBack
              >
                <A.ButtonIcon icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} size=#lg />
              </A.Button>
            : React.null}
          <Ui.Text
            style={Style.Array([
              P.flexGrow,
              Ui.z10,
              Settings.textLg,
              DmInfoPanelUi.fontBold,
              Ui.leadingTight,
              Style.Object(t.atoms.text_contrast_high),
              Ui.textCenter,
              A.px5xl,
            ])}
          >
            {txt(screenTitle)}
          </Ui.Text>
          {A.isWeb
            ? <A.Button
                label={l(Lingui.msg({message: "Close"}))}
                size=#small
                shape=#round
                variant=#ghost
                color=#secondary
                style={Style.Array([Ui.absolute, Ui.z20, obj(dict{"right": V.toUnknown(-4.)})])}
                onPress={() => control->BadgeUi.close}
              >
                <A.ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#md />
              </A.Button>
            : showButton
            ? <A.Button
              label=buttonLabel
              size=#small
              color=#primary
              style={Style.Array([
                Ui.native(Style.Array([Ui.absolute, Ui.z20, obj(dict{"right": V.toUnknown(8.)})])),
              ])}
              disabled=isButtonDisabled
              onPress=handleButtonPress
            >
              <DmRequestListUi.ButtonText>{txt(buttonText)}</DmRequestListUi.ButtonText>
            </A.Button>
            : React.null}
        </View>
        <View style={Style.Array([Ui.web(A.ptXs), Ui.native(A.ptMd)])}>
          {chatState == S.GroupName
            ? <View style={Style.Array([Ui.wFull, Ui.relative, Ui.web(A.ptMd), Ui.native(U.ptXl)])}>
                <Settings.TextFieldRoot isInvalid=groupNameTooLong>
                  <U.TextFieldInput
                    label={l(Lingui.msg({message: "Group name"}))}
                    value=groupName
                    returnKeyType=#next
                    keyboardAppearance={t.scheme}
                    selectTextOnFocus={A.isNative}
                    autoFocus=false
                    accessibilityRole=#text
                    clearButtonMode=#"while-editing"
                    autoCorrect=false
                    autoComplete=#off
                    autoCapitalize=#none
                    onChangeText=setGroupName
                    onSubmitEditing={isButtonDisabled ? None : Some(handleButtonPress)}
                  />
                </Settings.TextFieldRoot>
                {groupNameTooLong
                  ? <Ui.Text
                      style={Style.Array([
                        Ui.textSm,
                        Ui.mtXs,
                        Ui.fontSemiBold,
                        obj(dict{"color": V.toUnknown(t.palette->DmStatusUi.negative400)}),
                      ])}
                    >
                      {Lingui.trans(
                        Lingui.msg({
                          message: `Group name is too long. ${InviteLinkUi.pluralOtherText(
                              \"MAX_GROUP_NAME_GRAPHEME_LENGTH",
                              {other: "The maximum number of characters is #."},
                            )}`,
                        }),
                      )}
                    </Ui.Text>
                  : React.null}
              </View>
            : React.jsx(
                UserSearchInput.\"UserSearchInput",
                {
                  inputRef,
                  value: searchText,
                  onChangeText: text => {
                    dispatch(S.SetSearchText({searchText: text}))
                    switch listRef.current {
                    | Nullable.Value(list) => list->A.scrollToOffset({offset: 0., animated: false})
                    | _ => ()
                    }
                  },
                  onEscape: control->A.rawClose,
                },
              )}
        </View>
      </View>
      {showChatProfileTabs
        ? <View style={Style.Array([U.pbSm, A.ptMd, Style.Object(t.atoms.bg)])}>
            {React.jsx(
              ChatProfileTabs.\"ChatProfileTabs",
              {testID: "newGroupChatMembers", profiles: groupChatProfiles, onRemove: onRemoveDid},
            )}
          </View>
        : React.null}
    </A.LayoutView>
  , (
    chatState,
    t.atoms.border_contrast_low,
    t.atoms.bg,
    t.atoms.text_contrast_high,
    t.scheme,
    l,
    handlePressBack,
    screenTitle,
    showButton,
    buttonLabel,
    isButtonDisabled,
    handleButtonPress,
    buttonText,
    groupName,
    groupNameTooLong,
    t.palette->DmStatusUi.negative400,
    searchText,
    control,
    showChatProfileTabs,
    groupChatProfiles,
    onRemoveDid,
  ))
  let setGroupChatMembers = dids => {
    animate()
    dispatch(S.setMembers(state, items, dids))
  }
  <U.ToggleGroup
    values=groupChatDids
    onChange=setGroupChatMembers
    kind=#checkbox
    maxSelections={switch groupMemberLimit {
    | Some(limit) if V.isTruthy(limit) => Some(limit -. 1.)
    | _ => None
    }}
    label={chatState == S.NewGroupChat
      ? l(Lingui.msg({message: "Select group chat members"}))
      : l(Lingui.msg({message: "Start chat"}))}
    style={Ui.web(Style.Array([A.contents]))}
  >
    <U.BasicPrompt
      control=accountTooNewPromptControl
      title={l(Lingui.msg({message: "Your account is too new"}))}
      description={l(
        Lingui.msg({
          message: "Your account must be at least 7 days old to create a new group chat.",
        }),
      )}
      confirmButtonCta={l(Lingui.msg({message: "Okay"}))}
      onConfirm={() => ()}
      showCancel=false
    />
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
      webInnerContentContainerStyle={Style.Array([
        A.py0,
        obj(dict{"paddingBottom": V.toUnknown(footerHeight)}),
      ])}
      webInnerStyle={Style.Array([
        A.py0,
        obj(dict{"maxWidth": V.toUnknown(500.), "minWidth": V.toUnknown(200.)}),
      ])}
      scrollIndicatorInsets={{top: headerHeight, bottom: footerHeight}}
      keyboardDismissMode=#"on-drag"
      footer={A.isWeb && chatState != S.NewChat
        ? <A.FlatListFooter onLayout={e => setFooterHeight(e.nativeEvent["layout"].height)}>
            <View
              style={Style.Array([Ui.flexRow, Ui.alignCenter, InviteTextButtonUi.justifyBetween])}
            >
              <A.Button
                label={l(Lingui.msg({message: "Back"}))}
                size=#small
                color=#secondary
                onPress=handlePressBack
              >
                <A.ButtonIcon icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} size=#md />
                <DmRequestListUi.ButtonText>
                  {txt(" ")}
                  {Lingui.trans(Lingui.msg({message: "Back"}))}
                </DmRequestListUi.ButtonText>
              </A.Button>
              <A.Button
                label=buttonLabel
                size=#small
                color=#primary
                disabled=isButtonDisabled
                onPress=handleButtonPress
              >
                <DmRequestListUi.ButtonText>
                  {txt(buttonText)}
                  {txt(" ")}
                </DmRequestListUi.ButtonText>
                {chatState != S.GroupName
                  ? <A.ButtonIcon
                      icon={SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"} size=#md
                    />
                  : React.null}
              </A.Button>
            </View>
          </A.FlatListFooter>
        : React.null}
    />
  </U.ToggleGroup>
}

let \"InitiateChatFlow" = React.component(\"InitiateChatFlow")
