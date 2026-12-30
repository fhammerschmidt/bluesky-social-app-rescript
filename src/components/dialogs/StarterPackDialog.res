module Ui = RescriptUi
module Style = NativeStyle
module Pack = RescriptAtproto.StarterPackView
module Membership = ActorStarterPacksQueries

type props = {control: DialogTypes.control, targetDid: string, enabled?: bool}
type wizardParams = {fromDialog: bool, targetDid: string, onSuccess: unit => unit}
type log = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, log) => unit = "error"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module CreateButton = {
  type props = {onStartWizard: unit => unit}

  @react.componentWithProps
  let make = ({onStartWizard}: props) => {
    let {translate} = Lingui.useLingui()
    <Button
      label={translate(Lingui.msgTag`Create Starter Pack`)}
      color=#secondary_inverted
      size=#small
      onPress={_ => onStartWizard()}
    >
      <Button.Text>
        {Lingui.trans(
          Lingui.msg({message: "Create", comment: "Text on button to create a new Starter Pack"}),
        )}
      </Button.Text>
      <Button.Icon icon={SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"} />
    </Button>
  }
}

module Empty = {
  type props = {onStartWizard: unit => unit}

  @react.componentWithProps
  let make = ({onStartWizard}: props) => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Ui.gap2xl,
        Style.Object(dict{"paddingTop": JsValue.toUnknown(AppEnv.isWeb ? 100 : 64)}),
      ])}
    >
      <NativeView style={Style.Array([Ui.gapXs, Ui.alignCenter])}>
        {React.jsx(
          SvgIconStarterPack.\"StarterPackMultiPathLarge",
          dict{
            "width": JsValue.toUnknown(48),
            "fill": JsValue.toUnknown(Ui.borderColor(theme.atoms.border_contrast_medium)),
          },
        )}
        <Typography style={Style.Array([Ui.textCenter])}>
          {Lingui.trans(Lingui.msgTag`You have no Starter Packs.`)}
        </Typography>
      </NativeView>
      <NativeView style={Style.Array([Ui.alignCenter])}>
        <CreateButton onStartWizard />
      </NativeView>
    </NativeView>
  }
}

type membership = NotMember | Member(RescriptAtproto.Graph.listItemView)

module StarterPackItem = {
  type props = {
    starterPackWithMembership: Membership.membershipEntry,
    targetDid: string,
    subject?: ProfileModeration.view,
  }

