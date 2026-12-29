type position = [#top | #bottom]
type color = [#default | #primary | #outlined]
type children = {children: React.element}

type outer = {
  children: React.element,
  position?: position,
  color?: color,
  maxWidth?: float,
  modal?: bool,
  visible: bool,
  onVisibleChange: bool => unit,
}

type content = {children: React.element, label: string}
