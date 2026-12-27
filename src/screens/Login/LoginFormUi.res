module Style = NativeStyle

type loginInput = {
  service: string,
  identifier: string,
  password: string,
  authFactorToken: string,
}

type sessionApi = {login: (loginInput, [#LoginForm]) => promise<unit>}
@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"

@module("#/state/preferences/used-starter-packs")
external useSetHasCheckedForStarterPack: unit => bool => unit = "useSetHasCheckedForStarterPack"

@module("#/lib/constants") external defaultService: string = "DEFAULT_SERVICE"
@module("#/logger") @scope("logger") external debug: (string, {error: string}) => unit = "debug"
@module("#/logger") @scope("logger") external warn: (string, {error: string}) => unit = "warn"

module UsernameInput = {
  type props = {
    testID: string,
    inputRef: NativeTextInput.inputRef,
    label: string,
    placeholder: Null.t<string>,
    autoCapitalize: [#none],
    autoFocus: bool,
    autoCorrect: bool,
    autoComplete: [#username],
    returnKeyType: [#next],
    textContentType: [#username],
    value: string,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    onSubmitEditing: unit => unit,
    blurOnSubmit: bool,
    editable: bool,
    accessibilityHint: string,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module PasswordInput = {
  type props = {
    isInvalid: bool,
    testID: string,
    inputRef: NativeTextInput.inputRef,
    label: string,
    placeholder: Null.t<string>,
    autoFocus: bool,
    autoComplete: [#"current-password"],
    returnKeyType: [#done],
    enablesReturnKeyAutomatically: bool,
    value: string,
    onChangeText: string => unit,
    onSubmitEditing: unit => unit,
    blurOnSubmit: bool,
    editable: bool,
    accessibilityHint: string,
    onLayout?: unit => unit,
  }

  @module("#/components/forms/PasswordField")
  external make: React.component<props> = "PasswordField"
}

module Button = {
  type props = {
    label: string,
    accessibilityHint?: string,
    style?: Style.t,
    hoverStyle?: Style.t,
    hitSlop?: NativeEvents.hitSlop,
    color?: [#primary | #secondary | #primary_subtle],
    size?: [#small | #large],
    variant?: [#ghost],
    onPress?: unit => unit,
    testID?: string,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element, style?: Style.t, numberOfLines?: float}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module Admonition = {
  module Outer = {
    type props = {@as("type") kind: [#error], children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Outer"
  }

  type childrenProps = {children: React.element}

  module Row = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Row"
  }

  module Icon = {
    type props = {}
    @module("#/components/Admonition") external make: React.component<props> = "Icon"
  }

  module Content = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Content"
  }

  module Text = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Text"
  }
}
