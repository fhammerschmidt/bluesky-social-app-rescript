@val @scope("Object")
external merge: (
  dict<unknown>,
  AtmosphereMetricTypes.context,
  AtmosphereAppMetric.metric,
) => AtmosphereMetricTypes.appContext = "assign"

let log = (
  analytics,
  context,
  metric,
  event: MetricEvent.event<AtmosphereMetricTypes.appContext>,
) =>
  context->Option.forEach(context =>
    PostUi.metricEvent(analytics, event, merge(dict{}, context, metric))
  )
