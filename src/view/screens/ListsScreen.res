module Lingui = Bindings.Lingui

@react.component
let make = () => {
  let l = Lingui.useLingui().translate
  let navigation = ReactNavigation.useNavigation()
  let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
  let createListDialogControl = BadgeUi.useDialogControl()
  let onPressNewList = React.useCallback1(
    () => createListDialogControl->BadgeUi.openDialog,
    [createListDialogControl],
  )
  let wrappedOnPressNewList = requireEmailVerification(
    onPressNewList,
    ~config={
      instructions: [
        React.jsxKeyed(
          Lingui.transComponent,
          Lingui.msgTag`Before creating a list, you must first verify your email.`,
          ~key="lists",
          (),
        ),
      ],
    },
  )
  let onCreateList = React.useCallback1(uri =>
    try {
      let urip = RescriptAtproto.AtUri.make(uri)
      navigation->ReactNavigation.navigateWithParams(
        "ProfileList",
        {
          ProfileListScreen.name: urip->RescriptAtproto.AtUri.hostname,
          rkey: urip->RescriptAtproto.AtUri.rkey,
        },
      )
    } catch {
    | _ => ()
    }
  , [navigation])
  <LayoutHeaderUi.Screen testID="listsScreen">
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content align=#left>
        <LayoutHeaderUi.TitleText>{Lingui.trans(Lingui.msgTag`Lists`)}</LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <MyListsUi.NewListButton
        label={l(Lingui.msgTag`New list`)}
        testID="newUserListBtn"
        color=#secondary
        size=#small
        onPress=wrappedOnPressNewList
      >
        <LanguagePickerUi.ButtonIcon icon=SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded" />
        <BadgeUi.ButtonText>
          {Lingui.trans(Lingui.msg({message: "New", context: "action"}))}
        </BadgeUi.ButtonText>
      </MyListsUi.NewListButton>
    </LayoutHeaderUi.Outer>
    <MyLists filter=#curate style=DmProfilePickerUi.flexGrow />
    <CreateOrEditListDialog
      purpose="app.bsky.graph.defs#curatelist" control=createListDialogControl onSave=onCreateList
    />
  </LayoutHeaderUi.Screen>
}

let \"ListsScreen" = make
