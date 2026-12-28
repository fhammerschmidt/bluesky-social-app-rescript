type payload = {...AtmosphereMetricTypes.context, ...AtmosphereAppMetric.metric}

@val @scope("Object")
external merge: (
  dict<unknown>,
  AtmosphereMetricTypes.context,
  AtmosphereAppMetric.metric,
) => payload = "assign"

@send
external send: (
  PostUi.analytics,
  [
    | #"atmosphere:appCard:detailsOpened"
    | #"atmosphere:appDialog:websitePressed"
    | #"atmosphere:appDialog:profilePressed"
  ],
  payload,
) => unit = "metric"

let log = (analytics, context, metric, event) =>
  context->Option.forEach(context => send(analytics, event, merge(dict{}, context, metric)))
