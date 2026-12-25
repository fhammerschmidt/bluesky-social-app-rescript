type view = Bindings.SdkModeration.externalView

let moderateExternalView: (
  view,
  Bindings.ProfileModeration.options,
) => Bindings.ProfileModeration.decision
