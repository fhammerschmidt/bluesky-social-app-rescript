type props = {children: React.element, active?: bool, adjacent?: [#leading | #trailing | #both]}
let \"Panel": React.component<props>
let make: React.component<props>

module Icon: {
  type props = {icon: TEMPLATE.icon}
  let make: React.component<props>
}

let \"PanelIcon": React.component<Icon.props>

module Text: {
  type props = {children: React.element, icon?: TEMPLATE.icon}
  let make: React.component<props>
}

let \"PanelText": React.component<Text.props>

module Group: {
  type props = {children: React.element}
  let make: React.component<props>
}

let \"PanelGroup": React.component<Group.props>
