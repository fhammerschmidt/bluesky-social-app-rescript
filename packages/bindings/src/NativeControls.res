module Text = {
  type props = {children?: React.element}
  @module("react-native") external make: React.component<props> = "Text"
}

module ActivityIndicator = {
  type props = {accessibilityLabel: string, accessibilityHint: option<string>, style: NativeStyle.t}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}

module Modal = {
  type props = {
    animationType: [#slide],
    visible: bool,
    onRequestClose: unit => unit,
    transparent: bool,
    statusBarTranslucent: bool,
    navigationBarTranslucent: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Modal"
}

module TouchableOpacity = {
  type props = {
    testID?: string,
    accessible?: bool,
    accessibilityRole?: [#button],
    accessibilityLabel?: string,
    accessibilityHint?: string,
    hitSlop?: NativeEvents.hitSlop,
    onPress: unit => unit,
    style: NativeStyle.t,
    children?: React.element,
  }

  @module("react-native") external make: React.component<props> = "TouchableOpacity"
}

module StyledText = {
  type props = {style: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "Text"
}

// Native ActivityIndicator permits a completely unlabelled default indicator.
module BareActivityIndicator = {
  type props = {style?: NativeStyle.t, size?: [#small | #large], color?: string}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}

module ScrollView = {
  type props = {
    scrollEnabled?: bool,
    onContentSizeChange?: (float, float) => unit,
    showsVerticalScrollIndicator?: bool,
    scrollEventThrottle?: float,
    onScroll?: NativeEvents.scrollEvent => unit,
    style?: NativeStyle.t,
    alwaysBounceHorizontal?: bool,
    alwaysBounceVertical?: bool,
    nestedScrollEnabled?: bool,
    contentContainerStyle?: NativeStyle.t,
    horizontal?: bool,
    bounces?: bool,
    keyboardShouldPersistTaps?: [#always | #handled | #never],
    keyboardDismissMode?: [#none | #"on-drag" | #interactive],
    showsHorizontalScrollIndicator?: bool,
    decelerationRate?: [#fast | #normal],
    snapToInterval?: float,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "ScrollView"
}

module SimpleTouchable = {
  type props = {
    onPress: unit => unit,
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "TouchableOpacity"
}

// Pass native Pressable through an app component's PressableComponent prop.
type pressableComponent
@module("react-native") external pressableComponent: pressableComponent = "Pressable"

module Spinner = {
  type props = {size: [#large], color: string, animating: bool, hidesWhenStopped: bool}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}

module ScaledText = {
  type props = {
    style: NativeStyle.t,
    minimumFontScale: float,
    maxFontSizeMultiplier: float,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Text"
}

module AvatarImage = {
  type source = {uri: string}

  type props = {
    accessibilityIgnoresInvertColors: bool,
    testID: string,
    style: NativeStyle.t,
    resizeMode: [#cover],
    source: source,
    blurRadius: float,
    onLoad: option<unit => unit>,
  }

  @module("react-native") external make: React.component<props> = "Image"
}

module RefreshControl = {
  type props<'result> = {
    refreshing: bool,
    onRefresh: unit => 'result,
    tintColor: string,
    titleColor: string,
  }

  @module("react-native") external make: React.component<props<'result>> = "RefreshControl"
}

module FlatList = {
  type item<'a> = {item: 'a, index: int}

  type props<'a> = {
    testID: option<string>,
    data: array<'a>,
    keyExtractor: 'a => string,
    renderItem: item<'a> => React.element,
    refreshControl: React.element,
    contentContainerStyle: NativeStyle.t,
    removeClippedSubviews: bool,
  }

  @module("react-native") external make: React.component<props<'a>> = "FlatList"
}

module DismissibleModal = {
  type orientation = [
    | #portrait
    | #"portrait-upside-down"
    | #landscape
    | #"landscape-left"
    | #"landscape-right"
  ]

  type props = {
    transparent: bool,
    visible: bool,
    animationType: [#none],
    onRequestClose: unit => unit,
    onDismiss: unit => unit,
    supportedOrientations: array<orientation>,
    statusBarTranslucent: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Modal"
}

module SmallSpinner = {
  type props = {size: [#small], color: string, style: NativeStyle.t}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}

module LabeledText = {
  type props = {
    accessibilityLabel: string,
    accessibilityHint: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Text"
}

module TouchableWithoutFeedback = {
  type props = {
    onPress: unit => unit,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "TouchableWithoutFeedback"
}

module AssetImage = {
  type source
  type props = {source: source, accessibilityIgnoresInvertColors: bool, style: NativeStyle.t}
  @module("react-native") external make: React.component<props> = "Image"
}

module UriImage = {
  type source = {uri: string}
  type props = {source: source, accessibilityIgnoresInvertColors: bool, style: NativeStyle.t}
  @module("react-native") external make: React.component<props> = "Image"
}

module LoadableAssetImage = {
  type props = {
    source: AssetImage.source,
    accessibilityIgnoresInvertColors: bool,
    blurRadius: option<float>,
    onLoad: unit => unit,
    onError: unit => unit,
    style: NativeStyle.t,
  }

  @module("react-native") external make: React.component<props> = "Image"
}

module DefaultSpinner = {
  type props = {}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}

module TextStyleSlot = {
  type props = {style: NativeStyle.t}
  @module("react-native") external make: React.component<props> = "Text"
}

module ListRefreshControl = {
  type props = {
    refreshing: bool,
    onRefresh: option<unit => unit>,
    tintColor: string,
    titleColor: string,
    progressViewOffset: option<float>,
  }

  @module("react-native")
  external make: React.component<props> = "RefreshControl"
}

module SheetModal = {
  type orientation = [#portrait | #"portrait-upside-down" | #"landscape-left" | #"landscape-right"]

  type props = {
    @as("aria-modal") ariaModal: bool,
    accessibilityViewIsModal: bool,
    visible: bool,
    presentationStyle: [#formSheet | #pageSheet],
    supportedOrientations: array<orientation>,
    animationType: [#slide],
    onRequestClose: unit => unit,
    backdropColor: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Modal"
}

module OutsideTouchable = {
  type props = {
    onPress: NativeEvents.gestureResponderEvent => unit,
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "TouchableWithoutFeedback"
}

module GestureTouchable = {
  type props<'result> = {
    onPress: NativeEvents.gestureResponderEvent => 'result,
    accessibilityRole: [#button],
    children: React.element,
  }

  @module("react-native")
  external make: React.component<props<'result>> = "TouchableWithoutFeedback"
}

module AccessibleText = {
  type props = {accessible: bool, style: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "Text"
}

// React Native Web Text supplies a DOM host that can anchor Sift.
module AnchorSpan = {
  type props = {ref?: NativeView.anchorRef, style?: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "Text"
}

module FormSheetModal = {
  type props = {
    visible: bool,
    animationType?: [#slide],
    presentationStyle: [#formSheet],
    supportedOrientations: array<SheetModal.orientation>,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Modal"
}

module MenuAnchorText = {
  type props = {ref: ReactRef.t<NativeView.node>, children: React.element}
  @module("react-native") external make: React.component<props> = "Text"
}

// Native Modal preview with the app's original orientation/fade options.
module OrientedPreview = {
  type props = {
    visible: bool,
    animationType: [#fade],
    supportedOrientations: array<DismissibleModal.orientation>,
    onRequestClose: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Modal"
}

module NumericSpinner = {
  type props = {size: float, color: string}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}
