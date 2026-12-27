let updateTrendingWidgetSnapshot = (trends, copy: TrendingWidgetTypes.copy, recId) =>
  Widgets.TrendingTopicsWidget.default.updateSnapshot({
    emptyMessage: copy.emptyMessage,
    shortTitle: copy.shortTitle,
    title: copy.title,
    topics: trends->JsArray.mapWithIndex((trend: TrendView.t, index): Widgets.LayoutTypes.topic => {
      displayName: trend.displayName,
      description: trend.description,
      destination: TrendingWidgetLinks.createWidgetTopicUrl(
        trend.link,
        {rank: Int.toFloat(index) + 1.0, recId: Nullable.fromOption(recId)},
      ),
    }),
  })