  @react.componentWithProps
  let make = ({starterPackWithMembership, targetDid, ?subject}: props) => {
    let theme = Ui.useTheme()
    let analytics = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let {currentAccount} = SessionContexts.useSession()
    let isSelf =
      subject->Option.map(ProfileModeration.did) ===
        currentAccount->Option.map(account => account.PersistedSchema.did)
    let {starterPack, listItem} = starterPackWithMembership
    let membership = switch listItem {
    | Nullable.Value(listItem) => Member(listItem)
    | _ => NotMember
    }
    let isInPack = switch membership {
    | Member(_) => true
    | NotMember => false
    }
    let {
      mutate: addMembership,
      isPending: isPendingAdd,
    } = ListMembershipsQueries.useListMembershipAddMutation(
      Some({
        ?subject,
        onSuccess: _ =>
          Ui.Toast.showDefault(React.string(translate(Lingui.msgTag`Added to Starter Pack`))),
        onError: err => {
          if !NetworkError.isNetworkError(JsValue.toUnknown(err)) {
            logError("Failed to add to Starter Pack", {safeMessage: err})
          }
          Ui.Toast.showText(translate(Lingui.msgTag`Failed to add to Starter Pack`), {kind: #error})
        },
      }),
    )
    let {
      mutate: removeMembership,
      isPending: isPendingRemove,
    } = ListMembershipsQueries.useListMembershipRemoveMutation(
      Some({
        onSuccess: _ =>
          Ui.Toast.showDefault(React.string(translate(Lingui.msgTag`Removed from Starter Pack`))),
        onError: err => {
          if !NetworkError.isNetworkError(JsValue.toUnknown(err)) {
            logError("Failed to remove from Starter Pack", {safeMessage: err})
          }
          Ui.Toast.showText(
            translate(Lingui.msgTag`Failed to remove from Starter Pack`),
            {kind: #error},
          )
        },
      }),
    )
    let isPending = isPendingAdd || isPendingRemove
    let handleToggleMembership = _ =>
      switch Pack.list(starterPack) {
      | Nullable.Value(list) if JsValue.isTruthy(list.uri) && !isPending =>
        let listUri = list.uri
        let starterPackUri = Pack.uri(starterPack)
        switch membership {
        | NotMember =>
          addMembership({listUri, actorDid: targetDid})
          PostUi.metricEvent(
            analytics,
            MetricEvent.starterPackAddUser,
            {starterPack: starterPackUri},
          )
        | Member(listItem) =>
          let membershipUri = RescriptAtproto.Graph.listItemUri(listItem)
          if JsValue.isTruthy(membershipUri) {
            removeMembership({listUri, actorDid: targetDid, membershipUri})
            PostUi.metricEvent(
              analytics,
              MetricEvent.starterPackRemoveUser,
              {starterPack: starterPackUri},
            )
          } else {
            JsValue.consoleErrorMessage("Cannot remove: missing membership URI")
          }
        }
      | _ => ()
      }
    switch LexiconBindings.asType(LexiconBindings.starterPack, Pack.record(starterPack)) {
    | Nullable.Value(record) =>
      <NativeView style={Style.Array([Ui.flexRow, Ui.justifyBetween, Ui.alignCenter, Ui.pyMd])}>
        <NativeView>
          <Typography emoji=true style={Style.Array([Ui.textMd, Ui.fontSemiBold])} numberOfLines=1.>
            {React.string(record.name)}
          </Typography>
          <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.mtXs])}>
            {switch Pack.listItemsSample(starterPack) {
            | Nullable.Value(samples) if samples->Array.length > 0 =>
              <>
                <AvatarStack
                  size=24.
                  profiles={samples
                  ->Array.slice(~start=0, ~end=4)
                  ->Array.map(sample => sample.Pack.subject)}
                />
                {switch Pack.list(starterPack) {
                | Nullable.Value(list) =>
                  switch list.listItemCount {
                  | Nullable.Value(count) if count > 4. =>
                    <Typography
                      style={Style.Array([
                        Ui.textSm,
                        Style.Object(theme.atoms.text_contrast_medium),
                        Ui.mlXs,
                      ])}
                    >
                      {Lingui.trans(
                        Lingui.msg({
                          message: `${Lingui.pluralOtherText(count - 4., {other: "+# more"})}`,
                        }),
                      )}
                    </Typography>
                  | _ => ReactElements.falseNode
                  }
                | _ => ReactElements.falseNode
                }}
              </>
            | _ => ReactElements.falseNode
            }}
          </NativeView>
        </NativeView>
        <Button
          label={isInPack ? translate(Lingui.msgTag`Remove`) : translate(Lingui.msgTag`Add`)}
          color={isInPack ? #secondary : #primary_subtle}
          size=#tiny
          disabled={isPending || isSelf}
          onPress=handleToggleMembership
        >
          {isPending ? <Button.Icon icon=loaderIcon /> : ReactElements.falseNode}
          <Button.Text>
            {if isSelf {
              Lingui.trans(Lingui.msgTag`Owner`)
            } else if isInPack {
              Lingui.trans(Lingui.msgTag`Remove`)
            } else {
              Lingui.trans(Lingui.msgTag`Add`)
            }}
          </Button.Text>
        </Button>
      </NativeView>
    | _ => React.null
    }
  }
}

type phase = Loading | Ready(array<Membership.membershipEntry>)
type placeholder = {}
let loadingRows: array<placeholder> = [{}]

let renderLoader = _ =>
  <NativeView style={Style.Array([Ui.alignCenter, Ui.py2xl])}>
    <Loader size=#xl />
  </NativeView>

let loaderKey = (_, _) => "starter_pack_dialog_loader"
let itemKey = (item: Membership.membershipEntry, _) => Pack.uri(item.starterPack)

let listStyle = Ui.platform({
  web: Style.Array([Ui.px2xl, Style.Object(dict{"minHeight": JsValue.toUnknown(500)})]),
  native: Style.Array([Ui.px2xl, Ui.ptLg]),
})

let renderList = (~data, ~renderItem, ~keyExtractor, ~onEndReached, ~listHeader, ~listEmpty) =>
  <Dialog.InnerFlatListView
    data
    renderItem
    keyExtractor
    onEndReached
    onEndReachedThreshold=0.1
    listHeaderComponent=listHeader
    listEmptyComponent=listEmpty
    style=listStyle
  />

module StarterPackList = {
  type props = {onStartWizard: unit => unit, targetDid: string, enabled?: bool}

