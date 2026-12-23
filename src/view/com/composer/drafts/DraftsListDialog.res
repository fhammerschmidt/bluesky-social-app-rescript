module U = DraftUi
module Ui = RescriptUi
module D = DraftTypes
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = U.View
module Lingui = Bindings.Lingui
@module("./state/queries") external useDraftsQuery: unit => D.query = "useDraftsQuery"

@module("./state/queries")
external useDeleteDraftMutation: unit => D.deleteMutation = "useDeleteDraftMutation"

module RefreshError = {
  @react.component
  let make = (~isRetrying, ~onRetry) => {
    let l = Lingui.useLingui().translate
    <U.Admonition.Outer kind=#error>
      <U.Admonition.Row style={Style.Array([Ui.alignCenter])}>
        {React.jsx(U.Admonition.icon, dict{})}
        <U.Admonition.Content>
          <U.Admonition.Text>
            {Lingui.trans(
              Lingui.msg({message: "Could not refresh drafts. Some may be out of date."}),
            )}
          </U.Admonition.Text>
          <U.Admonition.Button
            testID="draftsRefreshRetryButton"
            label={l(Lingui.msg({message: "Retry refreshing drafts"}))}
            color=#secondary
            disabled=isRetrying
            onPress=onRetry
          >
            <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Retry"}))}</U.ButtonText>
            {isRetrying ? <SubtitleUi.ButtonIcon icon=U.loaderIcon /> : React.null}
          </U.Admonition.Button>
        </U.Admonition.Content>
      </U.Admonition.Row>
    </U.Admonition.Outer>
  }
}

type props = {control: BadgeUi.dialogControl, onSelectDraft: D.summary => unit}

