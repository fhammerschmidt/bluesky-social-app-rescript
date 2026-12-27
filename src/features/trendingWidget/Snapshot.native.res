type widget
@module("#/features/trendingWidget/TrendingTopicsWidget") external widget: widget = "default"
@send external updateSnapshot: (widget, TrendingWidgetTypes.snapshot) => unit = "updateSnapshot"

let updateTrendingWidgetSnapshot = (trends, copy: TrendingWidgetTypes.copy, recId) =>
  widget->updateSnapshot({
    emptyMessage: copy.emptyMessage,
    shortTitle: copy.shortTitle,
    title: copy.title,
    topics: trends->JsArray.mapWithIndex((trend: TrendView.t, index): TrendingWidgetTypes.topic => {
      displayName: trend.displayName,
      description: trend.description,
      destination: TrendingWidgetLinks.createWidgetTopicUrl(
        trend.link,
        {rank: Int.toFloat(index) + 1.0, recId: Nullable.fromOption(recId)},
      ),
    }),
  })
