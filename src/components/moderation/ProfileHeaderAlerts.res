module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type props = {
  moderation: Profile.decision,
  profile: Profile.view,
  style?: Bindings.NativeStyle.t,
}

let renderCauses = causes =>
  React.array(
    causes
    ->Array.filterWithIndex((cause, index) => Moderation.unique(cause, index, causes))
    ->Array.map(cause =>
      React.jsxKeyed(
        Pills.\"Label",
        {size: #lg, cause},
        ~key=Moderation.getModerationCauseKey(cause),
        (),
      )
    ),
  )

let \"ProfileHeaderAlerts" = React.component(({moderation, profile, ?style}: props) => {
  let modui = Profile.ui(moderation, "profileView")
  let mutedOnlyReposts = switch Profile.viewer(profile) {
  | Nullable.Value(viewer) => Profile.mutedOnlyReposts(viewer)
  | _ => Nullable.undefined
  }
  if (
    !JsValue.isTruthy(mutedOnlyReposts) &&
    !JsValue.isTruthy(Profile.alert(modui)) &&
    !Moderation.inform(modui)
  ) {
    React.null
  } else {
    React.jsxs(
      Pills.\"Row",
      {
        size: #lg,
        ?style,
        children: React.array([
          renderCauses(Moderation.alerts(modui)),
          renderCauses(Moderation.informs(modui)),
          switch mutedOnlyReposts {
          | Nullable.Value(true) => React.jsx(Pills.\"MutedOnlyReposts", {size: #lg})
          | Value(false) => Bindings.ReactElements.falseNode
          | Null => React.null
          | Undefined => Bindings.ReactElements.undefined
          },
        ]),
      },
    )
  }
})

let make = \"ProfileHeaderAlerts"
