module Style = Bindings.NativeStyle
module Pack = RescriptAtproto.StarterPackView
module Graph = RescriptAtproto.Graph
module Client = RescriptAtproto.Client
module Lingui = Bindings.Lingui

// Construct every write before submitting the ordered 50-record chunks, just
// like the original lodash.chunk path. Its input is a dense fresh array.
let chunkWrites = writes =>
  Array.fromInitializer(~length=(writes->Array.length + 49) / 50, i =>
    writes->Array.slice(~start=i * 50, ~end=(i + 1) * 50)
  )

let addMembers = async (
  appviewClient,
  pdsClient,
  account: StarterPackCardUi.account,
  sourceUri,
  listUri,
) => {
  let items = await CreateListFromStarterPackUi.getAllListMembers(appviewClient, sourceUri)
  if items->Array.length > 0 {
    let listitemWrites = items->Array.map(item => {
      let record: CreateListFromStarterPackUi.listItemRecord = {
        tag: #"app.bsky.graph.listitem",
        subject: item->Graph.listItemSubject->Graph.subjectDid,
        list: listUri,
        createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
      }
      {
        CreateListFromStarterPackUi.tag: #"com.atproto.repo.applyWrites#create",
        collection: #"app.bsky.graph.listitem",
        rkey: RescriptAtproto.Tid.nextString(),
        value: record,
      }
    })
    let chunks = chunkWrites(listitemWrites)
    for writes of chunks {
      let _ = await pdsClient->Client.call(
        CreateListFromStarterPackUi.applyWrites,
        {repo: account.did, writes},
      )
    }
    let _ = await CreateListFromStarterPackUi.until(
      5,
      1000.0,
      res =>
        switch res {
        | Nullable.Value(res) => res.items->Array.length > 0
        | _ => false
        },
      () =>
        appviewClient->Client.call(CreateListFromStarterPackUi.getList, {list: listUri, limit: 1}),
    )
  }
  items
}

@react.component
let make = (~control, ~starterPack: StarterPackCardUi.pack) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let appviewClient = CreateOrEditListUi.useAppviewClient()
  let pdsClient = ProfileLinksState.usePdsClient()
  let ax = PostUi.useAnalytics()
  let {currentAccount} = StarterPackCardUi.useSession()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let createDialogControl = BadgeUi.useDialogControl()
  let loadingDialogControl = BadgeUi.useDialogControl()
  let record = starterPack->Pack.recordDetails
  let onPressCreate = () =>
    control->BadgeUi.closeThen(() => createDialogControl->BadgeUi.openDialog)
  let addMembersAndNavigate = listUri => {
    let navigateToList = () => {
      let urip = RescriptAtproto.AtUri.make(listUri)
      navigation->Bindings.ReactNavigation.navigateWithParams(
        "ProfileList",
        {
          ProfileListScreen.name: urip->RescriptAtproto.AtUri.hostname,
          rkey: urip->RescriptAtproto.AtUri.rkey,
        },
      )
    }
    CreateListFromStarterPackUi.finishConversion({
      skip: () =>
        !Bindings.JsValue.isTruthy(starterPack->Pack.listView) ||
        !Bindings.JsValue.isTruthy(currentAccount),
      loadItems: () =>
        switch (starterPack->Pack.listView, currentAccount) {
        | (Nullable.Value(list), Value(account)) =>
          addMembers(appviewClient, pdsClient, account, list->Graph.listUri, listUri)
        | _ => Promise.resolve([])
        },
      onSuccess: listItems => {
        queryClient
        ->Bindings.ReactQuery.invalidateQueries({queryKey: ["list-members", listUri]})
        ->ignore
        ax->PostUi.metric(
          "starterPack:convertToList",
          dict{
            "starterPack": Bindings.JsValue.toUnknown(starterPack->Pack.uri),
            "memberCount": Bindings.JsValue.toUnknown(listItems->Array.length),
          },
        )
      },
      errorMessage: () => l(Lingui.msgTag`List created, but failed to add some members`),
      close: () => loadingDialogControl->BadgeUi.closeThen(navigateToList),
    })
  }
  let onListCreated = listUri => {
    loadingDialogControl->BadgeUi.openDialog
    addMembersAndNavigate(listUri)->ignore
  }
  let buttonSize = () => AfterReportUi.platformSize({web: #small, native: #large})
  let webWidth = () =>
    RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400)}))
  <>
    <CreateListFromStarterPackUi.Outer
      control testID="createListFromStarterPackDialog" nativeOptions={{preventExpansion: true}}
    >
      <ListAddRemoveUsersDialog.DialogHandle />
      <AfterReportUi.ScrollableInner
        label={l(Lingui.msgTag`Create list from Starter Pack`)} style={webWidth()}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.gapLg])}>
          <RescriptUi.Text style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold])}>
            {Lingui.trans(Lingui.msgTag`Create list from Starter Pack`)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`This will create a new list with the same name, description, and members as this Starter Pack.`,
            )}
          </RescriptUi.Text>
          <LiveDialogUi.Admonition kind=#tip>
            {Lingui.trans(
              Lingui.msgTag`Changes to the Starter Pack will not be reflected in the list after creation. The list will be an independent copy.`,
            )}
          </LiveDialogUi.Admonition>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.platform({
                web: Style.Array([RescriptUi.flexRowReverse]),
                native: Style.Array([RescriptUi.flexCol]),
              }),
              RescriptUi.gapMd,
              RescriptUi.ptSm,
            ])}
          >
            <AfterReportUi.Button
              label={l(Lingui.msgTag`Create list`)}
              onPress=onPressCreate
              size={buttonSize()}
              color=#primary
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Create list`)}</BadgeUi.ButtonText>
            </AfterReportUi.Button>
            <AfterReportUi.Button
              label={l(Lingui.msgTag`Cancel`)}
              onPress={() => control->BadgeUi.close}
              size={buttonSize()}
              color=#secondary
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
            </AfterReportUi.Button>
          </Bindings.NativeView>
        </Bindings.NativeView>
        <CreateListFromStarterPackUi.Close />
      </AfterReportUi.ScrollableInner>
    </CreateListFromStarterPackUi.Outer>
    <CreateOrEditListDialog
      control=createDialogControl
      purpose="app.bsky.graph.defs#curatelist"
      onSave=onListCreated
      initialValues={{
        name: ?Some(record.name),
        description: ?record.description,
        avatar: switch starterPack->Pack.listView {
        | Nullable.Value(list) => list->Graph.listAvatar
        | _ => Nullable.undefined
        },
      }}
    />
    <CreateListFromStarterPackUi.Outer
      control=loadingDialogControl nativeOptions={{preventDismiss: true}}
    >
      <ListAddRemoveUsersDialog.DialogHandle />
      <AfterReportUi.ScrollableInner
        label={l(Lingui.msgTag`Adding members to list...`)} style={webWidth()}
      >
        <Bindings.NativeView
          style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapLg, AfterReportUi.py5xl])}
        >
          <UserAddRemoveListsUi.Loader size=#xl />
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textLg, Style.Object(t.atoms.text_contrast_high)])}
          >
            {Lingui.trans(Lingui.msgTag`Adding members to list...`)}
          </RescriptUi.Text>
        </Bindings.NativeView>
      </AfterReportUi.ScrollableInner>
    </CreateListFromStarterPackUi.Outer>
  </>
}

let \"CreateListFromStarterPackDialog" = make
