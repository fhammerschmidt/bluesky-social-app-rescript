module Types = AtmosphereMetricTypes
type input<'a> = {hasData: bool, isError: bool, itemCount: int, pages?: array<array<'a>>}
type result = {logRefresh: unit => unit}

let useLoadMetrics = ({hasData, isError, itemCount, ?pages}: input<'a>): result => {
  let analytics = PostUi.useAnalytics()
  let scope = AtmosphereMetricsContext.useAtmosphereMetricsSnapshot().scope->Null.toOption
  let context =
    scope->Option.map((scope): Types.context => {tab: ?scope.tab, surface: scope.surface})
  let isActive = scope->Option.mapOr(false, scope => scope.isActive)
  let logged = React.useRef(false)
  let pageCount = React.useRef(pages->Option.mapOr(0, Array.length))
  ReactState.useEffectEveryRender(() => {
    switch context {
    | Some(context) if isActive && !logged.current && (hasData || isError) =>
      let state = if !hasData {
        #error
      } else if itemCount > 0 {
        #populated
      } else {
        #empty
      }
      PostUi.metricEvent(
        analytics,
        MetricEvent.atmosphereContentLoaded,
        {tab: ?context.tab, surface: context.surface, state, itemCount},
      )
      logged.current = true
    | _ => ()
    }
  })
  // Count observed growth, not fetch promises: refetch/cancelled callers
  // can finish with the same pages and do not count as another loaded page.
  ReactState.useEffectEveryRender(() => {
    let previousPageCount = pageCount.current
    pageCount.current = pages->Option.mapOr(0, Array.length)
    switch (context, pages) {
    | (Some(context), Some(pages))
      if previousPageCount > 0 && Array.length(pages) > previousPageCount =>
      let totalItemCount = ref(0)
      for pageIndex in 0 to Array.length(pages) - 1 {
        let page = pages[pageIndex]->Option.getOrThrow
        let itemCount = Array.length(page)
        totalItemCount := totalItemCount.contents + itemCount
        if pageIndex >= previousPageCount {
          PostUi.metricEvent(
            analytics,
            MetricEvent.atmosphereListPageLoaded,
            {
              tab: ?context.tab,
              surface: context.surface,
              pageIndex,
              itemCount,
              totalItemCount: totalItemCount.contents,
            },
          )
        }
      }
    | _ => ()
    }
  })
  {
    logRefresh: () =>
      context->Option.forEach(context =>
        PostUi.metricEvent(analytics, MetricEvent.atmosphereContentRefresh, context)
      ),
  }
}
