module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration

type props = {
  control: BadgeUi.dialogControl,
  state: StarterPackWizardState.state,
  dispatch: StarterPackWizardState.action => unit,
  moderationOpts: Profile.options,
  profile: Profile.view,
}

let profileKey = (item, index) => Profile.did(item) ++ "-" ++ Int.toString(index)
let feedKey = (item, index) => RescriptAtproto.FeedView.did(item) ++ "-" ++ Int.toString(index)
// The dialog is opened only on Profiles or Feeds. If a render item is ever
// invoked during Details, retain the original TS any-typed feed-row fallback.
external detailsFeedRow: Profile.view => RescriptAtproto.FeedView.t = "%identity"

let \"WizardEditListDialog" = React.component((
  {control, state, dispatch, moderationOpts, profile}: props,
) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let listRef = React.useRef((Nullable.null: Nullable.t<AddMembersFlowUi.listMethods>))
  let header = () =>
    <View
      style={Style.Array([
        Ui.native(Ui.pt4xl),
        Ui.flexRow,
        Ui.justifyBetween,
        Ui.borderB,
        Ui.pxSm,
        Ui.mbSm,
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms.border_contrast_medium),
        StarterPackWizardUi.isWeb
          ? Style.Array([
              Ui.alignCenter,
              Style.Object(dict{"height": Bindings.JsValue.toUnknown(48.)}),
            ])
          : Style.Array([Ui.pbSm, Ui.alignEnd]),
      ])}
    >
      <View style={Style.Object(dict{"width": Bindings.JsValue.toUnknown(60.)})} />
      <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.textXl])}>
        {state.currentStep === #Profiles
          ? Lingui.trans(Lingui.msgTag`Edit People`)
          : Lingui.trans(Lingui.msgTag`Edit Feeds`)}
      </Ui.Text>
      <View style={Style.Object(dict{"width": Bindings.JsValue.toUnknown(60.)})}>
        {StarterPackWizardUi.isWeb
          ? <StarterPackWizardUi.CloseButton
              label={l(Lingui.msgTag`Close`)}
              variant=#ghost
              color=#primary
              size=#small
              onPress={() => BadgeUi.close(control)}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Close`)}</BadgeUi.ButtonText>
            </StarterPackWizardUi.CloseButton>
          : React.null}
      </View>
    </View>
  let renderList = (data, renderItem, keyExtractor) =>
    <StarterPackWizardUi.EditList
      ref=listRef
      data
      renderItem
      keyExtractor
      listHeaderComponent={header()}
      stickyHeaderIndices={[0]}
      style={Style.Array([
        Ui.web(
          Style.Array([
            Ui.py0,
            Style.Object(
              dict{
                "height": Bindings.JsValue.toUnknown("100vh"),
                "maxHeight": Bindings.JsValue.toUnknown(600.),
              },
            ),
            Ui.px0,
          ]),
        ),
        Ui.native(
          Style.Object(
            dict{
              "height": Bindings.JsValue.toUnknown("100%"),
              "paddingHorizontal": Bindings.JsValue.toUnknown(0.),
              "marginTop": Bindings.JsValue.toUnknown(0.),
              "paddingTop": Bindings.JsValue.toUnknown(0.),
            },
          ),
        ),
      ])}
      webInnerStyle={Style.Array([
        Ui.py0,
        Style.Object(
          dict{
            "maxWidth": Bindings.JsValue.toUnknown(500.),
            "minWidth": Bindings.JsValue.toUnknown(200.),
          },
        ),
      ])}
      keyboardDismissMode=#"on-drag"
      removeClippedSubviews=true
      initialNumToRender
    />
  let profileData = () =>
    [profile]->Array.concat(
      state.profiles->Array.filter(p => Profile.did(p) !== Profile.did(profile)),
    )
  <ListAddRemoveUsersDialog.Outer control testID="newChatDialog" nativeOptions={{fullHeight: true}}>
    <ListAddRemoveUsersDialog.DialogHandle />
    {switch state.currentStep {
    | #Feeds =>
      renderList(
        state.feeds,
        ({item}) =>
          <WizardListCard.FeedCard generator=item btnType=#remove state dispatch moderationOpts />,
        feedKey,
      )
    | #Profiles =>
      renderList(
        profileData(),
        ({item}) =>
          <WizardListCard.ProfileCard profile=item btnType=#remove state dispatch moderationOpts />,
        profileKey,
      )
    | #Details =>
      renderList(
        profileData(),
        ({item}) =>
          <WizardListCard.FeedCard
            generator={detailsFeedRow(item)} btnType=#remove state dispatch moderationOpts
          />,
        profileKey,
      )
    }}
  </ListAddRemoveUsersDialog.Outer>
})

let make = \"WizardEditListDialog"
