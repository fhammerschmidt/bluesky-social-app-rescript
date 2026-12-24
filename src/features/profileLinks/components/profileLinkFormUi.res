module Style = Bindings.NativeStyle

type metaTitle = {title?: string}
type metaView = {@as("external") external_: Nullable.t<metaTitle>}
type linkMeta = {error?: string, title?: string, view: Nullable.t<metaView>}
type uploadedIcon = {icon: RescriptAtproto.BlobRef.t, previewUrl: string}

@module("#/lib/link-meta/link-meta")
external getLinkMeta: (string, float) => promise<linkMeta> = "getLinkMeta"

@module("#/features/profileLinks/state")
external useUploadLinkIcon: unit => string => promise<Nullable.t<uploadedIcon>> =
  "useUploadLinkIcon"

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

@module("#/components/Link")
external createStaticClick: (unit => unit) => dict<unknown> = "createStaticClick"

@module("#/components/Link") external inlineLink: React.component<dict<unknown>> = "InlineLinkText"

@obj
external savedLink: (
  ~url: string,
  ~title: string=?,
  ~icon: RescriptAtproto.BlobRef.t=?,
  ~iconUrl: string=?,
  ~uri: string=?,
  unit,
) => ProfileLinkTypes.profileLink = ""

module SaveButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    disabled: bool,
    size: [#large],
    color: [#primary],
    style: Style.t,
    hoverStyle: option<dict<string>>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RemoveButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    size: [#large],
    color: [#negative_subtle],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
