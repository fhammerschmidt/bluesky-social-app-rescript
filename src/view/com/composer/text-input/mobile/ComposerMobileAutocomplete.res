module U = ComposerAutocompleteUi
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module A = Bindings.Reanimated
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
let a = U.atoms
let styles = values => Style.Array(values)

module ProfileCard = {
  @react.component
  let make = (~profile: Profile.view, ~itemIndex: int, ~totalItems: int, ~onPress) => {
    let t = Ui.useTheme()
    let handle = profile->Profile.handle
    let displayName = DisplayNames.sanitizeDisplayName(
      switch profile->Profile.displayName {
      | Nullable.Value(displayName) if displayName != "" => displayName
      | _ => Handles.sanitizeHandle(handle, None, None)
      },
      Nullable.undefined,
    )
    <View
      key={profile->Profile.did}
      style={styles([
        itemIndex != totalItems - 1 ? a.border_b : Style.False,
        t.atoms->U.borderContrastHigh,
        a.px_sm,
        a.py_md,
      ])}
    >
      <U.PressableScale
        testID="autocompleteButton"
        style={styles([a.flex_row, a.gap_lg, a.justify_between, a.align_center])}
        onPress
        accessibilityLabel={"Select " ++ handle}
        accessibilityHint=""
      >
        <View style={styles([a.flex_row, a.gap_sm, a.align_center, a.flex_1])}>
          <U.UserAvatar
            avatar={switch profile->Profile.avatar {
            | Nullable.Value(avatar) => Null.make(avatar)
            | _ => Null.null
            }}
            size=24.
            kind={U.labeler(profile) ? #labeler : #user}
          />
          <View
            style={styles([a.flex_row, a.align_center, a.gap_xs, U.platformIos({ios: a.flex_1})])}
          >
            <Ui.Text
              style={styles([a.text_md, a.font_semi_bold, a.leading_snug])}
              emoji=true
              numberOfLines=1.
            >
              {React.string(displayName)}
            </Ui.Text>
            <ProfileBadges profile size=#sm />
          </View>
        </View>
        <Ui.Text
          style={styles([Style.Object(t.atoms.text_contrast_medium), a.text_right, a.leading_snug])}
          numberOfLines=1.
        >
          {React.string(Handles.sanitizeHandle(handle, Some("@"), None))}
        </Ui.Text>
      </U.PressableScale>
    </View>
  }
}

type props = {prefix: string, onSelect: string => unit}

let \"Autocomplete" = ({prefix, onSelect}: props) => {
  let t = Ui.useTheme()
  let {data, isFetching} = U.useActorAutocomplete(prefix, true)
  if prefix == "" {
    React.null
  } else {
    <A.TransitionView
      entering={A.fadeInDown->A.duration(200.)}
      exiting={A.fadeOut->A.duration(100.)}
      style={styles([
        Style.Object(t.atoms.bg),
        a.mt_sm,
        a.border,
        a.rounded_sm,
        t.atoms->U.borderContrastHigh,
        Style.Object(dict{"marginLeft": V.toUnknown(-62.)}),
      ])}
    >
      {switch data {
      | Nullable.Value(suggestions) if Array.length(suggestions) > 0 =>
        let visible = suggestions->Array.slice(~start=0, ~end=5)
        visible
        ->Array.mapWithIndex((item, index) =>
          <ProfileCard
            key={item->Profile.did}
            profile=item
            itemIndex=index
            totalItems={Array.length(visible)}
            onPress={() => onSelect(item->Profile.handle)}
          />
        )
        ->React.array
      | _ =>
        <Ui.Text style={styles([a.text_md, a.px_sm, a.py_md])}>
          {isFetching
            ? Lingui.trans(Lingui.msg({message: "Loading..."}))
            : Lingui.trans(Lingui.msg({message: "No result"}))}
        </Ui.Text>
      }}
    </A.TransitionView>
  }
}

let make = React.component(\"Autocomplete")
