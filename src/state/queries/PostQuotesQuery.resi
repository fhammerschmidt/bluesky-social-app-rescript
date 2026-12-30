type options = {quoteSort: QuoteQueryCache.sort, enabled?: bool}

let usePostQuotesQuery: (
  option<string>,
  options,
) => ReactQuery.infiniteQueryResult<QuoteQueryCache.page>

type fetchResult<'post> = {
  data?: {pages: array<{posts: array<'post>}>},
  hasNextPage: bool,
  isError: bool,
}

let fetchNextNonEmptyPage: (unit => promise<fetchResult<'post>>) => promise<unit>

let quotesNextPage: ReactQuery.infiniteQueryResult<QuoteQueryCache.page> => unit => promise<
  fetchResult<RescriptAtproto.PostView.t>,
>
