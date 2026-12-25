module Style = Bindings.NativeStyle
@get @return(nullable) external accountService: BadgeUi.account => option<string> = "service"
@get @return(nullable) external accountHandle: BadgeUi.account => option<string> = "handle"
type serviceInfo = {availableUserDomains: array<string>}

type serviceQuery = {
  data: Nullable.t<serviceInfo>,
  error: unknown,
  refetch: unit => promise<unknown>,
}

@module("#/state/queries/service")
external useServiceQuery: string => serviceQuery = "useServiceQuery"

@module("#/state/queries/useCurrentAccountProfile")
external useCurrentAccountProfile: unit => option<Bindings.ProfileModeration.view> =
  "useCurrentAccountProfile"

type mutationOptions = {onSuccess: string => unit}
type updateInput = {handle: string}

type mutation = {
  mutate: updateInput => unit,
  isPending: bool,
  error: Bindings.JsPromise.reason,
  isSuccess: bool,
}

@module("#/state/queries/handle")
external useUpdateHandleMutation: mutationOptions => mutation = "useUpdateHandleMutation"

@module("#/state/queries/handle")
external useFetchDid: unit => string => promise<string> = "useFetchDid"

@module("#/state/queries/profile") external profileKey: string => array<string> = "RQKEY"

@module("#/lib/constants") @scope(("urls", "website", "blog"))
external verificationAnnouncement: string = "initialVerificationAnnouncement"

@module("#/lib/constants") external hitSlop10: Style.t = "HITSLOP_10"

module Header = {
  type props = {renderLeft: unit => React.element, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Header"
}

module HeaderText = {
  type props = {children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "HeaderText"
}

module ScrollableInner = {
  type props = {
    label: string,
    header: React.element,
    contentContainerStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module ErrorScreen = {
  type props = {
    title: string,
    message: string,
    details: string,
    onPressTryAgain: unit => promise<unknown>,
  }

  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#small | #large],
    color: [#primary | #secondary],
    variant: [#solid | #outline | #ghost],
    style?: Style.t,
    disabled?: bool,
    accessibilityHint?: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {style?: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, position?: [#left | #right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module Input = {
  type props = {
    editable: bool,
    value: string,
    onChangeText: string => unit,
    label: string,
    placeholder: string,
    autoCapitalize: [#none],
    autoCorrect: bool,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module Admonition = {
  type props = {@as("type") kind: [#error | #info], style?: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module InlineLinkText = {
  type props = {label: string, to: string, style?: Style.t, disableMismatchWarning?: bool}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module Segmented = {
  module Root = {
    type props = {
      label: string,
      @as("type") kind: [#tabs],
      value: [#dns | #file],
      onChange: [#dns | #file] => unit,
      children: React.element,
    }

    @module("#/components/forms/SegmentedControl") external make: React.component<props> = "Root"
  }

  module Item = {
    type props = {value: [#dns | #file], label: string, children: React.element}
    @module("#/components/forms/SegmentedControl") external make: React.component<props> = "Item"
  }

  module ItemText = {
    type props = {children: React.element}

    @module("#/components/forms/SegmentedControl")
    external make: React.component<props> = "ItemText"
  }
}

module CopyButton = {
  type props = {
    color: [#secondary],
    value: string,
    label: string,
    style: Style.t,
    hoverStyle?: Style.t,
    hitSlop?: Style.t,
    size?: [#large],
    shape?: [#rectangular],
    children: React.element,
  }

  @module("#/screens/Settings/components/CopyButton")
  external make: React.component<props> = "CopyButton"
}

module Check = {
  type props = {fill: string, size: [#xs]}

  @module("#/components/icons/SvgIconCheck")
  external make: React.component<props> = "CheckThick_Stroke2_Corner0_Rounded"
}

module TextPlaceholder = {
  type props = {style: Style.t}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}
