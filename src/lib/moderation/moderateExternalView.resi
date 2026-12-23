type view = {title: string, description: string}

let moderateExternalView: (
  view,
  Bindings.ProfileModeration.options,
) => Bindings.ProfileModeration.decision
