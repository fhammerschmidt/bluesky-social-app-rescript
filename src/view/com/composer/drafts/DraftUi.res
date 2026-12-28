module Ui = RescriptUi
module Style = NativeStyle
module V = JsValue
module D = DraftTypes
module Lingui = Bindings.Lingui

@get external themeName: Ui.theme => [#light | #dark | #dim] = "name"
@get external contrast0: Ui.palette => string = "contrast_0"
@get external yellow: Ui.palette => string = "yellow"
@get external shadowSm: Ui.themeAtoms => Ui.colorAtom = "shadow_sm"
@get external borderContrastMedium: Ui.themeAtoms => Ui.colorAtom = "border_contrast_medium"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@get external textContrastLow: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"
@get external paddingTop: Style.t => float = "paddingTop"
@get external paddingLeft: Style.t => float = "paddingLeft"
@get external paddingRight: Style.t => float = "paddingRight"
@module("#/alf") @scope("atoms") external px0: Style.t = "px_0"
@module("#/alf") @scope("atoms") external ptMd: Style.t = "pt_md"
@module("#/alf") @scope("atoms") external ptSm: Style.t = "pt_sm"
@module("#/alf") @scope("atoms") external py0: Style.t = "py_0"
@module("#/alf") @scope("atoms") external pyXl: Style.t = "py_xl"
@module("#/alf") @scope("atoms") external py2xl: Style.t = "py_2xl"
@module("#/alf") @scope("atoms") external borderTransparent: Style.t = "border_transparent"
@module("#/alf") @scope("atoms") external mxXs: Style.t = "mx_xs"
@module("#/alf") @scope("atoms") external pLg: Style.t = "p_lg"
@module("#/alf") @scope("atoms") external plLg: Style.t = "pl_lg"
@module("#/alf") @scope("atoms") external prMd: Style.t = "pr_md"
@module("#/alf") @scope("atoms") external pointerEventsNone: Style.t = "pointer_events_none"
@module("#/alf") @scope("atoms") external pointer: Style.t = "pointer"
@module("#/alf") @scope("atoms") external flexWrap: Style.t = "flex_wrap"
@module("#/alf") @scope("atoms") external p2xs: Style.t = "p_2xs"
@module("#/alf") external webNode: React.element => option<React.element> = "web"
@module("#/alf") external webIndices: array<int> => option<array<int>> = "web"
@module("#/env") external isWeb: bool = "IS_WEB"

type breakpoints = {gtPhone: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@module("#/lib/once") external useCallOnce: unit => (unit => unit) => unit = "useCallOnce"

type choice<'a> = {light: 'a, dark: 'a, dim: 'a}
@module("#/alf") external select: ([#light | #dark | #dim], choice<'a>) => 'a = "select"

@module("#/components/Prompt")
external usePromptControl: unit => BadgeUi.dialogControl = "usePromptControl"

module Button = {
  type props = {
    label: string,
    variant?: [#ghost],
    color?: [#primary | #secondary],
    shape?: [#default],
    size?: [#small],
    style?: Style.t,
    disabled?: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {style?: Style.t, maxFontSizeMultiplier?: float, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module Prompt = {
  module Outer = {
    type props = {control: BadgeUi.dialogControl, onClose?: unit => unit, children: React.element}
    @module("#/components/Prompt") external make: React.component<props> = "Outer"
  }

  type children = {children: React.element}

  module Content = {
    @module("#/components/Prompt") external make: React.component<children> = "Content"
  }

  module Title = {
    type props = {style?: NativeStyle.t, children: React.element}
    @module("#/components/Prompt") external make: React.component<props> = "TitleText"
  }

  module Description = {
    @module("#/components/Prompt") external make: React.component<children> = "DescriptionText"
  }

  module Actions = {
    @module("#/components/Prompt") external make: React.component<children> = "Actions"
  }

  module Action = {
    type props = {
      cta: string,
      onPress: unit => unit,
      color?: [#primary | #secondary | #negative | #negative_subtle],
      icon?: TEMPLATE.icon,
      disabled?: bool,
      shouldCloseOnPress?: bool,
    }

    @module("#/components/Prompt") external make: React.component<props> = "Action"
  }

  module Cancel = {
    type props = {cta?: string}
    @module("#/components/Prompt") external make: React.component<props> = "Cancel"
  }

  module BasicAsync = {
    type props = {
      control: BadgeUi.dialogControl,
      title: string,
      description?: string,
      onConfirm: unit => promise<unit>,
      confirmButtonCta?: string,
      confirmButtonColor?: [#negative],
      showCancel?: bool,
    }

    @module("#/components/Prompt") external make: React.component<props> = "Basic"
  }

  module Basic = {
    type props = {
      control: BadgeUi.dialogControl,
      title: string,
      description: string,
      onConfirm: unit => unit,
      confirmButtonCta?: string,
      showCancel?: bool,
      confirmButtonColor?: [#negative],
      cancelButtonCta?: string,
    }

    @module("#/components/Prompt") external make: React.component<props> = "Basic"
  }
}

module DialogOuter = {
  type props = {
    control: BadgeUi.dialogControl,
    onOpen: unit => unit,
    nativeOptions: {"fullHeight": bool},
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Header = {
  type props = {renderLeft: unit => React.element, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Header"
}

module HeaderText = {
  type props = {children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "HeaderText"
}

module FlatList = {
  type itemProps = {item: D.summary}

  type props = {
    data: array<D.summary>,
    renderItem: itemProps => React.element,
    keyExtractor: D.summary => string,
    @as("ListHeaderComponent") listHeaderComponent: option<React.element>,
    stickyHeaderIndices: option<array<int>>,
    @as("ListEmptyComponent") listEmptyComponent: React.element,
    @as("ListFooterComponent") listFooterComponent: React.element,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    style: Style.t,
    webInnerContentContainerStyle: Style.t,
    contentContainerStyle: Style.t,
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

module EmptyState = {
  type button = {
    testID: string,
    label: string,
    text: string,
    onPress: unit => unit,
    color: [#primary],
    size: [#small],
  }

  type props = {
    testID?: string,
    icon: TEMPLATE.icon,
    message: string,
    button?: button,
    style: Style.t,
  }

  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module Loader = {
  type props = {size: [#lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module ListFooter = {
  type props = {
    isFetchingNextPage: bool,
    hasNextPage: bool,
    error: option<string>,
    onRetry: unit => promise<unknown>,
    style: Style.t,
  }

  @module("#/components/Lists") external make: React.component<props> = "ListFooter"
}

module Admonition = {
  module Outer = {
    type props = {@as("type") kind: [#error], children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Outer"
  }

  module Row = {
    type props = {style: Style.t, children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Row"
  }

  @module("#/components/Admonition") external icon: React.component<dict<unknown>> = "Icon"

  module Content = {
    type props = {children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Content"
  }

  module Text = {
    @module("#/components/Admonition") external make: React.component<Content.props> = "Text"
  }

  module Button = {
    type props = {
      testID: string,
      label: string,
      color: [#secondary],
      disabled: bool,
      onPress: unit => unit,
      children: React.element,
    }

    @module("#/components/Admonition") external make: React.component<props> = "Button"
  }
}

@module("react") external useMemo7: (unit => 'a, ('b, 'c, 'd, 'e, 'f, 'g, 'h)) => 'a = "useMemo"
@module("react") external useMemo8: (unit => 'a, ('b, 'c, 'd, 'e, 'f, 'g, 'h, 'i)) => 'a = "useMemo"

module View = NativeView

module Pressable = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    style: Ui.interaction => Style.t,
    children: React.element,
  }

  @module("#/components/Pressable") external make: React.component<props> = "Pressable"
}

module MenuButton = {
  type props = {
    label: string,
    hitSlop: float,
    onPress: Ui.gestureEvent => unit,
    style: Style.t,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RichText = {
  type props = {
    style: Style.t,
    numberOfLines: float,
    value: string,
    enableTags: bool,
    disableMentionFacetValidation: bool,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

@get external contrastMedium: Ui.themeAtoms => Ui.colorAtom = "border_contrast_medium"
type thumbnail = {uri: string}
type thumbnailOptions = {time: float, quality: float}

@module("expo-video-thumbnails")
external getThumbnailAsync: (string, thumbnailOptions) => promise<thumbnail> = "getThumbnailAsync"

module Media = {
  module ImageItem = {
    type props = {thumbnail: string, alt: string, maxWidth: float}
    @module("#/components/MediaPreview") external make: React.component<props> = "ImageItem"
  }

  module GifItem = {
    type props = {thumbnail: string, alt: string}
    @module("#/components/MediaPreview") external make: React.component<props> = "GifItem"
  }

  module VideoItem = {
    type props = {thumbnail: option<string>, alt: string}
    @module("#/components/MediaPreview") external make: React.component<props> = "VideoItem"
  }
}

@module("#/lib/deviceName") external fallbackIos: string = "FALLBACK_IOS"
@module("#/lib/deviceName") external fallbackAndroid: string = "FALLBACK_ANDROID"
@module("#/lib/deviceName") external fallbackWeb: string = "FALLBACK_WEB"

@val @scope("String")
external optionalStringMacroTemplate: taggedTemplate<option<string>, string> = "raw"
