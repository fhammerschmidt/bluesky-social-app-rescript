@react.componentWithProps
let make = ({children, label, ?hint, ?role}: ContextMenuTypes.triggerProps) =>
  <Menu.TriggerView label ?hint ?role>
    {child =>
      switch child {
      | MenuTypes.Web({control, state, props}) =>
        children(ContextMenuTypes.Web({control, state, props}))
      | Native(_) => React.null
      }}
  </Menu.TriggerView>

let \"Trigger" = make
