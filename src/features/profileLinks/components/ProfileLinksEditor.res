module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

type addPillProps = {onPress: unit => unit}

let addLinkPill = React.component(({onPress}: addPillProps) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  <ProfileLinkDialogUi.AddButton
    testID="profileLinkAddBtn"
    label={l(Lingui.msgTag`Add a link`)}
    size=#small
    color=#secondary
    variant=#outline
    onPress
    style={Style.Object(
      dict{
        // The outline variant draws a hairline on native; this wants a full point.
        "borderStyle": Bindings.JsValue.toUnknown("dashed"),
        "borderWidth": Bindings.JsValue.toUnknown(PillSize.pillDashedBorder),
        "borderColor": Bindings.JsValue.toUnknown(t.palette->RescriptUi.contrast600),
        "paddingVertical": Bindings.JsValue.toUnknown(
          PillSize.pillVertical - PillSize.pillDashedBorder,
        ),
        "paddingLeft": Bindings.JsValue.toUnknown(PillSize.pillLeft - PillSize.pillDashedBorder),
        "paddingRight": Bindings.JsValue.toUnknown(
          PillSize.pillRightText - PillSize.pillDashedBorder,
        ),
      },
    )}
  >
    <ProfileLinkDialogUi.ButtonIcon icon={SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded"} />
    <ProfileLinkDialogUi.StyledButtonText
      style={Style.Object(dict{"marginLeft": Bindings.JsValue.toUnknown(-2)})}
    >
      {Lingui.trans(Lingui.msg({message: "Add link"}))}
    </ProfileLinkDialogUi.StyledButtonText>
  </ProfileLinkDialogUi.AddButton>
})

type props = {
  did: string,
  links: array<ProfileLinkTypes.profileLink>,
  onChange: array<ProfileLinkTypes.profileLink> => unit,
  onDragStateChange?: bool => unit,
}

// Edits stay local until the profile is saved.
let make = React.component(({did, links, onChange, ?onDragStateChange}: props) => {
  let l = Lingui.useLingui().translate
  let formControl = BadgeUi.useDialogControl()
  let (editingIndex, setEditingIndex) = Bindings.ReactState.useNullIntState(Null.null)
  let editing = switch editingIndex {
  | Null.Value(index) => links->Array.get(index)->Nullable.fromOption
  | Null => Nullable.null
  }
  let row = Row.buildProfileRow(links, false)
  let rowKeys = row->Array.map(item =>
    switch item {
    | Row.Germ({key}) | Link({key}) => key
    }
  )
  let openForm = index => {
    setEditingIndex(index)
    formControl->BadgeUi.openDialog
  }
  let moveBy = (key, offset) => {
    let from = rowKeys->Array.indexOf(key)
    let to = from + offset
    if from >= 0 && to >= 0 && to < rowKeys->Array.length {
      let next = [...rowKeys]
      next->Array.splice(~start=from, ~remove=1, ~insert=[])->ignore
      next->Array.splice(~start=to, ~remove=0, ~insert=[key])->ignore
      onChange(Row.reorderLinks(next, links))
    }
  }
  let a11yActionsFor = key =>
    dict{
      "accessibilityActions": Bindings.JsValue.toUnknown([
        {ProfileLinkDialogUi.name: "moveEarlier", label: l(Lingui.msgTag`Move earlier`)},
        {ProfileLinkDialogUi.name: "moveLater", label: l(Lingui.msgTag`Move later`)},
      ]),
      "onAccessibilityAction": Bindings.JsValue.toUnknown((
        event: ProfileLinkDialogUi.accessibilityEvent,
      ) => {
        if event.nativeEvent["actionName"] == "moveEarlier" {
          moveBy(key, -1)
        }
        if event.nativeEvent["actionName"] == "moveLater" {
          moveBy(key, 1)
        }
      }),
    }
  let items = row->Array.filterMap(item =>
    switch item {
    | Row.Germ(_) => None
    | Link({link, key}) =>
      let index = links->Array.indexOf(link)
      Some({
        ProfileLinkDialogUi.SortablePills.key,
        label: LinkPill.linkLabel(link),
        node: <LinkPill
          did
          link
          label={l(Lingui.msgTag`Edit ${Lingui.Text(LinkPill.linkLabel(link))}`)}
          onPress={() => openForm(Null.make(index))}
          handle=true
          testID="profileLinkEditorPill"
          a11yActions={a11yActionsFor(key)}
        />,
        ghost: <LinkPill link did handle=true />,
      })
    }
  )
  <Bindings.NativeView>
    <ProfileLinkDialogUi.LabelText>
      {Lingui.trans(Lingui.msg({message: "Links"}))}
    </ProfileLinkDialogUi.LabelText>
    {React.jsx(
      ProfileLinkDialogUi.SortablePills.make,
      {
        items,
        onReorder: keys => onChange(Row.reorderLinks(keys, links)),
        onDragStateChange,
        trailing: links->Array.length < ProfileLinkTypes.maxProfileLinks
          ? React.jsx(addLinkPill, {onPress: () => openForm(Null.null)})
          : React.null,
      },
    )}
    {React.jsx(
      ProfileLinkDialogUi.LinkFormDialog.make,
      {
        control: formControl,
        link: editing,
        existingUrls: links
        ->Array.filterWithIndex((_, i) =>
          switch editingIndex {
          | Null.Value(index) => i != index
          | Null => true
          }
        )
        ->Array.map(link => link.url),
        onSave: saved =>
          onChange(
            switch editingIndex {
            | Null.Value(index) => links->Array.mapWithIndex((link, i) => i == index ? saved : link)
            | Null => [...links, saved]
            },
          ),
        onRemove: switch editingIndex {
        | Null.Value(index) =>
          Some(() => onChange(links->Array.filterWithIndex((_, i) => i != index)))
        | Null => None
        },
      },
    )}
  </Bindings.NativeView>
})

let \"ProfileLinksEditor" = make
