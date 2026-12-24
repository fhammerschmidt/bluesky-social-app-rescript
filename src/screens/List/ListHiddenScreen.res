module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph

type props = {list: Graph.listView, preferences: ProfileListScreenUi.preferences}

let isMuted = list =>
  switch Graph.listViewer(list) {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.muted)
  | _ => false
  }

let isBlocked = list =>
  switch Graph.listViewer(list) {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.blocked)
  | _ => false
  }

let creatorBlocked = creator =>
  switch Graph.creatorViewer(creator) {
  | Nullable.Value(viewer) =>
    Bindings.JsValue.isTruthy(viewer.blocking) || Bindings.JsValue.isTruthy(viewer.blockedBy)
  | _ => false
  }

let \"ListHiddenScreen" = React.component(({list, preferences}: props) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let {currentAccount} = StarterPackCardUi.useSession()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let creator = Graph.listCreator(list)
  let isOwner = switch currentAccount {
  | Nullable.Value(account) => account.did == Graph.creatorDid(creator)
  | _ => false
  }
  let goBack = ListHiddenScreenUi.useGoBack()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let isModList = Graph.listPurpose(list) == "app.bsky.graph.defs#modlist"
  let (isProcessing, setIsProcessing) = Bindings.ReactState.useBoolState(false)
  let listBlockMutation = ProfileListMenuUi.useListBlockMutation()
  let listMuteMutation = ProfileListMenuUi.useListMuteMutation()
  let {mutateAsync: removeSavedFeed} = ProfileListMenuUi.useRemoveFeedMutation()
  let {setIsContentVisible} = LiveViewerUi.Hider.useHider()
  let savedFeedConfig =
    preferences
    ->ListHiddenScreenUi.savedFeeds
    ->Array.find(feed => feed->RescriptAtproto.SavedFeed.value == Graph.listUri(list))
  let onUnsubscribe = () =>
    ListHiddenScreenUi.unsubscribeHiddenList({
      setProcessing: setIsProcessing,
      isMuted: () => isMuted(list),
      isBlocked: () => isBlocked(list),
      unmute: () => listMuteMutation.mutateAsync({uri: Graph.listUri(list), mute: false}),
      unblock: () => listBlockMutation.mutateAsync({uri: Graph.listUri(list), block: false}),
      unmuteFailure: error => {
        ProfileListMenuUi.logError("Failed to unmute list", {message: error})
        ProfileListMenuUi.showToast(
          l(
            Lingui.msgTag`There was an issue. Please check your internet connection and try again.`,
          ),
        )
      },
      unblockFailure: error => {
        ProfileListMenuUi.logError("Failed to unblock list", {message: error})
        ProfileListMenuUi.showToast(
          l(
            Lingui.msgTag`There was an issue. Please check your internet connection and try again.`,
          ),
        )
      },
      success: () => {
        queryClient
        ->Bindings.ReactQuery.invalidateQueries({queryKey: [ListHiddenScreenUi.listQueryRoot]})
        ->ignore
        ProfileListMenuUi.showToast(l(Lingui.msgTag`Unsubscribed from list`))
      },
    })

  let onRemoveList = () =>
    switch savedFeedConfig {
    | None => Promise.resolve()
    | Some(config) =>
      ListHiddenScreenUi.removeHiddenList(
        () => removeSavedFeed(config),
        () => ProfileListMenuUi.showToast(l(Lingui.msgTag`Removed from saved feeds`)),
        error => {
          ProfileListMenuUi.logError("Failed to remove list from saved feeds", {message: error})
          ProfileListMenuUi.showToast(
            l(
              Lingui.msgTag`There was an issue. Please check your internet connection and try again.`,
            ),
          )
        },
        setIsProcessing,
      )
    }

  <Lists.CenteredView
    style={Style.Array([
      RescriptUi.flex1,
      RescriptUi.alignCenter,
      RescriptUi.gap5xl,
      gtMobile ? Style.False : RescriptUi.justifyBetween,
      Style.Object(t.atoms.border_contrast_low),
      Style.Object(
        dict{
          "paddingTop": Bindings.JsValue.toUnknown(175),
          "paddingBottom": Bindings.JsValue.toUnknown(110),
        },
      ),
    ])}
    sideBorders=true
  >
    <Bindings.NativeView
      style={Style.Array([RescriptUi.wFull, RescriptUi.alignCenter, RescriptUi.gapLg])}
    >
      {React.jsx(
        SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
        dict{
          "style": Bindings.JsValue.toUnknown({
            "color": t.atoms.text_contrast_medium->RescriptUi.color,
          }),
          "height": Bindings.JsValue.toUnknown(42),
          "width": Bindings.JsValue.toUnknown(42),
        },
      )}
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.alignCenter])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.text3Xl])}>
          {creatorBlocked(creator)
            ? Lingui.trans(Lingui.msgTag`Creator has been blocked`)
            : Lingui.trans(Lingui.msgTag`List has been hidden`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.textCenter,
            RescriptUi.pxMd,
            Style.Object(t.atoms.text_contrast_high),
            Style.Object(dict{"lineHeight": Bindings.JsValue.toUnknown(1.4)}),
          ])}
        >
          {if creatorBlocked(creator) {
            Lingui.trans(
              Lingui.msgTag`Either the creator of this list has blocked you or you have blocked the creator.`,
            )
          } else if isOwner {
            Lingui.trans(
              Lingui.msgTag`This list – created by you – contains possible violations of Bluesky's community guidelines in its name or description.`,
            )
          } else {
            Lingui.transWithComponents(
              Lingui.msg({
                message: Lingui.macroTemplate`This list – created by <0>${Lingui.Text(
                  Handles.sanitizeHandle(
                    Graph.creatorHandle(Graph.listCreator(list)),
                    Some("@"),
                    None,
                  ),
                )}</0> – contains possible violations of Bluesky's community guidelines in its name or description.`,
              }),
              dict{
                "0": <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold])}>
                  {React.null}
                </RescriptUi.Text>,
              },
            )
          }}
        </RescriptUi.Text>
      </Bindings.NativeView>
    </Bindings.NativeView>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.gapMd,
        gtMobile
          ? Style.Object(dict{"width": Bindings.JsValue.toUnknown(350)})
          : Style.Array([RescriptUi.wFull, RescriptUi.pxLg]),
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
        {switch savedFeedConfig {
        | Some(_) =>
          <ListHiddenScreenUi.Button
            variant=#solid
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Remove from saved feeds`)}
            onPress=onRemoveList
            disabled=isProcessing
          >
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Remove from saved feeds`)}
            </ProfileListSectionUi.ButtonText>
            {isProcessing
              ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon position=#right />
              : React.null}
          </ListHiddenScreenUi.Button>
        | None => React.null
        }}
        {if isOwner {
          <ListHiddenScreenUi.Button
            variant=#solid
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Show list anyway`)}
            onPress={() => setIsContentVisible(true)}
            disabled=isProcessing
          >
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Show anyway`)}
            </ProfileListSectionUi.ButtonText>
          </ListHiddenScreenUi.Button>
        } else if isMuted(list) || isBlocked(list) {
          <ListHiddenScreenUi.Button
            variant=#solid
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Unsubscribe from list`)}
            onPress={() => {
              if isModList {
                onUnsubscribe()->ignore
              } else {
                onRemoveList()->ignore
              }
            }}
            disabled=isProcessing
          >
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Unsubscribe from list`)}
            </ProfileListSectionUi.ButtonText>
            {isProcessing
              ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon position=#right />
              : React.null}
          </ListHiddenScreenUi.Button>
        } else {
          React.null
        }}
      </Bindings.NativeView>
      <ListHiddenScreenUi.Button
        variant=#solid
        color=#primary
        label={l(Lingui.msgTag`Return to previous page`)}
        onPress=goBack
        size=#large
        disabled=isProcessing
      >
        <ProfileListSectionUi.ButtonText>
          {Lingui.trans(Lingui.msgTag`Go Back`)}
        </ProfileListSectionUi.ButtonText>
      </ListHiddenScreenUi.Button>
    </Bindings.NativeView>
  </Lists.CenteredView>
})

let make = \"ListHiddenScreen"
