let metrics = MetricsClient.make()

let toClout = value =>
  switch value {
  | Nullable.Value(n) => Some(Math.max(0.0, Math.round(Math.log(n))))
  | _ => None
  }
