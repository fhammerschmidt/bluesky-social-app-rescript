module U = ComposerAutocompleteUi
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Renderer = Bindings.TiptapRenderer
module Tippy = Bindings.Tippy
module View = Bindings.NativeView
module Pressable = Bindings.NativePressable.HoverAction
module Lingui = Bindings.Lingui
let a = U.atoms
let styles = values => Style.Array(values)

module ProfileCard = {
  @react.component
  let make = (~profile, ~isSelected, ~onPress, ~onHover, ~moderationOpts) => {
    let t = Ui.useTheme()
    <Pressable
      style={styles([
        isSelected ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
        a.align_center,
        a.justify_between,
        a.flex_row,
        a.px_md,
        a.py_sm,
        a.gap_2xl,
        a.rounded_xs,
        a.transition_color,
      ])}
      onPress
      onPointerEnter=onHover
      accessibilityRole=#button
    >
      <View style={styles([a.flex_1])}>
        <U.ProfileHeader>
          <U.ProfileAvatar profile moderationOpts disabledPreview=true />
          <U.ProfileName profile moderationOpts />
        </U.ProfileHeader>
      </View>
    </Pressable>
  }
}

let \"MentionListImpl" = (props: U.suggestion, ref) => {
  let items = props->U.items
  let command = props->U.command
  let hide = props->U.hide
  let autocompleteRef = props->U.autocompleteRef
  let (selectedIndex, setSelectedIndex) = U.useIndexState(0.)
  let t = Ui.useTheme()
  let moderationOpts = U.useModerationOpts()
  let selectItem = index =>
    switch items->U.at(index) {
    | Nullable.Value(item) => command({id: item->Profile.handle})->ignore
    | _ => ()
    }
  let upHandler = () =>
    setSelectedIndex(
      Float.mod(
        selectedIndex +. Int.toFloat(Array.length(items)) -. 1.,
        Int.toFloat(Array.length(items)),
      ),
    )
  let downHandler = () =>
    setSelectedIndex(Float.mod(selectedIndex +. 1., Int.toFloat(Array.length(items))))
  React.useEffect1(() => {
    setSelectedIndex(0.)
    None
  }, [items])
  U.useImperativeHandle(autocompleteRef, () => {
    U.maybeClose: () => {
      hide()
      true
    },
  })
  React.useImperativeHandleOnEveryRender(ref, () => {
    U.onKeyDown: ({event}: U.keyDown) =>
      switch event.key {
      | "ArrowUp" =>
        upHandler()
        true
      | "ArrowDown" =>
        downHandler()
        true
      | "Enter" | "Tab" =>
        selectItem(selectedIndex)
        true
      | _ => false
      },
  })
  switch moderationOpts {
  | Nullable.Value(moderationOpts) =>
    <div className="items">
      <View
        style={styles([
          Style.Object(t.atoms.border_contrast_low),
          Style.Object(t.atoms.bg),
          a.rounded_sm,
          a.border,
          a.p_xs,
          Style.Object(dict{"width": V.toUnknown(300.)}),
        ])}
      >
        {if Array.length(items) > 0 {
          items
          ->Array.mapWithIndex((item, index) =>
            <ProfileCard
              key={item->Profile.handle}
              profile=item
              isSelected={selectedIndex === Int.toFloat(index)}
              onPress={() => selectItem(Int.toFloat(index))}
              onHover={() => setSelectedIndex(Int.toFloat(index))}
              moderationOpts
            />
          )
          ->React.array
        } else {
          <Ui.Text style={styles([a.text_sm, a.px_md, a.py_md])}>
            {Lingui.trans(Lingui.msg({message: "No result"}))}
          </Ui.Text>
        }}
      </View>
    </div>
  | _ => React.null
  }
}

let mentionList = React.forwardRef(\"MentionListImpl")

type autocompleteApi = U.autocompleteApi

let createSuggestion = ({autocomplete, autocompleteRef}: U.createOptions): U.suggestionOptions => {
  items: async ({query}: U.query) => {
    let suggestions = await autocomplete({query: query})
    suggestions->Array.slice(~start=0, ~end=8)
  },
  render: () => {
    let component: ref<option<Renderer.renderer<U.mentionApi>>> = ref(None)
    let popup = ref(None)
    let firstPopup = () =>
      popup.contents->Option.flatMap(popups => popups->Tippy.at(0)->Nullable.toOption)
    let hide = () => {
      firstPopup()->Option.forEach(Tippy.destroy)
      component.contents->Option.forEach(Renderer.destroy)
    }
    {
      onStart: props => {
        let renderer = Renderer.make(
          mentionList,
          {
            props: dict{
              ...props,
              "autocompleteRef": V.toUnknown(autocompleteRef),
              "hide": V.toUnknown(hide),
            },
            editor: props->U.editor,
          },
        )
        component := Some(renderer)
        if V.isTruthy(props->U.clientRect) {
          popup := Some(
            Tippy.make(
              "body",
              {
                getReferenceClientRect: props->U.requiredClientRect,
                appendTo: () => Tippy.body,
                content: renderer->Renderer.element,
                showOnCreate: true,
                interactive: true,
                trigger: #manual,
                placement: #"bottom-start",
              },
            ),
          )
        }
      },
      onUpdate: props => {
        component.contents->Option.forEach(renderer => renderer->Renderer.updateProps(props))
        if V.isTruthy(props->U.clientRect) {
          firstPopup()->Option.forEach(popup =>
            popup->Tippy.setProps({getReferenceClientRect: props->U.requiredClientRect})
          )
        }
      },
      onKeyDown: props =>
        if props.event.key == "Escape" {
          false
        } else {
          switch component.contents {
          | Some(renderer) =>
            switch renderer->Renderer.ref {
            | Nullable.Value(api) => api->U.onKeyDown(props)
            | _ => false
            }
          | None => false
          }
        },
      onExit: () => hide(),
    }
  },
}
