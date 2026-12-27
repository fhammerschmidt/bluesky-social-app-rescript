let create: (
  string,
  LegacyPostFeedTypes.params,
  array<FeedTuner.tunerFn>,
  option<string>,
  RescriptAtproto.Client.t,
  bool,
) => LegacyPostFeedTypes.api
