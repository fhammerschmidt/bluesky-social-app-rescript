module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module V = Bindings.JsValue

@module("#/features/liveEvents/context")
external useUserPreferencedLiveEvents: unit => LiveEventCardUi.events =
  "useUserPreferencedLiveEvents"

type layoutBreakpoints = {rightNavVisible: bool}
@module("#/alf") external useLayoutBreakpoints: unit => layoutBreakpoints = "useLayoutBreakpoints"

// All actions carry an object discriminator. Undo actions originate from the
// existing mutation controller and are forwarded verbatim, including its
// internal __canUndo flag.
@tag("type")
type action =
  | @as("hideFeed") HideFeed({id: string})
  | @as("unhideFeed") UnhideFeed({id: string})
  | @as("toggleHideAllFeeds") ToggleHideAllFeeds({__canUndo: bool})

type success = {undoAction: Null.t<action>}

type updateOptions = {
  feed: LiveEventCardUi.feed,
  metricContext: LiveEventCardUi.metricContext,
  onUpdateSuccess: success => unit,
}

type mutation = {mutate: action => unit, variables: Nullable.t<action>}

@module("#/features/liveEvents/preferences")
external useUpdateLiveEventPreferences: updateOptions => mutation = "useUpdateLiveEventPreferences"

module Button = {
  type props = {
    label: string,
    size: [#tiny],
    shape: [#round],
    style: Style.t,
    onPress: unit => unit,
    children: LiveEventCardUi.Link.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let useDismiss = (feed, metricContext) => {
  let {translate: l} = Lingui.useLingui()
  // The mutation callbacks capture the mutate function returned by this
  // render, not a mutable hook ref pointing at a later render.
  let updateSlot = ref(None)
  let {mutate: update, variables} = useUpdateLiveEventPreferences({
    feed,
    metricContext,
    onUpdateSuccess: ({undoAction}) =>
      RescriptUi.Toast.show(
        <RescriptUi.Toast.Outer>
          <RescriptUi.Toast.Icon />
          <RescriptUi.Toast.Text>
            {switch undoAction {
            | Value(_) => Lingui.trans(Lingui.msgTag`Live event hidden`)
            | Null => Lingui.trans(Lingui.msgTag`Live event unhidden`)
            }}
          </RescriptUi.Toast.Text>
          {switch undoAction {
          | Value(action) =>
            <RescriptUi.Toast.Action
              label={l(Lingui.msgTag`Undo`)}
              onPress={() => {
                // A toast action cannot be pressed until the hook returned
                // and this render's mutate closure was initialized.
                (updateSlot.contents->Option.getUnsafe)(action)
              }}
            >
              {Lingui.trans(Lingui.msgTag`Undo`)}
            </RescriptUi.Toast.Action>
          | Null => React.null
          }}
        </RescriptUi.Toast.Outer>,
        {kind: #success},
      ),
  })
  updateSlot := Some(update)
  (l, update, variables)
}

let dismissButton = (feed: LiveEventCardUi.feed, l, update, style) => {
  // Both original layouts use the wide image's colors for the close button.
  let layout = feed.layouts.wide
  <Button
    label={l(Lingui.msgTag`Dismiss live event banner`)}
    size=#tiny
    shape=#round
    style
    onPress={() => update(HideFeed({id: feed.id}))}
  >
    {({hovered, pressed}) => <>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.inset0,
          RescriptUi.roundedFull,
          Style.Object(
            dict{
              "backgroundColor": V.toUnknown(layout.overlayColor),
              "opacity": V.toUnknown(hovered || pressed ? 0.8 : 0.6),
            },
          ),
        ])}
      />
      {React.jsx(
        SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
        dict{
          "size": V.toUnknown("xs"),
          "fill": V.toUnknown(layout.textColor),
          "style": V.toUnknown([RescriptUi.z20]),
        },
      )}
    </>}
  </Button>
}
