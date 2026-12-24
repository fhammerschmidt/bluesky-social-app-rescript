module Style = Bindings.NativeStyle

type childrenProps = {children: React.element}
type emptyProps = {key?: string}

module Screen = {
  type props = {testID?: string, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Screen"
}

module HeaderOuter = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<childrenProps> = "Outer"
}

module BackButton = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<emptyProps> = "BackButton"
}

module HeaderContent = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<childrenProps> = "Content"
}

module TitleText = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<childrenProps> = "TitleText"
}

module HeaderSlot = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<emptyProps> = "Slot"
}

module Content = {
  @module("#/components/Layout") external make: React.component<childrenProps> = "Content"
}

module Select = {
  type item = {label: string, value: string}

  module Root = {
    type props = {value: string, onValueChange: string => unit, children: React.element}
    @module("#/components/Select") external make: React.component<props> = "Root"
  }

  module Trigger = {
    type props = {label: string, children: React.element}
    @module("#/components/Select") external make: React.component<props> = "Trigger"
  }

  module ValueText = {
    @module("#/components/Select") external make: React.component<emptyProps> = "ValueText"
  }

  module Icon = {
    @module("#/components/Select") external make: React.component<emptyProps> = "Icon"
  }

  module Content = {
    type props = {label: string, renderItem: item => React.element, items: array<item>}
    @module("#/components/Select") external make: React.component<props> = "Content"
  }

  module Item = {
    type props = {value: string, label: string, children: React.element}
    @module("#/components/Select") external make: React.component<props> = "Item"
  }

  module ItemIndicator = {
    @module("#/components/Select") external make: React.component<emptyProps> = "ItemIndicator"
  }

  module ItemText = {
    @module("#/components/Select") external make: React.component<childrenProps> = "ItemText"
  }
}

module Toggle = {
  module Group = {
    type props = {
      label: string,
      @as("type") kind?: [#checkbox | #radio],
      values: array<string>,
      onChange: array<string> => unit,
      children: React.element,
    }

    @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
  }

  type itemState = {selected: bool}

  module GroupItem = {
    type props = {name: string, label: string, children: itemState => React.element}
    @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
  }

  module Item = {
    type props = {
      name: string,
      label: string,
      @as("type") kind?: [#checkbox],
      value: bool,
      onChange: bool => unit,
      style?: Style.t,
      disabled?: bool,
      testID?: string,
      children: React.element,
    }

    @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
  }

  module PanelGroup = {
    @module("#/components/forms/Toggle")
    external make: React.component<childrenProps> = "PanelGroup"
  }

  module Panel = {
    type props = {active?: bool, adjacent: [#leading | #trailing | #both], children: React.element}
    @module("#/components/forms/Toggle") external make: React.component<props> = "Panel"
  }

  module Checkbox = {
    @module("#/components/forms/Toggle") external make: React.component<emptyProps> = "Checkbox"
  }

  module PanelText = {
    @module("#/components/forms/Toggle") external make: React.component<childrenProps> = "PanelText"
  }

  module PanelIcon = {
    type props = {icon: TEMPLATE.icon}
    @module("#/components/forms/Toggle") external make: React.component<props> = "PanelIcon"
  }

  module LabelText = LanguagePickerUi.ToggleLabel

  module Platform = {
    @module("#/components/forms/Toggle") external make: React.component<emptyProps> = "Platform"
  }
}

module Button = {
  type props = {label: string, onPress: unit => unit, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Info = {
  type props = {@as("type") kind: [#info], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Segmented = {
  module Root = {
    type props<'value> = {
      @as("type") kind: [#radio],
      label: string,
      value: 'value,
      onChange: 'value => unit,
      children: React.element,
    }

    @module("#/components/forms/SegmentedControl")
    external make: React.component<props<'value>> = "Root"
  }

  module Item = {
    type props<'value> = {label: string, value: 'value, children: React.element}

    @module("#/components/forms/SegmentedControl")
    external make: React.component<props<'value>> = "Item"
  }

  module ItemText = {
    @module("#/components/forms/SegmentedControl")
    external make: React.component<childrenProps> = "ItemText"
  }
}
