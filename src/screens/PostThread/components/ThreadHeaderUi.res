@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/lib/appState") external useAppState: unit => string = "useAppState"
@module("#/components/icons/common") @scope("sizes") external xlIconSize: float = "xl"

module InlineMenu = {
  module Root = {
    type props = {children: React.element}
    @module("#/components/InlineMenu") external make: React.component<props> = "Root"
  }

  type triggerProps = {props: dict<unknown>}
  @get external rawTriggerProps: triggerProps => dict<unknown> = "props"
  @get external triggerPress: dict<unknown> => unit => unknown = "onPress"

  module Trigger = {
    type props = {label: string, children: triggerProps => React.element}
    @module("#/components/InlineMenu") external make: React.component<props> = "Trigger"
  }

  module Outer = {
    type props = {children: React.element}
    @module("#/components/InlineMenu") external make: React.component<props> = "Outer"
  }

  module LabelText = {
    type props = {children: string}
    @module("#/components/InlineMenu") external make: React.component<props> = "LabelText"
  }

  module Item = {
    type props = {label: string, onPress: unit => unknown, children: React.element}
    @module("#/components/InlineMenu") external make: React.component<props> = "Item"
  }

  module ItemText = {
    type props = {children: string}
    @module("#/components/InlineMenu") external make: React.component<props> = "ItemText"
  }

  module ItemRadio = {
    type props = {selected: bool}
    @module("#/components/InlineMenu") external make: React.component<props> = "ItemRadio"
  }
}

module HeaderIcon = {
  type props = {icon: TEMPLATE.icon, size: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

type followLog = {message: string}
@module("#/logger") @scope("logger") external logFollowError: (string, followLog) => unit = "error"

module FollowButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    size: [#small],
    color: [#secondary | #secondary_inverted],
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module FollowIcon = {
  type props = {icon: TEMPLATE.icon, size: [#sm]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}
