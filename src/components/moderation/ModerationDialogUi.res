module Style = Bindings.NativeStyle

type size = [#tiny | #small | #medium | #large]
type color = [#primary | #primary_subtle | #secondary]

module Button = {
  type props = {
    testID?: string,
    variant: [#solid],
    color: color,
    size: size,
    label: string,
    onPress: unit => unit,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {style?: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {position?: [#left], icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module Handle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module Close = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}

module ScrollableInner = {
  type props = {
    label: string,
    style?: Style.t,
    contentContainerStyle?: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Input = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    autoFocus: bool,
    numberOfLines: float,
    multiline: bool,
    maxLength: float,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module Admonition = {
  type props = {@as("type") kind: [#info | #error | #tip], style: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module InlineLinkText = {
  type props = {
    label: string,
    to: string,
    onPress?: unit => unit,
    style?: Style.t,
    children?: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

type breakpoints = {gtMobile: bool, gtPhone: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@module("#/alf") @scope("atoms") external myMd: Style.t = "my_md"

@module("#/lib/routes/links")
external makeProfileLink: UseLabelInfo.creator => string = "makeProfileLink"

let sourceName = (label: UseLabelInfo.label, labeler: option<UseLabelInfo.labeler>) =>
  switch labeler {
  | Some(labeler) => Handles.sanitizeHandle(labeler.creator.handle, Some("@"), None)
  | None => label.src
  }

let sourceProfile = (label: UseLabelInfo.label, labeler: option<UseLabelInfo.labeler>) =>
  switch labeler {
  | Some(labeler) => labeler.creator
  | None => {did: label.src, handle: ""}
  }

let currentDid = () => {
  let {?currentAccount} = BadgeUi.useSession()
  currentAccount->Option.flatMap(account =>
    Bindings.JsValue.isTruthy(account) ? Some(account.did) : None
  )
}

@get external expiration: UseLabelInfo.label => option<string> = "exp"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

@module("#/alf") @scope("atoms") external textLeft: Style.t = "text_left"

module RenderButton = {
  type props = {
    label: string,
    accessibilityHint?: string,
    style?: Style.t,
    onPress: RescriptUi.gestureEvent => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
