module Profile = Bindings.ProfileModeration
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = {
  profiles: array<Profile.view>,
  size?: float,
  numPending?: float,
  backgroundColor?: string,
  borderWidth?: float,
  overlap?: float,
  lastOnTop?: bool,
}

type fetchProps = {profiles: array<string>, size?: float, backgroundColor?: string}

type item = {
  key: string,
  profile: Nullable.t<Profile.view>,
  moderation: Nullable.t<Profile.decision>,
}

@get external overlap: props => Nullable.t<float> = "overlap"
@get external numPending: props => Nullable.t<float> = "numPending"
@get external backgroundColor: props => Nullable.t<string> = "backgroundColor"
type count = {length: float}
@val @scope("Array") external fromLength: count => array<unknown> = "from"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

type associated = {labeler?: bool}
@get external associated: Profile.view => Nullable.t<associated> = "associated"

module UserAvatar = {
  type props = {
    size: float,
    avatar: Nullable.t<string>,
    @as("type") kind: [#labeler | #user],
    moderation: Profile.ui,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

let \"AvatarStack" = React.component((props: props) => {
  let profiles = props.profiles
  let size = props.size->Option.getOr(26.0)
  let borderWidth = props.borderWidth->Option.getOr(1.0)
  let translation = props->overlap->Nullable.toOption->Option.getOr(size /. 3.0)
  let lastOnTop = props.lastOnTop->Option.getOr(false)
  let t = Ui.useTheme()
  let moderationOpts = useModerationOpts()
  let pending =
    props.numPending->Option.map(JsValue.isTruthy)->Option.getOr(false) &&
      profiles->Array.length == 0
  let items = switch moderationOpts {
  | Nullable.Value(options) if !pending =>
    profiles->Array.map(profile => {
      key: Profile.did(profile),
      profile: Nullable.make(profile),
      moderation: Nullable.make(Profile.moderate(profile, options)),
    })
  | _ =>
    fromLength({
      length: props
      ->numPending
      ->Nullable.toOption
      ->Option.getOr(profiles->Array.length->Int.toFloat),
    })->Array.mapWithIndex((_, i) => {
      key: Int.toString(i),
      profile: Nullable.null,
      moderation: Nullable.null,
    })
  }
  <View
    style={Style.Array([
      Ui.flexRow,
      Ui.alignCenter,
      Ui.relative,
      Style.Object(
        dict{
          "width": JsValue.toUnknown(
            size +. (items->Array.length->Int.toFloat -. 1.0) *. (size -. translation),
          ),
        },
      ),
    ])}
  >
    {items
    ->Array.mapWithIndex((item, i) =>
      <View
        key={item.key}
        style={Style.Array([
          Style.Object(t.atoms.bg_contrast_25),
          Ui.relative,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(size),
              "height": JsValue.toUnknown(size),
              "left": JsValue.toUnknown(i->Int.toFloat *. -1.0 *. translation),
              "borderWidth": JsValue.toUnknown(borderWidth),
              "borderColor": JsValue.toUnknown(
                switch props->backgroundColor {
                | Nullable.Value(color) => color
                | _ => t.atoms.bg->Ui.backgroundColor
                },
              ),
              "borderRadius": JsValue.toUnknown(999.0),
              "zIndex": JsValue.toUnknown(lastOnTop ? i : 3 - i),
            },
          ),
        ])}
      >
        {switch (item.profile, item.moderation) {
        | (Nullable.Value(profile), Nullable.Value(moderation)) =>
          let kind = switch associated(profile) {
          | Nullable.Value(data) if data.labeler->Option.getOr(false) => #labeler
          | _ => #user
          }
          <UserAvatar
            size={size -. borderWidth *. 2.0}
            avatar={Profile.avatar(profile)}
            kind
            moderation={Profile.ui(moderation, "avatar")}
          />
        | _ => React.null
        }}
      </View>
    )
    ->React.array}
  </View>
})

let make = \"AvatarStack"

type queryOptions = {handles: array<string>}
type data = {profiles: Nullable.t<array<Profile.view>>}
type queryError
type query = {data: Nullable.t<data>, error: Nullable.t<queryError>}
type logDetails = {safeMessage: queryError}
type logger

@module("#/state/queries/profile")
external useProfilesQuery: queryOptions => query = "useProfilesQuery"

@get external errorName: queryError => string = "name"
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, logDetails) => unit = "error"

let \"AvatarStackWithFetch" = React.component((props: fetchProps) => {
  let {data, error} = useProfilesQuery({handles: props.profiles})
  switch error {
  | Nullable.Value(error) =>
    if errorName(error) != "AbortError" {
      logger->logError("Error fetching profiles for AvatarStack", {safeMessage: error})
    }
    React.null
  | _ =>
    let profiles = switch data {
    | Nullable.Value(data) => data.profiles->Nullable.toOption->Option.getOr([])
    | _ => []
    }
    React.jsx(
      make,
      {
        profiles,
        numPending: props.profiles->Array.length->Int.toFloat,
        size: ?props.size,
        backgroundColor: ?props.backgroundColor,
      },
    )
  }
})
