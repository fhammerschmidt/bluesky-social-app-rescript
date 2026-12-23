module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module V = Bindings.JsValue
@module("#/lib/constants") external maxAltTextValue: float = "MAX_ALT_TEXT"
let \"MAX_ALT_TEXT" = maxAltTextValue
@module("#/lib/constants") external hitslop10: Ui.hitSlop = "HITSLOP_10"
@module("react") external useStringState: string => (string, string => unit) = "useState"
@module("#/lib/strings/helpers") external enforceLen: (string, float, bool) => string = "enforceLen"
@get external rawOpen: BadgeUi.dialogControl => unit => unit = "open"
@get external white: Ui.palette => string = "white"
@get external negative500: Ui.palette => string = "negative_500"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@module("#/alf") @scope("atoms") external py2xs: Style.t = "py_2xs"
@module("#/alf") @scope("atoms") external plXs: Style.t = "pl_xs"
@module("#/alf") @scope("atoms") external text2xl: Style.t = "text_2xl"
@module("#/alf") @scope("atoms") external flexColReverse: Style.t = "flex_col_reverse"
@send external number: (Lingui.i18n, float) => string = "number"
@val @scope("Math") external max: (float, float) => float = "max"
@module("#/components/Dialog") external dialogHandle: React.component<dict<unknown>> = "Handle"
@module("#/components/Dialog") external dialogClose: React.component<dict<unknown>> = "Close"

module ScrollableInner = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Outer = {
  type options = {fullHeight: bool, sourceViewTag?: float}

  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: options,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module ImageOuter = {
  type options = {fullHeight: bool, sourceViewTag: option<float>}

  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: options,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module LabelText = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "LabelText"
}

module Root = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

type nativeEvent
type keyEvent = {nativeEvent: nativeEvent}
@get external key: nativeEvent => string = "key"
@get external ctrlKey: nativeEvent => unknown = "ctrlKey"
@get external metaKey: nativeEvent => unknown = "metaKey"
@val @scope("Reflect") external has: (nativeEvent, string) => bool = "has"
@send external preventDefault: keyEvent => unit = "preventDefault"
@send external stopPropagation: keyEvent => unit = "stopPropagation"

let handleAltKey = (e, control, escapeCloses) => {
  let {nativeEvent} = e
  if AddMembersFlowUi.isWeb && Ime.isIMEComposing(V.toUnknown(nativeEvent)) {
    ()
  } else if escapeCloses && nativeEvent->key == "Escape" {
    control->BadgeUi.close
  } else if (
    AddMembersFlowUi.isWeb &&
    nativeEvent->key == "Enter" &&
    ((has(nativeEvent, "ctrlKey") && V.isTruthy(nativeEvent->ctrlKey)) ||
      (has(nativeEvent, "metaKey") && V.isTruthy(nativeEvent->metaKey)))
  ) {
    e->preventDefault
    e->stopPropagation
    control->BadgeUi.close
  }
}

module Input = {
  type props = {
    label: string,
    placeholder?: string,
    onChangeText: string => unit,
    value: string,
    multiline: bool,
    autoFocus: bool,
    scrollEnabled: bool,
    onKeyPress: keyEvent => unit,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module SaveButton = {
  type props = {
    label: string,
    disabled?: bool,
    size: [#large],
    color: [#primary],
    variant: [#solid],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Admonition = {
  type props = {@as("type") kind: [#info], style: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Touchable = {
  type props = {
    testID: string,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    hitSlop: Ui.hitSlop,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "TouchableOpacity"
}

module GifEmbed = {
  type props = {
    thumb: option<string>,
    altText: string,
    isPreferredAltText: bool,
    params: EmbedPlayer.params,
    hideAlt: bool,
    minMobileAspectRatio: float,
  }

  @module("#/components/Post/Embed/ExternalEmbed/Gif")
  external make: React.component<props> = "GifEmbed"
}

module Image = {
  type source = {uri: string}

  type props = {
    style: Style.t,
    source: source,
    contentFit: [#contain],
    accessible: bool,
    accessibilityIgnoresInvertColors: bool,
    enableLiveTextInteraction: bool,
    autoplay: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

let truncationWarning = (t: Ui.theme, i18n) =>
  <Bindings.NativeView style={Style.Array([InitiateChatFlowUi.pbSm, Ui.flexRow, Ui.gapXs])}>
    {React.jsx(
      SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
      dict{"fill": V.toUnknown(t.palette->negative500)},
    )}
    <Ui.Text
      style={Style.Array([
        DmProfilePickerUi.italic,
        Ui.leadingSnug,
        Style.Object(t.atoms.text_contrast_medium),
      ])}
    >
      {Lingui.trans(
        Lingui.msg({
          message: `Alt text will be truncated. ${InviteLinkUi.pluralOtherText(
              \"MAX_ALT_TEXT",
              {other: `Limit: ${i18n->number(\"MAX_ALT_TEXT")} characters.`},
            )}`,
        }),
      )}
    </Ui.Text>
  </Bindings.NativeView>

module AccessibleText = {
  type props = {style: Style.t, accessible: bool, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
