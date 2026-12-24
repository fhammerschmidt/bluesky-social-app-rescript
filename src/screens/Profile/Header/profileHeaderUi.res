module Profile = Bindings.ProfileModeration

type labeler = Profile.labeler

type rootProps = {
  profile: Profile.view,
  labeler: Nullable.t<labeler>,
  descriptionRT: Null.t<Bindings.RichText.t>,
  moderationOpts: Profile.options,
  hideBackButton?: bool,
  isPlaceholderProfile?: bool,
  setMinimumHeight: float => unit,
}

// The root's object-rest operation preserves unknown and symbol fields; these
// projections refer only to fields of that already typed source record.
@get external profile: dict<unknown> => Profile.view = "profile"
@get external labeler: dict<unknown> => Nullable.t<labeler> = "labeler"
@get external hideBackButton: dict<unknown> => option<bool> = "hideBackButton"

@module("#/screens/Profile/Header/ProfileHeaderStandard")
external standard: React.component<dict<unknown>> = "ProfileHeaderStandard"

@module("#/screens/Profile/Header/ProfileHeaderLabeler")
external labelerHeader: React.component<dict<unknown>> = "ProfileHeaderLabeler"

module StandardButtons = {
  type props = {
    profile: Profile.view,
    moderation: Profile.decision,
    moderationOpts: Profile.options,
    minimal: bool,
  }

  @module("#/screens/Profile/Header/ProfileHeaderStandard")
  external make: React.component<props> = "HeaderStandardButtons"
}

module LabelerButtons = {
  type props = {profile: Profile.view, minimal: bool}

  @module("#/screens/Profile/Header/ProfileHeaderLabeler")
  external make: React.component<props> = "HeaderLabelerButtons"
}

@module("#/state/shell/light-status-bar")
external useSetLightStatusBar: bool => unit = "useSetLightStatusBar"
