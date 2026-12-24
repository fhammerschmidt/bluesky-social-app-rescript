module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module Pack = RescriptAtproto.StarterPackView
module Graph = RescriptAtproto.Graph
module MenuUi = StarterPackOverflowUi

@react.component
let make = (
  ~starterPack: StarterPackQueryContext.pack,
  ~routeParams: StarterPackScreenUi.params,
  ~onOpenShareDialog,
) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {gtMobile} = Ui.useBreakpoints()
  let {currentAccount} = StarterPackCardUi.useSession()
  let reportDialogControl = ProfileLinkDialogUi.useReportDialogControl()
  let deleteDialogControl = BadgeUi.useDialogControl()
  let convertToListDialogControl = BadgeUi.useDialogControl()
  let optOutDialogControl = BadgeUi.useDialogControl()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let {
    mutate: deleteStarterPack,
    isPending: isDeletePending,
    error: deleteError,
  } = StarterPackQueries.useDeleteStarterPackMutation({
    onSuccess: () => {
      PostUi.metric(ax, "starterPack:delete", dict{})
      BadgeUi.closeThen(deleteDialogControl, () => {
        if Bindings.ReactNavigation.canGoBack(navigation) {
          Bindings.ReactNavigation.popToTop(navigation)
        } else {
          Bindings.ReactNavigation.dispatch(
            navigation,
            ProfileHeaderShellUi.getHomeNavigationAction(
              Bindings.ReactNavigation.getState(navigation),
              #navigate,
            ),
          )
        }
      })
    },
    onError: error =>
      StarterPackScreenUi.logError("Failed to delete Starter Pack", {safeMessage: error}),
  })
  let isOwn =
    Some(Bindings.ProfileModeration.did(Pack.creator(starterPack))) ==
      currentAccount->Nullable.toOption->Option.map(account => account.did)
  let referenceListOptOut = switch Pack.listView(starterPack) {
  | Nullable.Value(list) =>
    switch Graph.listViewer(list) {
    | Nullable.Value(viewer) => viewer.referenceListOptOut
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  let optedOut = Bindings.JsValue.isTruthy(referenceListOptOut)
  let {
    mutate: setReferenceListOptOut,
    isPending: isOptOutPending,
  } = StarterPackQueries.useReferenceListOptOutMutation({
    starterPack,
    onSuccess: Nullable.make(action => {
      ProfileListMenuUi.optOutMetric(ax, {starterPack: Pack.uri(starterPack), action})
      ProfileListMenuUi.showToast(
        action == #optOut
          ? l(Lingui.msgTag`Opted out of Starter Pack`)
          : l(Lingui.msgTag`Opt-out undone`),
      )
    }),
    onError: error => {
      StarterPackScreenUi.logError("Failed to update Starter Pack opt-out", {safeMessage: error})
      ProfileListMenuUi.showErrorToast(
        l(Lingui.msgTag`Failed to update Starter Pack opt-out`),
        {kind: #error},
      )
    },
  })
  let onDeleteStarterPack = () =>
    switch Pack.list(starterPack) {
    | Nullable.Value(list) =>
      deleteStarterPack({rkey: routeParams.rkey, listUri: list.uri})
      PostUi.metric(ax, "starterPack:delete", dict{})
    | _ => MenuUi.logMessage("Unable to delete starterpack because list is missing")
    }
  let hasList = Bindings.JsValue.isTruthy(Pack.list(starterPack))
  let web = StarterPackLandingUi.isWeb
  <>
    <ProfileListMenuUi.MenuRoot>
      <ConvoUi.Trigger label={l(Lingui.msgTag`Repost or quote post`)}>
        {({props}: DmEmojiUi.triggerChild) =>
          React.jsx(
            Ui.rawButton,
            dict{
              ...props,
              "testID": Bindings.JsValue.toUnknown("headerDropdownBtn"),
              "label": Bindings.JsValue.toUnknown(l(Lingui.msgTag`Open Starter Pack menu`)),
              "hitSlop": Bindings.JsValue.toUnknown(Ui.hitSlop20),
              "variant": Bindings.JsValue.toUnknown("solid"),
              "color": Bindings.JsValue.toUnknown("secondary"),
              "size": Bindings.JsValue.toUnknown("small"),
              "shape": Bindings.JsValue.toUnknown("round"),
              "children": Bindings.JsValue.toUnknown(
                <ProfileEditFormUi.ButtonIcon
                  icon=SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"
                />,
              ),
            },
          )}
      </ConvoUi.Trigger>
      <MenuUi.MenuOuter style={Style.Object(dict{"minWidth": Bindings.JsValue.toUnknown(170)})}>
        {isOwn
          ? <>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Edit Starter Pack`)}
                testID="editStarterPackLinkBtn"
                onPress={() =>
                  Bindings.ReactNavigation.navigateWithParams(
                    navigation,
                    "StarterPackEdit",
                    {"rkey": routeParams.rkey},
                  )}
              >
                <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Edit`)}</ConvoUi.ItemText>
                <ProfileListMenuUi.MenuItemIcon
                  icon=SvgIconPencil.\"Pencil_Stroke2_Corner0_Rounded" position=#right
                />
              </ConvoUi.Item>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Delete Starter Pack`)}
                testID="deleteStarterPackBtn"
                onPress={() => BadgeUi.openDialog(deleteDialogControl)}
              >
                <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Delete`)}</ConvoUi.ItemText>
                <ProfileListMenuUi.MenuItemIcon
                  icon=SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded" position=#right
                />
              </ConvoUi.Item>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Create a list from this Starter Pack`)}
                testID="convertToListBtn"
                onPress={() => BadgeUi.openDialog(convertToListDialogControl)}
              >
                <ConvoUi.ItemText>
                  {Lingui.trans(Lingui.msgTag`Create list from members`)}
                </ConvoUi.ItemText>
                <ProfileListMenuUi.MenuItemIcon
                  icon=SvgIconListSparkle.\"ListSparkle_Stroke2_Corner0_Rounded" position=#right
                />
              </ConvoUi.Item>
            </>
          : <>
              <ConvoUi.Group>
                <ConvoUi.Item
                  label={web
                    ? l(Lingui.msgTag`Copy link to Starter Pack`)
                    : l(Lingui.msgTag`Share via...`)}
                  testID="shareStarterPackLinkBtn"
                  onPress=onOpenShareDialog
                >
                  <ConvoUi.ItemText>
                    {web
                      ? Lingui.trans(Lingui.msgTag`Copy link`)
                      : Lingui.trans(Lingui.msgTag`Share via...`)}
                  </ConvoUi.ItemText>
                  <ProfileListMenuUi.MenuItemIcon
                    icon={web
                      ? SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
                      : SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"}
                    position=#right
                  />
                </ConvoUi.Item>
              </ConvoUi.Group>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Report Starter Pack`)}
                onPress={() => BadgeUi.openDialog(reportDialogControl)}
              >
                <ConvoUi.ItemText>
                  {Lingui.trans(Lingui.msgTag`Report Starter Pack`)}
                </ConvoUi.ItemText>
                <ProfileListMenuUi.MenuItemIcon
                  icon=SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded" position=#right
                />
              </ConvoUi.Item>
              {hasList
                ? <ConvoUi.Item
                    label={optedOut
                      ? l(Lingui.msgTag`Undo opt-out from Starter Pack`)
                      : l(Lingui.msgTag`Opt out of Starter Pack`)}
                    disabled=isOptOutPending
                    onPress={() => BadgeUi.openDialog(optOutDialogControl)}
                  >
                    <ConvoUi.ItemText>
                      {optedOut
                        ? Lingui.trans(Lingui.msgTag`Undo opt-out`)
                        : Lingui.trans(Lingui.msgTag`Opt out of Starter Pack`)}
                    </ConvoUi.ItemText>
                  </ConvoUi.Item>
                : React.null}
            </>}
      </MenuUi.MenuOuter>
    </ProfileListMenuUi.MenuRoot>
    {switch Pack.list(starterPack) {
    | Nullable.Value(_) =>
      <ProfileListMenuUi.ReportDialog
        control=reportDialogControl
        showSuccessToast=true
        subject={dict{
          ...Bindings.JsObject.omitOwnEnumerable(starterPack, []),
          "$type": Bindings.JsValue.toUnknown("app.bsky.graph.defs#starterPackView"),
        }}
      />
    | Null => React.null
    | Undefined => Bindings.ReactElements.undefined
    }}
    <DraftUi.Prompt.Outer control=deleteDialogControl>
      <DraftUi.Prompt.Title>
        {Lingui.trans(Lingui.msgTag`Delete Starter Pack?`)}
      </DraftUi.Prompt.Title>
      <DraftUi.Prompt.Description>
        {Lingui.trans(Lingui.msgTag`Are you sure you want to delete this Starter Pack?`)}
      </DraftUi.Prompt.Description>
      {switch deleteError {
      | Nullable.Value(error) if Bindings.JsValue.isTruthy(error) =>
        <Bindings.NativeView
          style={Style.Array([
            Ui.flexRow,
            Ui.gapSm,
            Ui.roundedSm,
            Ui.pMd,
            Ui.mbLg,
            Ui.border,
            Style.Object(t.atoms.border_contrast_medium),
            Style.Object(t.atoms.bg_contrast_25),
          ])}
        >
          <Bindings.NativeView style={Style.Array([Ui.flex1, Ui.gap2xs])}>
            <Ui.Text style={Style.Array([Ui.fontSemiBold])}>
              {Lingui.trans(Lingui.msgTag`Unable to delete`)}
            </Ui.Text>
            <Ui.Text style={Style.Array([Ui.leadingSnug])}>
              {React.string(ProfileListScreenUi.cleanError(error))}
            </Ui.Text>
          </Bindings.NativeView>
          {React.jsx(
            SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("sm"),
              "fill": Bindings.JsValue.toUnknown(Ui.negative400(t.palette)),
            },
          )}
        </Bindings.NativeView>
      | Null => React.null
      | Undefined => Bindings.ReactElements.undefined
      | Nullable.Value(error) => Bindings.ReactElements.FalsyChild.make(error)
      }}
      <DraftUi.Prompt.Actions>
        <MenuUi.Button
          variant=#solid
          color=#negative
          size={gtMobile ? #small : #large}
          label={l(Lingui.msgTag`Yes, delete this Starter Pack`)}
          onPress=onDeleteStarterPack
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Delete`)}</BadgeUi.ButtonText>
          {isDeletePending
            ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
            : Bindings.ReactElements.falseNode}
        </MenuUi.Button>
        <ConversationSettingsUi.PromptCancel />
      </DraftUi.Prompt.Actions>
    </DraftUi.Prompt.Outer>
    {hasList
      ? <DraftUi.Prompt.Outer control=optOutDialogControl>
          <DraftUi.Prompt.Title>
            {optedOut
              ? Lingui.trans(Lingui.msgTag`Undo opt-out?`)
              : Lingui.trans(Lingui.msgTag`Opt out of this Starter Pack?`)}
          </DraftUi.Prompt.Title>
          <DraftUi.Prompt.Description>
            {optedOut
              ? Lingui.trans(
                  Lingui.msgTag`You will be eligible to appear in this Starter Pack again.`,
                )
              : Lingui.trans(
                  Lingui.msgTag`You will no longer appear in this Starter Pack. The creator will be able to see that you've opted out and remove you if they wish.`,
                )}
          </DraftUi.Prompt.Description>
          <DraftUi.Prompt.Actions>
            <MenuUi.Button
              variant=#solid
              color={optedOut ? #primary : #negative}
              size=#large
              label={optedOut
                ? l(Lingui.msgTag`Undo opt-out`)
                : l(Lingui.msgTag`Opt out of Starter Pack`)}
              disabled=isOptOutPending
              onPress={() =>
                BadgeUi.closeThen(optOutDialogControl, () =>
                  setReferenceListOptOut({referenceListOptOut: referenceListOptOut})
                )}
            >
              <BadgeUi.ButtonText>
                {optedOut
                  ? Lingui.trans(Lingui.msgTag`Undo opt-out`)
                  : Lingui.trans(Lingui.msgTag`Opt out`)}
              </BadgeUi.ButtonText>
              {isOptOutPending
                ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
                : Bindings.ReactElements.falseNode}
            </MenuUi.Button>
            <ConversationSettingsUi.PromptCancel />
          </DraftUi.Prompt.Actions>
        </DraftUi.Prompt.Outer>
      : React.null}
    <CreateListFromStarterPackDialog control=convertToListDialogControl starterPack />
  </>
}