let \"DraftsListDialog" = ({control, onSelectDraft}: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let {gtPhone} = U.useBreakpoints()
  let ax = PostUi.useAnalytics()
  let {
    data,
    isLoading,
    isError,
    isFetching,
    isRefetching,
    isRefetchError,
    isFetchingNextPage,
    isFetchNextPageError,
    hasNextPage,
    fetchNextPage,
    refetch,
  } = useDraftsQuery()
  let {mutate: deleteDraft} = useDeleteDraftMutation()
  let listBackgroundColor = U.select(
    t->U.themeName,
    {light: t.palette.contrast_50, dark: t.palette->U.contrast0, dim: "#000000"},
  )
  let drafts = React.useMemo1(
    () => data->Option.mapOr([], data => data.pages->Array.flatMap(page => page.drafts)),
    [data],
  )
  let draftCount = drafts->Array.length
  let isDataReady = !isLoading && data->Option.isSome
  let onDraftListOpen = U.useCallOnce()
  React.useEffect4(() => {
    if isDataReady {
      onDraftListOpen(() =>
        ax->PostUi.metric("draft:listOpen", dict{"draftCount": V.toUnknown(draftCount)})
      )
    }
    None
  }, (onDraftListOpen, isDataReady, draftCount, ax))
  let handleSelectDraft = React.useCallback2(summary => {
    Bindings.NativeApi.Keyboard.dismiss()
    control->BadgeUi.closeThen(() => onSelectDraft(summary))
  }, (control, onSelectDraft))
  let handleDeleteDraft = React.useCallback2((summary: D.summary) => {
    let draftAgeMs = Date.now() -. Date.fromString(summary.createdAt)->Date.getTime
    ax->PostUi.metric(
      "draft:delete",
      dict{"logContext": V.toUnknown("DraftsList"), "draftAgeMs": V.toUnknown(draftAgeMs)},
    )
    deleteDraft({draftId: summary.id, draft: summary.draft})
  }, (deleteDraft, ax))
  let backButton = React.useCallback2(() =>
    <U.Button
      label={l(Lingui.msg({message: "Back"}))}
      onPress={() => control->BadgeUi.close}
      size=#small
      color=#primary
      variant=#ghost
    >
      <U.ButtonText style={Style.Array([Ui.textMd])}>
        {Lingui.trans(Lingui.msg({message: "Back"}))}
      </U.ButtonText>
    </U.Button>
  , (control, l))
  let renderItem = React.useCallback3(({U.FlatList.item: item}) =>
    <View
      style={Style.Array([
        gtPhone ? Style.Array([Ui.pxMd, U.ptMd]) : Style.Array([Ui.pxSm, U.ptSm]),
      ])}
    >
      <DraftItem draft=item onSelect=handleSelectDraft onDelete=handleDeleteDraft />
    </View>
  , (handleSelectDraft, handleDeleteDraft, gtPhone))
  let header = U.useMemo7(() => <>
    <U.Header renderLeft=backButton>
      <U.HeaderText>{Lingui.trans(Lingui.msg({message: "Drafts"}))}</U.HeaderText>
    </U.Header>
    {isRefetchError && draftCount > 0
      ? <View
          testID="draftsRefreshError"
          style={Style.Array([
            gtPhone ? Style.Array([Ui.pxMd, U.ptMd]) : Style.Array([Ui.pxSm, U.ptSm]),
            Style.Object(dict{"backgroundColor": V.toUnknown(listBackgroundColor)}),
          ])}
        >
          <RefreshError isRetrying=isRefetching onRetry={() => refetch()->ignore} />
        </View>
      : React.null}
  </>, (
    backButton,
    isRefetchError,
    isRefetching,
    refetch,
    draftCount,
    gtPhone,
    listBackgroundColor,
  ))
  let onEndReached = React.useCallback4(() => {
    if hasNextPage && !isFetching && !isError {
      fetchNextPage()->ignore
    }
  }, (hasNextPage, isFetching, isError, fetchNextPage))
  let emptyComponent = React.useMemo5(() =>
    if isLoading || isRefetching {
      <View style={Style.Array([U.pyXl, Ui.alignCenter])}>
        <U.Loader size=#lg />
      </View>
    } else if isError {
      <U.EmptyState
        testID="draftsLoadError"
        icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
        message={l(Lingui.msg({message: "Could not load drafts. Please try again."}))}
        button={{
          testID: "draftsRetryButton",
          label: l(Lingui.msg({message: "Retry loading drafts"})),
          text: l(Lingui.msg({message: "Retry"})),
          onPress: () => refetch()->ignore,
          color: #primary,
          size: #small,
        }}
        style={Style.Array([Ui.justifyCenter, Style.Object(dict{"minHeight": V.toUnknown(500.)})])}
      />
    } else {
      <U.EmptyState
        icon=SvgIconPageX.\"PageX_Stroke2_Corner0_Rounded_Large"
        message={l(Lingui.msg({message: "No drafts yet"}))}
        style={Style.Array([Ui.justifyCenter, Style.Object(dict{"minHeight": V.toUnknown(500.)})])}
      />
    }
  , (isLoading, isRefetching, isError, refetch, l))
  let footerComponent = U.useMemo8(() => <>
    {draftCount > 5 && !isError
      ? <View style={Style.Array([Ui.alignCenter, U.py2xl])}>
          <Ui.Text style={Style.Array([Ui.textCenter, Style.Object(t.atoms.text_contrast_medium)])}>
            {Lingui.trans(Lingui.msg({message: "So many thoughts, you should post one"}))}
          </Ui.Text>
        </View>
      : React.null}
    <U.ListFooter
      isFetchingNextPage
      hasNextPage
      error={isFetchNextPageError
        ? Some(l(Lingui.msg({message: "Could not load drafts. Please try again."})))
        : None}
      onRetry=fetchNextPage
      style={Style.Array([U.borderTransparent])}
    />
  </>, (
    isFetchingNextPage,
    hasNextPage,
    isError,
    isFetchNextPageError,
    fetchNextPage,
    draftCount,
    t,
    l,
  ))
  <U.DialogOuter control onOpen={() => refetch()->ignore} nativeOptions={{"fullHeight": true}}>
    {U.isNative ? header : React.null}
    <U.FlatList
      data=drafts
      renderItem
      keyExtractor={item => item.id}
      listHeaderComponent={U.webNode(header)}
      stickyHeaderIndices={U.webIndices([0])}
      listEmptyComponent=emptyComponent
      listFooterComponent=footerComponent
      onEndReached
      onEndReachedThreshold=0.5
      style={Style.Array([
        U.px0,
        Ui.web(Style.Object(dict{"minHeight": V.toUnknown(500.)})),
        Style.Object(dict{"backgroundColor": V.toUnknown(listBackgroundColor)}),
      ])}
      webInnerContentContainerStyle={Style.Array([U.py0])}
      contentContainerStyle={Style.Array([Ui.pbXl])}
    />
  </U.DialogOuter>
}

let \"DraftsListDialog" = React.component(\"DraftsListDialog")
let make = \"DraftsListDialog"
