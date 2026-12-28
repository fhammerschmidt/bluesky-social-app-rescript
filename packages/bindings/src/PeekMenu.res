@tag("type")
type preview =
  | @as("image") Image({uri: string, thumbUri: option<string>, aspectRatio: float})
  | @as("video") Video({uri: string, poster?: string, aspectRatio: float})
  | @as("link")
  Link({
      url: string,
      useInAppBrowser?: bool,
      browserToolbarColor?: string,
      browserControlsColor?: string,
    })

module Root = {
  type props = {style?: NativeStyle.t, children: React.element}
  @module("@bsky.app/peek-menu") external make: React.component<props> = "Root"
}

module Trigger = {
  type props = {
    preview?: preview,
    onPreviewPress?: unit => unit,
    borderRadius?: float,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("@bsky.app/peek-menu") external make: React.component<props> = "Trigger"
}

// Explicit undefined slots match the expanded-image caller's native props.
module ImageTrigger = {
  type props = {
    preview: preview,
    borderRadius: option<float>,
    onPreviewPress: option<unit => unit>,
    children: React.element,
  }

  @module("@bsky.app/peek-menu") external make: React.component<props> = "Trigger"
}

module Menu = {
  type props = {children: React.element}
  @module("@bsky.app/peek-menu") external make: React.component<props> = "Menu"
}

module MenuItem = {
  type props = {
    id: string,
    destructive?: bool,
    disabled?: bool,
    onSelect: unit => unit,
    children: React.element,
  }

  @module("@bsky.app/peek-menu") external make: React.component<props> = "MenuItem"
}

module MenuItemIcon = {
  type props<'iconProps> = {icon: React.component<'iconProps>}
  @module("@bsky.app/peek-menu") external make: React.component<props<'iconProps>> = "MenuItemIcon"
}

module MenuItemText = {
  type props = {children: React.element}
  @module("@bsky.app/peek-menu") external make: React.component<props> = "MenuItemText"
}
