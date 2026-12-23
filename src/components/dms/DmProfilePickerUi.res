module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
@module("#/alf") @scope("atoms") external pyXl: Style.t = "py_xl"
@module("#/alf") @scope("atoms") external italic: Style.t = "italic"
@module("#/alf") @scope("atoms") external flexGrow: Style.t = "flex_grow"
@module("#/alf") @scope("atoms") external roundedLg: Style.t = "rounded_lg"
@module("#/alf") @scope("atoms") external plSm: Style.t = "pl_sm"
@module("#/alf") @scope("atoms") external pyXs: Style.t = "py_xs"
@module("#/alf") @scope("atoms") external mlLg: Style.t = "ml_lg"
@module("#/alf") @scope("atoms") external mrLg: Style.t = "mr_lg"
@module("#/alf") @scope("atoms") external mlXs: Style.t = "ml_xs"
@module("#/alf") @scope("atoms") external fontNormal: Style.t = "font_normal"
@get external contrast300: Ui.palette => string = "contrast_300"
@get external contrast500: Ui.palette => string = "contrast_500"
@get external themeName: Ui.theme => string = "name"
@get external displayName: Profile.view => Nullable.t<string> = "displayName"

type viewer = {
  blocking: Nullable.t<string>,
  blockingByList: Nullable.t<unknown>,
  blockedBy: Nullable.t<bool>,
}

@get external viewer: Profile.view => Nullable.t<viewer> = "viewer"
type inputTarget
type inputRef = React.ref<Nullable.t<inputTarget>>
type keyEvent = {nativeEvent: {"key": string}}

module Input = {
  type props = {
    ref: inputRef,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    style: Style.t,
    placeholderTextColor: string,
    keyboardAppearance: [#light | #dark],
    returnKeyType: [#search],
    clearButtonMode: [#"while-editing"],
    maxLength: float,
    onKeyPress: keyEvent => unit,
    autoCorrect: bool,
    autoComplete: [#off],
    autoCapitalize: [#none],
    autoFocus: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
  }

  @module("react-native") external make: React.component<props> = "TextInput"
}

@module("react-native") external rawView: React.component<dict<unknown>> = "View"

module AvatarPlaceholder = {
  type props = {size: float}
  @module("#/components/ProfileCard") external make: React.component<props> = "AvatarPlaceholder"
}

module NameAndHandlePlaceholder = {
  @module("#/components/ProfileCard")
  external make: React.component<dict<unknown>> = "NameAndHandlePlaceholder"
}

module NamePlaceholder = {
  @module("#/components/ProfileCard")
  external make: React.component<dict<unknown>> = "NamePlaceholder"
}

module Header = {
  type props = {children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Header"
}

module Avatar = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    size: float,
    disabledPreview: bool,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module Name = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "Name"
}

module Handle = {
  type props = {profile: Profile.view}
  @module("#/components/ProfileCard") external make: React.component<props> = "Handle"
}

module ToggleItem = {
  type state = {disabled: bool, selected: bool}

  type props = {
    disabled: bool,
    name: string,
    label: string,
    style: Style.t,
    children: state => React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Checkbox = {
  @module("#/components/forms/Toggle") external make: React.component<dict<unknown>> = "Checkbox"
}

type scrollView
type scrollEnd = {animated: bool}

@module("react-native-reanimated")
external useAnimatedRef: unit => React.ref<Nullable.t<scrollView>> = "useAnimatedRef"

@send external scrollToEnd: (scrollView, scrollEnd) => unit = "scrollToEnd"
type scrollEvent = {nativeEvent: {"contentOffset": {"x": float}}}
type layoutEvent = {nativeEvent: {"layout": {"width": float}}}

module DraggableScrollView = {
  type props = {
    ref: React.ref<Nullable.t<scrollView>>,
    testID: string,
    horizontal: bool,
    showsHorizontalScrollIndicator: bool,
    onScroll: scrollEvent => unit,
    children: React.element,
  }

  @module("#/view/com/pager/DraggableScrollView")
  external make: React.component<props> = "DraggableScrollView"
}

module AnimatedView = {
  type props = {style: Style.t, onLayout: layoutEvent => unit, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module TabButton = {
  type props = {
    hitSlop: Ui.hitSlop,
    label: string,
    style: Style.t,
    onPress: unit => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@val external requestAnimationFrame: (unit => unit) => float = "requestAnimationFrame"
@val @scope("Math") external round: float => float = "round"

@module("@bsky/sdk/moderation")
external moderateNullable: (Profile.view, Nullable.t<Profile.options>) => Profile.decision =
  "moderateProfile"
