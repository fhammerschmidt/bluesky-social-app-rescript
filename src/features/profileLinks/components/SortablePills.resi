type item = {key: string, label: string, node: React.element, ghost: React.element}

type props = {
  items: array<item>,
  onReorder: array<string> => unit,
  onDragStateChange?: bool => unit,
  trailing?: React.element,
}

let make: React.component<props>
let \"SortablePills": React.component<props>
