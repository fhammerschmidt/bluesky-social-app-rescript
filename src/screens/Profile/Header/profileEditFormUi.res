module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
@module("#/alf") @scope("atoms") external mtXl: Style.t = "mt_xl"
@module("#/alf") @scope("atoms") external mt4xl: Style.t = "mt_4xl"
@module("#/lib/constants") external maxDisplayName: float = "MAX_DISPLAY_NAME"
@module("#/lib/constants") external maxDescription: float = "MAX_DESCRIPTION"

module Header = {
  type props = {
    renderLeft: unit => React.element,
    renderRight: unit => React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Header"
}

module ScrollableInner = {
  type props = {
    label: string,
    scrollEnabled: bool,
    style: Style.t,
    contentContainerStyle: Style.t,
    header: React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module UserBanner = {
  type props = {
    banner: Nullable.t<string>,
    onSelectNewBanner: Null.t<MediaImageTypes.imageMeta> => unit,
  }

  @module("#/view/com/util/UserBanner") external make: React.component<props> = "UserBanner"
}

module EditableUserAvatar = {
  type props = {
    size: float,
    avatar: Nullable.t<string>,
    onSelectNewAvatar: Null.t<MediaImageTypes.imageMeta> => unit,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "EditableUserAvatar"
}

module ErrorMessage = {
  type props = {message: string}

  @module("#/view/com/util/error/ErrorMessage")
  external make: React.component<props> = "ErrorMessage"
}

module FieldRoot = {
  type props = {isInvalid: bool, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Input = {
  type props = {
    value: string,
    onChangeText: string => unit,
    label: string,
    placeholder: string,
    testID: string,
    multiline?: bool,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module Admonition = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module InlineLinkText = {
  type props = {label: string, to: string, children?: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module Button = {
  type props = {
    testID: string,
    label: string,
    size: [#small],
    color: [#primary | #secondary],
    variant: [#ghost | #solid | #outline],
    onPress: unit => unit,
    disabled?: bool,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SaveButton = {
  type props = {
    testID: string,
    label: string,
    size: [#small],
    color: [#primary],
    variant: [#ghost],
    onPress: unit => promise<unit>,
    disabled: bool,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {style: Style.t, emoji?: bool, numberOfLines?: float, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, position?: [#left | #right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"
