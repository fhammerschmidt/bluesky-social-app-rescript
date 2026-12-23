module Types = GifPickerTypes
module Category = GifCategoryPills
module A = AddMembersFlowUi
module V = Bindings.JsValue
module P = DmProfilePickerUi

type props = {
  control: BadgeUi.dialogControl,
  onClose?: unit => unit,
  onSelectGif: Types.gif => unit,
}

module Outer = {
  type props = {
    control: BadgeUi.dialogControl,
    onClose: option<unit => unit>,
    nativeOptions: dict<unknown>,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

@module("#/components/Dialog") external dialogHandle: React.component<dict<unknown>> = "Handle"
@module("#/components/Dialog") external dialogClose: React.component<dict<unknown>> = "Close"
@module("#/alf") external iosProps: dict<unknown> => dict<unknown> = "ios"

module ErrorBoundary = {
  type props = {renderError: unknown => React.element, children: React.element}
  @module("#/view/com/util/ErrorBoundary") external make: React.component<props> = "ErrorBoundary"
}

@val external stringify: unknown => string = "String"

@module("#/components/hooks/useThrottledValue")
external useThrottledValue: (string, float) => string = "useThrottledValue"

@module("react") external useStringState: string => (string, string => unit) = "useState"

type recents = {
  getRecents: unit => array<Types.gif>,
  addRecent: Types.gif => unit,
  hasRecents: bool,
}

@module("#/features/gifPicker/hooks/useRecentGifs")
external useRecentGifs: unit => recents = "useRecentGifs"

type page = {results: array<Types.gif>}
type data = {pages: array<page>}

type queryResult = {
  data: Nullable.t<data>,
  fetchNextPage: unit => promise<unknown>,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  error: unknown,
  isPending: bool,
  isError: bool,
  isSearching: bool,
  refetch: unit => promise<unknown>,
}

type enabled = {enabled: bool}

@module("#/features/gifPicker/hooks/useGifPickerData")
external useGifPickerData: (string, enabled) => queryResult = "useGifPickerData"

module Body = {
  @react.component
  let make = (~control, ~onSelectGif) => {
    let textInputRef = React.useRef(Nullable.null)
    let listRef = React.useRef(Nullable.null)
    let (rawSearch, setRawSearch) = useStringState("")
    let (activeCategory, setActiveCategory) = useStringState("trending")
    let search = useThrottledValue(rawSearch, 750.)
    let {getRecents, addRecent, hasRecents} = useRecentGifs()
    let activeCategorySearchterm =
      Category.\"GIF_CATEGORIES"
      ->Array.find(c => c.id == activeCategory)
      ->Option.flatMap(c => c.searchterm->Null.toOption)
      ->Option.getOr("")
    let effectiveSearch = rawSearch != "" && search != "" ? search : activeCategorySearchterm
    let isRecentsActive = activeCategory == "recents" && rawSearch == ""
    let {
      data,
      fetchNextPage,
      isFetchingNextPage,
      hasNextPage,
      error,
      isPending,
      isError,
      isSearching,
      refetch,
    } = useGifPickerData(effectiveSearch, {enabled: !isRecentsActive})
    let networkItems = Types.dedupeById(
      switch data {
      | Nullable.Value(data) => data.pages->Array.flatMap(page => page.results)
      | _ => []
      },
    )
    let items = isRecentsActive ? getRecents() : networkItems
    let hasData = items->Array.length > 0
    let onEndReached = () => {
      if !isRecentsActive && !isFetchingNextPage && hasNextPage && !V.isTruthy(error) {
        fetchNextPage()->ignore
      }
    }
    React.useEffect2(() => {
      switch listRef.current {
      | Nullable.Value(list) => list->A.scrollToOffset({offset: 0., animated: false})
      | _ => ()
      }
      None
    }, (effectiveSearch, isRecentsActive))
    let onClearSearch = () => {
      setRawSearch("")
      setActiveCategory("trending")
      switch textInputRef.current {
      | Nullable.Value(input) => input->A.focus
      | _ => ()
      }
    }
    let onGoBack = () => {
      if isSearching || activeCategory != "trending" {
        onClearSearch()
      } else {
        control->BadgeUi.close
      }
    }
    let onChangeSearch = React.useCallback0(text => setRawSearch(text))
    let onSelectCategory = React.useCallback0((category: Category.category) =>
      setActiveCategory(category.id)
    )
    let handleSelectGif = gif => {
      addRecent(gif)
      onSelectGif(gif)
    }
    let showPills = rawSearch == ""
    let header =
      <>
        {React.jsx(
          GifPickerHeader.\"GifPickerHeader",
          {
            inputRef: textInputRef,
            value: rawSearch,
            onChangeText: onChangeSearch,
            onClear: onClearSearch,
            onEscape: () => control->BadgeUi.close,
          },
        )}
        {showPills
          ? React.jsx(
              Category.\"GifCategoryPills",
              {activeId: activeCategory, onSelect: onSelectCategory, hasRecents},
            )
          : React.null}
        {!hasData
          ? React.jsx(
              GifPickerPlaceholder.\"GifPickerPlaceholder",
              {
                isLoading: !isRecentsActive && isPending,
                isError: !isRecentsActive && isError,
                isSearching,
                isRecentsEmpty: isRecentsActive,
                query: effectiveSearch,
                onRetry: refetch,
                onGoBack,
              },
            )
          : React.null}
      </>
    <>
      {React.jsx(dialogClose, dict{})}
      {React.jsx(
        GifPickerGrid.\"GifPickerGrid",
        {
          ref: listRef,
          items,
          header,
          hasData,
          isFetchingNextPage: !isRecentsActive && isFetchingNextPage,
          error: isRecentsActive ? V.toUnknown(Nullable.null) : error,
          fetchNextPage,
          onEndReached,
          onSelectGif: handleSelectGif,
        },
      )}
    </>
  }
}

let \"GifPickerDialog" = ({control, ?onClose, onSelectGif: onSelectGifProp}: props) =>
  <Outer
    control
    onClose
    nativeOptions={dict{
      "bottomInset": V.toUnknown(0.),
      ...iosProps(dict{"cornerRadius": V.toUnknown(Nullable.undefined)}),
      "fullHeight": V.toUnknown(true),
    }}
  >
    {React.jsx(dialogHandle, dict{})}
    <ErrorBoundary
      renderError={error =>
        React.jsx(GifPickerErrorBoundary.\"GifPickerErrorBoundary", {details: stringify(error)})}
    >
      <Body control onSelectGif={gif => control->BadgeUi.closeThen(() => onSelectGifProp(gif))} />
    </ErrorBoundary>
  </Outer>

let \"GifPickerDialog" = React.component(\"GifPickerDialog")
