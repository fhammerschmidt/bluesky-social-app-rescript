module Lingui = Bindings.Lingui

type props = {
  isLoading: bool,
  isError: bool,
  isSearching: bool,
  isRecentsEmpty: bool,
  query: string,
  onRetry: unit => promise<unknown>,
  onGoBack: unit => unit,
}

let \"GifPickerPlaceholder" = (
  {isLoading, isError, isSearching, isRecentsEmpty, query, onRetry, onGoBack}: props,
) => {
  let l = Lingui.useLingui().translate
  let emptyMessage = isSearching
    ? l(
        Lingui.msg({
          message: Lingui.macroTemplate`No GIFs found for "${Lingui.Text(query)}".`,
          comment: "Empty-state message shown in the GIF picker when a search returns zero results. Placeholder is the user’s search query.",
        }),
      )
    : isRecentsEmpty
    ? l(
      Lingui.msg({
        message: "No recent GIFs yet. Pick one to see it here.",
        comment: "Empty-state message shown in the GIF picker’s Recents tab before the user has selected any GIFs.",
      }),
    )
    : l(
        Lingui.msg({
          message: "No GIFs to show right now. Try again in a moment.",
          comment: "Empty-state message shown when the trending/featured GIF feed returns no results (rare, usually a transient provider issue).",
        }),
      )
  React.jsx(
    Lists.\"ListMaybePlaceholder",
    {
      isLoading,
      isError,
      onRetry: ?(isError ? Some(onRetry) : None),
      onGoBack,
      emptyType: #results,
      sideBorders: Nullable.make(false),
      topBorder: false,
      errorTitle: Nullable.make(
        l(
          Lingui.msg({
            message: "Couldn’t load GIFs",
            comment: "Title of the error screen shown when the GIF provider request fails.",
          }),
        ),
      ),
      errorMessage: Nullable.make(
        l(
          Lingui.msg({
            message: "There was a problem loading GIFs. Check your connection and try again.",
            comment: "Body message of the error screen shown when the GIF provider request fails. Encourages the user to retry.",
          }),
        ),
      ),
      emptyMessage: Nullable.make(emptyMessage),
    },
  )
}

let \"GifPickerPlaceholder" = React.component(\"GifPickerPlaceholder")
