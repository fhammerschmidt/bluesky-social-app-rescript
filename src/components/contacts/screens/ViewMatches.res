module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Contacts = Bindings.ExpoContacts

@tag("type")
type item =
  | @as("matches header") MatchesHeader({count: int})
  | @as("match") Match({@as("match") matched: ContactsFlowState.matched})
  | @as("contacts header") ContactsHeader({})
  | @as("contact") Contact({contact: Contacts.contact})
  | @as("no matches header") NoMatchesHeader({})
  | @as("search empty state") SearchEmpty({query: string})
  | @as("totally empty state") TotallyEmpty({})

@get external itemType: item => string = "type"
@get external itemCount: item => float = "count"

let keyExtractor = item =>
  switch item {
  | Contact({contact}) => Contacts.id(contact)
  | Match({matched: match}) => Profile.did(match.profile)
  | _ => itemType(item)
  }

module List = {
  type renderItem = {item: item}

  type props = {
    ref: React.ref<Nullable.t<AddMembersFlowUi.listMethods>>,
    data: array<item>,
    renderItem: renderItem => React.element,
    @as("ListFooterComponent") listFooterComponent: option<React.element>,
    keyExtractor: item => string,
    keyboardDismissMode: [#interactive],
    automaticallyAdjustKeyboardInsets: bool,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module SearchInput = {
  type props = {
    placeholder: string,
    value: string,
    onFocus: unit => unit,
    onBlur: unit => unit,
    onChangeText: string => unit,
    onClearText: unit => unit,
  }

  @module("#/components/forms/SearchInput") external make: React.component<props> = "SearchInput"
}

module Loader = {
  @module("#/components/Loader") external icon: TEMPLATE.icon = "Loader"
}

@get external contacts: ContactsFlowState.state => array<Contacts.contact> = "contacts"
@get external matches: ContactsFlowState.state => array<ContactsFlowState.matched> = "matches"
@get external dismissedMatches: ContactsFlowState.state => array<string> = "dismissedMatches"
@module("#/alf") @scope(("tokens", "space")) external spaceMd: float = "md"

let buildItems = (
  matches: array<ContactsFlowState.matched>,
  contacts: array<Contacts.contact>,
  search,
  searchFocused,
) => {
  let all = []
  if searchFocused || String.length(search) > 0 {
    for match of matches {
      if (
        String.length(search) == 0 ||
        Profile.displayName(match.profile)
        ->Option.getOr("")
        ->String.toLocaleLowerCase
        ->String.includes(String.toLocaleLowerCase(search)) ||
        Profile.handle(match.profile)
        ->String.toLocaleLowerCase
        ->String.includes(String.toLocaleLowerCase(search))
      ) {
        all->Array.push(Match({matched: match}))->ignore
      }
    }
    for contact of contacts {
      if (
        String.length(search) == 0 ||
          [Contacts.firstNameLabel(contact), Contacts.lastNameLabel(contact)]
          ->Array.filterMap(value =>
            switch value {
            | Nullable.Value(text) if text != "" => Some(text)
            | _ => None
            }
          )
          ->Array.join(" ")
          ->String.toLocaleLowerCase
          ->String.includes(String.toLocaleLowerCase(search))
      ) {
        all->Array.push(Contact({contact: contact}))->ignore
      }
    }
    if Array.length(all) == 0 {
      all->Array.push(SearchEmpty({query: search}))->ignore
    }
  } else {
    if Array.length(matches) > 0 {
      all->Array.push(MatchesHeader({count: Array.length(matches)}))->ignore
      for match of matches {
        all->Array.push(Match({matched: match}))->ignore
      }
      if Array.length(contacts) > 0 {
        all->Array.push(ContactsHeader({}))->ignore
      }
    } else if Array.length(contacts) > 0 {
      all->Array.push(NoMatchesHeader({}))->ignore
    }
    for contact of contacts {
      all->Array.push(Contact({contact: contact}))->ignore
    }
    if Array.length(all) == 0 {
      all->Array.push(TotallyEmpty({}))->ignore
    }
  }
  all
}

type props = ContactDiscoveryUi.viewMatchesProps

let \"ViewMatches" = React.component(({state, dispatch, context, onNext}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let gutter = ContactVerificationUi.useGutters((0., #wide))
  let moderationOpts = ListQueryContext.useModerationOpts()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let pdsClient = AccountDataDialogsUi.usePdsClient()
  let client = ListQueryContext.useAppviewClient()
  let insets = Bindings.NativeSafeArea.useInsets()
  let listRef = React.useRef(Nullable.null)
  let (search, setSearch) = React.useState(() => "")
  let {
    state: searchFocused,
    onIn: onFocus,
    onOut: onBlur,
  } = UseInteractionState.useInteractionState()

  // Pass the match data through the query so it enters the shadow state.
  let allMatches = FindContactsQueries.useMatchesPassthroughQuery(matches(state))
  let matches =
    allMatches->Array.filter(match =>
      !(dismissedMatches(state)->Array.includes(Profile.did(match.profile)))
    )
  let followableDids = matches->Array.map(match => Profile.did(match.profile))
  let (didFollowAll, setDidFollowAll) = React.useState(() => Array.length(followableDids) == 0)

  let cumulativeFollowCount = React.useRef(0.)
  let onFollow = React.useCallback2(() => {
    ax->PostUi.metric(
      "contacts:matches:follow",
      dict{"entryPoint": Bindings.JsValue.toUnknown(context)},
    )
    cumulativeFollowCount.current = cumulativeFollowCount.current + 1.
  }, (ax, context))

  let {mutate: followAll, isPending: isFollowingAll} = Bindings.ReactQuery.useActionMutation({
    mutationFn: async () => {
      for did of followableDids {
        FindContactsSettingsUi.updateProfileShadow(
          queryClient,
          did,
          {followingUri: Some("pending")},
        )
      }
      let uris = await Wait.wait(
        500.,
        FindContactsSettingsUi.bulkWriteFollows(pdsClient, client, followableDids),
      )
      for did of followableDids {
        FindContactsSettingsUi.updateProfileShadow(
          queryClient,
          did,
          {followingUri: uris->Map.get(did)},
        )
      }
      followableDids
    },
    onMutate: () =>
      ax->PostUi.metric(
        "contacts:matches:followAll",
        dict{
          "followCount": Bindings.JsValue.toUnknown(Array.length(followableDids)),
          "entryPoint": Bindings.JsValue.toUnknown(context),
        },
      ),
    onSuccess: _ => {
      setDidFollowAll(_ => true)
      AccountSecurityUi.showSuccess(l(Lingui.msgTag`All friends followed!`), {kind: #success})
      cumulativeFollowCount.current =
        cumulativeFollowCount.current + Int.toFloat(Array.length(followableDids))
    },
    onError: _ => {
      AccountDataDialogsUi.showError(
        l(Lingui.msgTag`Failed to follow all your friends, please try again`),
        {kind: #error},
      )
      for did of followableDids {
        FindContactsSettingsUi.updateProfileShadow(queryClient, did, {followingUri: None})
      }
    },
  })

  let items = React.useMemo4(
    () => buildItems(matches, contacts(state), search, searchFocused),
    (matches, contacts(state), search, searchFocused),
  )
  let {mutate: dismissMatch} = Bindings.ReactQuery.useVariableLifecycleMutation({
    mutationFn: async did => {
      let _ = await RescriptAtproto.Client.call(
        client,
        FindContactsSettingsUi.dismissMatchMethod,
        {subject: did},
      )
    },
    onMutate: did => {
      ax->PostUi.metric(
        "contacts:matches:dismiss",
        dict{"entryPoint": Bindings.JsValue.toUnknown(context)},
      )
      dispatch(ContactsFlowState.Dismiss({payload: {did: did}}))
    },
    onSuccess: (_, did) => FindContactsQueries.optimisticRemoveMatch(queryClient, did),
    onError: (err, did) => {
      dispatch(ContactsFlowState.DismissFailed({payload: {did: did}}))
      if AccountSecurityUi.isNetworkError(err) {
        AccountDataDialogsUi.showError(
          l(Lingui.msgTag`Failed to hide suggestion, please check your internet connection`),
          {kind: #error},
        )
      } else {
        AccountSecurityUi.logError("Dismissing match failed", {safeMessage: err})
        AccountDataDialogsUi.showError(
          l(
            Lingui.msgTag`An error occurred while hiding suggestion. ${Lingui.Text(
              AccountSecurityUi.cleanError(err),
            )}`,
          ),
          {kind: #error},
        )
      }
    },
  })

  let renderItem = ({item}: List.renderItem) =>
    switch item {
    | Match({matched: match}) =>
      <ContactsMatchItem
        profile={match.profile}
        contact=?{match.contact}
        moderationOpts
        onRemoveSuggestion=dismissMatch
        onFollow
      />
    | Contact({contact}) => <ContactsContactItem contact context />
    | MatchesHeader({count}) =>
      <ContactMatchesPresentation.HeaderComponent
        titleText={Lingui.trans(
          Lingui.msg({
            message: Lingui.pluralText(
              itemCount(item),
              {one: "# friend found!", other: "# friends found!"},
            ),
          }),
        )}
      >
        {count > 1
          ? <FindContactsSettingsUi.Button
              label={l(Lingui.msgTag`Follow all`)}
              size=#small
              color=#primary_subtle
              onPress={() => followAll()}
              disabled={isFollowingAll || didFollowAll}
            >
              <BadgeUi.SizedButtonIcon
                icon={isFollowingAll
                  ? Loader.icon
                  : !didFollowAll
                  ? SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"
                  : SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"}
              />
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Follow all"}))}
              </BadgeUi.ButtonText>
            </FindContactsSettingsUi.Button>
          : Bindings.ReactElements.falseNode}
      </ContactMatchesPresentation.HeaderComponent>
    | ContactsHeader(_) =>
      <ContactMatchesPresentation.HeaderComponent
        titleText={Lingui.transWithComponents(
          Lingui.msg({message: "Invite friends <0/>"}),
          dict{"0": <InviteInfo iconStyle={Style.Object(t.atoms.text)} iconOffset=1. />},
        )}
        hasContentAbove=true
      />
    | NoMatchesHeader(_) =>
      <ContactMatchesPresentation.HeaderComponent
        titleText={React.string(l(Lingui.msgTag`You got here first`))}
        largeTitle=true
        subtitleText={Lingui.transWithComponents(
          Lingui.msg({
            message: "Bluesky is more fun with friends. Do you want to invite some of yours? <0/>",
          }),
          dict{
            "0": <InviteInfo
              iconStyle={Style.Object(t.atoms.text_contrast_medium)} iconOffset=2.
            />,
          },
        )}
      />
    | SearchEmpty({query}) => <ContactMatchesPresentation.SearchEmptyStateComponent query />
    | TotallyEmpty(_) => <ContactMatchesPresentation.TotallyEmptyStateComponent />
    }

  let first = items[0]
  let isSearchEmpty = switch first {
  | Some(SearchEmpty(_)) => true
  | _ => false
  }
  let isTotallyEmpty = switch first {
  | Some(TotallyEmpty(_)) => true
  | _ => false
  }
  let isEmpty = isSearchEmpty || isTotallyEmpty
  let scrollToTop = () =>
    switch listRef.current {
    | Nullable.Value(list) => AddMembersFlowUi.scrollToOffset(list, {offset: 0., animated: false})
    | _ => ()
    }
  <Bindings.NativeView style={Style.Array([RescriptUi.hFull])}>
    {context == #Standalone
      ? <LayoutHeaderUi.Outer noBottomBorder=true>
          <LayoutHeaderUi.BackButton />
          <LayoutHeaderUi.Content />
          <LayoutHeaderUi.Slot />
        </LayoutHeaderUi.Outer>
      : Bindings.ReactElements.falseNode}
    {!isTotallyEmpty
      ? <Bindings.NativeView
          style={Style.Array([
            gutter,
            RescriptUi.mbMd,
            context == #Onboarding ? Style.Array([RescriptUi.mtSm, RescriptUi.gapSm]) : Style.False,
          ])}
        >
          {context == #Onboarding
            ? <OnboardingContactsUi.Position />
            : Bindings.ReactElements.falseNode}
          <SearchInput
            placeholder={l(Lingui.msgTag`Search contacts`)}
            value=search
            onFocus={() => {
              onFocus()
              scrollToTop()
            }}
            onBlur={() => {
              onBlur()
              scrollToTop()
            }}
            onChangeText={text => {
              setSearch(_ => text)
              scrollToTop()
            }}
            onClearText={() => setSearch(_ => "")}
          />
        </Bindings.NativeView>
      : Bindings.ReactElements.falseNode}
    <List
      ref=listRef
      data=items
      renderItem
      listFooterComponent={!isEmpty ? Some(<Lists.Footer height={Nullable.make(20.)} />) : None}
      keyExtractor
      keyboardDismissMode=#interactive
      automaticallyAdjustKeyboardInsets=true
    />
    <Bindings.NativeView
      style={Style.Array([
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms.border_contrast_low),
        RescriptUi.borderT,
        RescriptUi.alignCenter,
        RescriptUi.alignStretch,
        gutter,
        RescriptUi.ptMd,
        Style.Object(dict{"paddingBottom": Bindings.JsValue.toUnknown(insets.bottom + spaceMd)}),
      ])}
    >
      <FindContactsSettingsUi.Button
        label={context == #Onboarding ? l(Lingui.msgTag`Next`) : l(Lingui.msgTag`Done`)}
        onPress={() => {
          if context == #Onboarding {
            ax->PostUi.metric(
              "onboarding:contacts:nextPressed",
              dict{
                "matchCount": Bindings.JsValue.toUnknown(Array.length(allMatches)),
                "followCount": Bindings.JsValue.toUnknown(cumulativeFollowCount.current),
                "dismissedMatchCount": Bindings.JsValue.toUnknown(
                  Array.length(dismissedMatches(state)),
                ),
              },
            )
          }
          onNext()
        }}
        size=#large
        color=#primary
      >
        <BadgeUi.ButtonText>
          {context == #Onboarding
            ? Lingui.trans(Lingui.msg({message: "Next"}))
            : Lingui.trans(Lingui.msg({message: "Done"}))}
        </BadgeUi.ButtonText>
      </FindContactsSettingsUi.Button>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"ViewMatches"
