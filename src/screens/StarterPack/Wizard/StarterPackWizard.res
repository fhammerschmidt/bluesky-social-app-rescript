module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi
module Graph = RescriptAtproto.Graph
module Pack = RescriptAtproto.StarterPackView
module Query = Bindings.ReactQuery
module WizardUi = StarterPackWizardUi
module State = StarterPackWizardState

module Container = {
  @react.component
  let make = (~children) => {
    let l = Lingui.useLingui().translate
    let (state, dispatch) = State.useWizardState()
    if state.currentStep == #Profiles || state.currentStep == #Feeds {
      <Bindings.NativeView style={Style.Array([Ui.flex1])}>{children}</Bindings.NativeView>
    } else {
      <Bindings.NativeKeyboardController.AwareScrollView
        style={Style.Array([Ui.flex1])} keyboardShouldPersistTaps=#handled
      >
        {children}
        {state.currentStep == #Details
          ? <WizardUi.FooterButton
              label={l(Lingui.msgTag`Next`)}
              variant=#solid
              color=#primary
              size=#large
              style={Style.Array([
                Ui.mxXl,
                Ui.mbLg,
                Style.Object(dict{"marginTop": Bindings.JsValue.toUnknown(35.)}),
              ])}
              onPress={() => dispatch(State.Next({}))}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Next`)}</BadgeUi.ButtonText>
            </WizardUi.FooterButton>
          : React.null}
      </Bindings.NativeKeyboardController.AwareScrollView>
    }
  }
}

type innerProps = {
  currentStarterPack: Nullable.t<State.pack>,
  currentListItems: Nullable.t<array<Graph.listItemView>>,
  profile: Profile.view,
  moderationOpts: Profile.options,
  fromDialog: bool,
  onSuccess: option<unit => unknown>,
}

type replaceParams = {name: string, rkey: string, @as("new") isNew?: bool}
@get @return(nullable) external stateName: State.state => option<string> = "name"
@get @return(nullable) external stateDescription: State.state => option<string> = "description"

module Inner = {
  let \"WizardInner" = React.component((
    {
      currentStarterPack,
      currentListItems,
      profile,
      moderationOpts,
      fromDialog,
      onSuccess,
    }: innerProps,
  ) => {
    let navigation = Bindings.ReactNavigation.useNavigation()
    let ax = PostUi.useAnalytics()
    let l = Lingui.useLingui().translate
    let (state, dispatch) = State.useWizardState()
    let {currentAccount} = ListQueryContext.useSession()
    let {data: currentProfile} = WizardUi.useProfileQuery({
      did: currentAccount->Nullable.toOption->Option.map(account => account.did),
      staleTime: 0.,
    })
    let parsed = StarterPack.parseStarterPackUri(
      currentStarterPack->Nullable.toOption->Option.map(Pack.uri)->Nullable.fromOption,
    )
    React.useEffect1(() => {
      Bindings.ReactNavigation.setGestureEnabled(navigation, {"gestureEnabled": false})
      None
    }, [navigation])

    let getDefaultName = () => {
      let displayName = CreateSanitizedDisplayName.createSanitizedDisplayName(
        currentProfile->Nullable.getUnsafe,
        Some(true),
        Nullable.undefined,
      )
      l(Lingui.msgTag`${Lingui.Text(displayName)}’s Starter Pack`)->String.slice(
        ~start=0,
        ~end=50,
      )
    }
    let detailsStrings = (l(Lingui.msgTag`Starter Pack`), l(Lingui.msgTag`Next`))
    let profilesStrings = (l(Lingui.msgTag`Choose People`), l(Lingui.msgTag`Next`))
    let feedsStrings = (
      l(Lingui.msgTag`Choose Feeds`),
      state.feeds->Array.length == 0 ? l(Lingui.msgTag`Skip`) : l(Lingui.msgTag`Finish`),
    )
    let (header, nextBtn) = switch state.currentStep {
    | #Details => detailsStrings
    | #Profiles => profilesStrings
    | #Feeds => feedsStrings
    }
    let onSuccessCreate = (data: RescriptAtproto.Client.writeRef) => {
      let rkey =
        data.uri
        ->RescriptAtproto.AtUri.uriStringToString
        ->RescriptAtproto.AtUri.make
        ->RescriptAtproto.AtUri.rkey
      ax->PostUi.metric(
        "starterPack:create",
        dict{
          "setName": Bindings.JsValue.toUnknown(stateName(state)->Option.isSome),
          "setDescription": Bindings.JsValue.toUnknown(stateDescription(state)->Option.isSome),
          "profilesCount": Bindings.JsValue.toUnknown(state.profiles->Array.length),
          "feedsCount": Bindings.JsValue.toUnknown(state.feeds->Array.length),
        },
      )
      Bindings.ExpoImage.prefetch([
        StarterPack.getStarterPackOgCard(
          Did(Profile.did(currentProfile->Nullable.getUnsafe)),
          Some(rkey),
        ),
      ])->ignore
      dispatch(State.SetProcessing({processing: false}))
      if fromDialog {
        Bindings.ReactNavigation.goBack(navigation)
        switch onSuccess {
        | Some(callback) => callback()->ignore
        | None => ()
        }
      } else {
        Bindings.ReactNavigation.replaceWithParams(
          navigation,
          "StarterPack",
          ({name: Profile.handle(profile), rkey, isNew: true}: replaceParams),
        )
      }
    }
    let onSuccessEdit = () =>
      if Bindings.ReactNavigation.canGoBack(navigation) {
        Bindings.ReactNavigation.goBack(navigation)
      } else {
        Bindings.ReactNavigation.replaceWithParams(
          navigation,
          "StarterPack",
          (
            {
              name: ListQueryContext.accountHandle(currentAccount->Nullable.getUnsafe),
              rkey: (parsed->Null.getUnsafe).rkey,
            }: replaceParams
          ),
        )
      }
    let {mutate: createStarterPack} = StarterPackQueries.useCreateStarterPackMutation({
      onSuccess: onSuccessCreate,
      onError: error => {
        WizardUi.logError("Failed to create Starter Pack", {safeMessage: error})
        dispatch(State.SetProcessing({processing: false}))
        WizardUi.showError(l(Lingui.msgTag`Failed to create Starter Pack`), {kind: #error})
      },
    })
    let {mutate: editStarterPack} = StarterPackQueries.useEditStarterPackMutation({
      onSuccess: onSuccessEdit,
      onError: error => {
        WizardUi.logError("Failed to edit Starter Pack", {safeMessage: error})
        dispatch(State.SetProcessing({processing: false}))
        WizardUi.showError(l(Lingui.msgTag`Failed to create Starter Pack`), {kind: #error})
      },
    })
    let submit = () => {
      dispatch(State.SetProcessing({processing: true}))
      let name = stateName(state)->Option.map(String.trim)->Option.getOr("")
      let name = name == "" ? getDefaultName() : name
      let description = stateDescription(state)->Option.map(String.trim)
      switch (currentStarterPack, currentListItems) {
      | (Nullable.Value(currentStarterPack), Value(currentListItems)) =>
        editStarterPack({
          name,
          description,
          profiles: state.profiles,
          feeds: Nullable.make(state.feeds),
          currentStarterPack,
          currentListItems,
        })
      | _ =>
        createStarterPack({
          name,
          description,
          profiles: state.profiles,
          feeds: Nullable.make(state.feeds),
        })
      }
    }
    let onNext = () => {
      if state.currentStep == #Feeds {
        submit()
      } else {
        let keyboardVisible = Bindings.NativeApi.Keyboard.isVisible()
        Bindings.NativeApi.Keyboard.dismiss()
        Bindings.Timer.setTimeout(
          () => dispatch(State.Next({})),
          keyboardVisible ? 16. : 0.,
        )->ignore
      }
    }
    let isEditEnabled =
      (state.currentStep == #Profiles && state.profiles->Array.length > 1) ||
        (state.currentStep == #Feeds && state.feeds->Array.length > 0)
    let editDialogControl = BadgeUi.useDialogControl()
    <SearchShellUi.Center style={Style.Array([Ui.flex1])}>
      <LayoutHeaderUi.Outer>
        <LayoutHeaderUi.BackButton
          label={l(Lingui.msgTag`Back`)}
          accessibilityHint={l(Lingui.msgTag`Returns to the previous step`)}
          onPress={evt => {
            if state.currentStep != #Details {
              BadgeUi.preventDefault(evt)
              dispatch(State.Back({}))
            }
          }}
        />
        <LayoutHeaderUi.Content align=#left>
          <LayoutHeaderUi.TitleText>{React.string(header)}</LayoutHeaderUi.TitleText>
        </LayoutHeaderUi.Content>
        {isEditEnabled
          ? <WizardUi.EditButton
              label={l(Lingui.msgTag`Edit`)}
              color=#secondary
              size=#small
              onPress={BadgeUi.openCallback(editDialogControl)}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Edit`)}</BadgeUi.ButtonText>
            </WizardUi.EditButton>
          : <LayoutHeaderUi.Slot />}
      </LayoutHeaderUi.Outer>
      <Container>
        {switch state.currentStep {
        | #Details => <StepDetails />
        | #Profiles =>
          let optedOutDids =
            currentListItems
            ->Nullable.toOption
            ->Option.mapOr([], items =>
              items->Array.filterMap(
                item =>
                  Bindings.JsValue.isTruthy(Graph.subjectOptedOut(item))
                    ? Some(item->Graph.listItemSubject->Graph.subjectDid)
                    : None,
              )
            )
            ->Set.fromArray
          <StepProfiles moderationOpts optedOutDids />
        | #Feeds => <StepFeeds moderationOpts />
        }}
      </Container>
      {state.currentStep != #Details ? <WizardFooter onNext nextBtnText=nextBtn /> : React.null}
      <WizardEditListDialog control=editDialogControl state dispatch moderationOpts profile />
    </SearchShellUi.Center>
  })

  let make = \"WizardInner"
}