  @react.componentWithProps
  let make = ({onStartWizard, targetDid, ?enabled}: props) => {
    let control = Dialog.useDialogContext()
    let {translate} = Lingui.useLingui()
    let subject = ProfileQueries.useProfileQuery({did: Some(targetDid)})->ReactQuery.fullData
    let {
      data,
      isError,
      isLoading,
      hasNextPage,
      isFetchingNextPage,
      fetchNextPage,
    } = Membership.useActorStarterPacksWithMembershipsQuery({did: Some(targetDid), enabled})
    let membershipItems = React.useMemo1(() =>
      data
      ->Nullable.toOption
      ->Option.mapOr([], data =>
        data.ReactQuery.pages->Array.flatMap(page => page.Membership.starterPacksWithMembership)
      )
    , [data])
    let phase = isLoading ? Loading : Ready(membershipItems)
    let onEndReached = React.useCallback4(async () => {
      if !isFetchingNextPage && hasNextPage && !isError {
        try {
          (await fetchNextPage())->ignore
        } catch {
        | _ => ()
        }
      }
    }, (isFetchingNextPage, hasNextPage, isError, fetchNextPage))
    let renderItem = React.useCallback2(
      ({item}: DialogContentTypes.item<Membership.membershipEntry>) =>
        <StarterPackItem starterPackWithMembership=item targetDid ?subject />,
      (targetDid, subject),
    )
    let onClose = React.useCallback1(_ => DialogContentTypes.closeContext(control), [control])
    let listHeader =
      <>
        <NativeView
          style={Style.Array([
            Ui.justifyBetween,
            Ui.alignCenter,
            Ui.flexRow,
            Ui.pbLg,
            Ui.native(Ui.ptLg),
          ])}
        >
          <Typography style={Style.Array([Ui.textLg, Ui.fontSemiBold])}>
            {Lingui.trans(Lingui.msgTag`Add to Starter Packs`)}
          </Typography>
          <Button
            label={translate(Lingui.msgTag`Close`)}
            onPress=onClose
            variant=#ghost
            color=#secondary
            size=#small
            shape=#round
            style={Style.Object(dict{"margin": JsValue.toUnknown(-8.)})}
          >
            <Button.Icon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
          </Button>
        </NativeView>
        {membershipItems->Array.length > 0
          ? <>
              <NativeView
                style={Style.Array([Ui.flexRow, Ui.justifyBetween, Ui.alignCenter, Ui.pyMd])}
              >
                <Typography style={Style.Array([Ui.textMd, Ui.fontSemiBold])}>
                  {Lingui.trans(Lingui.msgTag`New Starter Pack`)}
                </Typography>
                <CreateButton onStartWizard />
              </NativeView>
              <Divider />
            </>
          : ReactElements.falseNode}
      </>
    let listEmpty = <Empty onStartWizard />
    let endReached = () => onEndReached()->ignore
    switch phase {
    | Loading =>
      renderList(
        ~data=loadingRows,
        ~renderItem=renderLoader,
        ~keyExtractor=loaderKey,
        ~onEndReached=endReached,
        ~listHeader,
        ~listEmpty,
      )
    | Ready(items) =>
      renderList(
        ~data=items,
        ~renderItem,
        ~keyExtractor=itemKey,
        ~onEndReached=endReached,
        ~listHeader,
        ~listEmpty,
      )
    }
  }
}

@react.componentWithProps
let make = ({control, targetDid, ?enabled}: props) => {
  let navigation = ReactNavigation.useNavigation()
  let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
  let navToWizard = React.useCallback3(() => {
    DialogTypes.closeControl(control)
    ReactNavigation.navigateWithParams(
      navigation,
      "StarterPackWizard",
      (
        {
          fromDialog: true,
          targetDid,
          onSuccess: () => {
            Timer.setTimeout(() => {
              if !(control.isOpen->Option.getOr(false)) {
                DialogTypes.openControl(control)
              }
            }, 0.)->ignore
          },
        }: wizardParams
      ),
    )
  }, (navigation, control, targetDid))
  let wrappedNavToWizard = requireEmailVerification(
    navToWizard,
    ~config={
      instructions: [
        React.jsxKeyed(
          Lingui.transComponent,
          Lingui.msgTag`Before creating a Starter Pack, you must first verify your email.`,
          ~key="nav",
          (),
        ),
      ],
    },
  )
  <Dialog.OuterView control nativeOptions={{fullHeight: true}}>
    <Dialog.HandleView />
    <StarterPackList onStartWizard=wrappedNavToWizard targetDid ?enabled />
  </Dialog.OuterView>
}

let \"StarterPackDialog" = make
