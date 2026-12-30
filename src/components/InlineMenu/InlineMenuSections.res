type section = {key: string, title?: string, items: array<React.element>}
@get external elementKey: React.element => Nullable.t<string> = "key"
@get external labelProps: React.element => InlineMenuTypes.labelProps = "props"
@get external menuItemProps: React.element => MenuTypes.itemProps = "props"

let isPart = (child, component) =>
  React.isValidElement(child) && ReactElements.elementType(child) === JsValue.toUnknown(component)

let keyOr = (element, fallback) =>
  if React.isValidElement(element) {
    elementKey(element)->Nullable.toOption->Option.getOr(Int.toString(fallback))
  } else {
    Int.toString(fallback)
  }

// Split children at dividers and section labels, retaining actual child identities.
let getSections = (children, ~labelText, ~divider) => {
  let sections = []
  let current = ref(None)
  for child of Array.asIterable(ReactElements.flattenChildren(children)) {
    if isPart(child, labelText) {
      let section = {
        key: keyOr(child, sections->Array.length),
        title: labelProps(child).children,
        items: [],
      }
      sections->Array.push(section)
      current := Some(section)
    } else if isPart(child, divider) {
      current := None
    } else {
      let section = switch current.contents {
      | Some(section) => section
      | None =>
        let section = {
          key: keyOr(child, sections->Array.length),
          items: [],
        }
        sections->Array.push(section)
        current := Some(section)
        section
      }
      section.items->Array.push(child)
    }
  }
  sections->Array.filter(section => section.items->Array.length > 0)
}

type outerProps = {
  ...MenuTypes.outerProps,
  sections: array<section>,
  item: React.component<InlineMenuTypes.itemProps>,
}

module MenuOuter = {
  @react.componentWithProps
  let make = ({sections, item, ?style, ?showCancel, ?popover, ?onCloseAutoFocus}: outerProps) =>
    <Menu.OuterView ?style ?showCancel ?popover ?onCloseAutoFocus>
      {sections
      ->Array.mapWithIndex((section, index) =>
        <React.Fragment key=section.key>
          {index > 0 ? <Menu.DividerView /> : ReactElements.falseNode}
          {switch section.title {
          | Some(title) if title !== "" =>
            <Menu.LabelTextView>{React.string(title)}</Menu.LabelTextView>
          | _ => ReactElements.undefined
          }}
          <Menu.GroupView>
            {section.items
            ->Array.map(child =>
              if isPart(child, item) {
                React.jsxKeyed(
                  Menu.ItemView.make,
                  menuItemProps(child)->ObjectSpread.copyUpdate(() => dict{}),
                  ~key=?{elementKey(child)->Nullable.toOption},
                  (),
                )
              } else {
                child
              }
            )
            ->React.array}
          </Menu.GroupView>
        </React.Fragment>
      )
      ->React.array}
    </Menu.OuterView>
}