type params = {rkey?: string, fromDialog?: bool, targetDid?: string, onSuccess?: unit => unknown}
type route = {params: Nullable.t<params>}
type props = {route: route}

let \"Wizard" = React.component(({route}: props) => {
  let params = route.params->Nullable.toOption->Option.getOr({})
  let {currentAccount} = ListQueryContext.useSession()
  let moderationOpts = ListQueryContext.useModerationOpts()
  let l = Lingui.useLingui().translate
  let profileDid = switch params.targetDid {
  | Some(did) if did != "" => did
  | _ => (currentAccount->Nullable.getUnsafe).did
  }
  let starterPackResult = StarterPackQueries.useStarterPackQuery({
    uri: None,
    did: Some((currentAccount->Nullable.getUnsafe).did),
    rkey: params.rkey,
  })
  let starterPack = starterPackResult.data
  let listUri =
    starterPack
    ->Nullable.toOption
    ->Option.flatMap(pack => Pack.list(pack)->Nullable.toOption)
    ->Option.map(list => list.uri)
    ->Nullable.fromOption
  let listResult = ListMembersQueries.useAllListMembersQuery(listUri)
  let listItems = listResult.data
  let profileResult = WizardUi.useProfileQuery({did: Some(profileDid)})
  let profile = profileResult.data
  let isEdit = Bindings.JsValue.isTruthy(params.rkey)
  let isReady =
    (!isEdit || (Bindings.JsValue.isTruthy(starterPack) && Bindings.JsValue.isTruthy(listItems))) &&
    Bindings.JsValue.isTruthy(profile) &&
    Bindings.JsValue.isTruthy(moderationOpts)
  if !isReady {
    <LayoutHeaderUi.Screen>
      <Lists.Placeholder
        isLoading={Query.isLoadingObserved(starterPackResult) ||
        Query.isLoadingObserved(listResult) ||
        profileResult.isLoading}
        isError={starterPackResult.isError || listResult.isError || profileResult.isError}
        errorMessage={Nullable.make(l(Lingui.msgTag`That Starter Pack could not be found.`))}
      />
    </LayoutHeaderUi.Screen>
  } else if (
    isEdit &&
    starterPack->Nullable.toOption->Option.map(pack => Profile.did(Pack.creator(pack))) !==
      currentAccount->Nullable.toOption->Option.map(account => account.did)
  ) {
    <LayoutHeaderUi.Screen>
      <Lists.Placeholder
        isLoading=false
        isError=true
        errorMessage={Nullable.make(l(Lingui.msgTag`That Starter Pack could not be found.`))}
      />
    </LayoutHeaderUi.Screen>
  } else {
    let profile = profile->Nullable.getUnsafe
    <LayoutHeaderUi.Screen
      minimalShell=true
      testID="starterPackWizardScreen"
      style={Ui.web(
        Style.Array([Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(0)}), Ui.flex1]),
      )}
    >
      <State starterPack listItems targetProfile=profile>
        <Inner
          currentStarterPack=starterPack
          currentListItems=listItems
          profile
          moderationOpts={moderationOpts->Nullable.getUnsafe}
          fromDialog={params.fromDialog->Option.getOr(false)}
          onSuccess={params.onSuccess}
        />
      </State>
    </LayoutHeaderUi.Screen>
  }
})

let make = \"Wizard"
