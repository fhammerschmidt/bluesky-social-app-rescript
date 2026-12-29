type config = {url?: unknown}
@get external flag: PostUi.features => string = "AtmosphereScreenBlogPostConfig"
@send external getConfig: (PostUi.features, string, config) => config = "getValue"
@get external rawUrl: config => unknown = "url"

module Link = {
  type props = {
    to: string,
    label: string,
    color: [#secondary],
    size: [#large],
    style: NativeStyle.t,
    testID?: string,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Icon = {
  type props = {icon: React.component<dict<unknown>>}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

let useBlogPostUrl = () => {
  let analytics = PostUi.useAnalytics()
  let features = PostUi.features(analytics)
  let url = rawUrl(getConfig(features, flag(features), {}))
  if typeof(url) === #string {
    let url = JsValue.toString(url)
    RegExp.test(/^https:\/\/\S+$/, url) ? Some(url) : None
  } else {
    None
  }
}

@react.component
let make = (~testID=?) => {
  let {translate: l} = Lingui.useLingui()
  switch useBlogPostUrl() {
  | Some(url) =>
    <Link
      to=url
      label={l(Lingui.msgTag`Read the blog post`)}
      color=#secondary
      size=#large
      style={NativeStyle.Array([RescriptUi.justifyCenter])}
      testID=?testID
    >
      <BadgeUi.ButtonText>
        {Lingui.trans(Lingui.msg({message: "Read the blog post"}))}
      </BadgeUi.ButtonText>
      <Icon icon={SvgIconSquare.\"SquareArrowTopRight_Stroke2_Corner0_Rounded"} />
    </Link>
  | None => React.null
  }
}

let \"BlogPostButton" = make
