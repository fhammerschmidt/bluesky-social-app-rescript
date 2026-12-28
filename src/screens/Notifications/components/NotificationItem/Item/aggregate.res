module Style = NativeStyle
module Lex = LexiconBindings
module PostView = RescriptAtproto.PostView

type textlessEmbed = Link(string) | Record(Post.recordView)

let getTextlessEmbed = embed => {
  let withMedia = Lex.asType(Post.recordWithMediaSchema, embed)->Nullable.toOption
  let media = switch withMedia {
  | Some(view) => JsValue.toUnknown(view.media)
  | None => embed
  }
  switch Lex.asType(Post.externalSchema, media) {
  | Nullable.Value({external_}) => Some(Link(UrlHelpers.toNiceDomain(external_.uri)))
  | _ =>
    switch Lex.asType(Post.recordSchema, embed) {
    | Nullable.Value(record) => Some(Record(record))
    | _ => withMedia->Option.map(view => Record(view.record))
    }
  }
}

// Preserve the translator-facing `domain` parameter in emitted Lingui input.
@inline(never)
let linkLabel = (translate, domain) => translate(Lingui.msgTag`Link to ${Lingui.Text(domain)}`)

module PostPreviewView = {
  @react.component
  let make = (~post: PostView.t, ~style=?) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let record = Lex.asType(PostPresentationUi.postSchema, PostView.record(post))
    switch record {
    | Nullable.Value(record) if String.trim(record.text) !== "" =>
      <RichText
        value={SdkRichText.valueOfRichText(
          SdkRichText.make({text: record.text, facets: record.facets}),
        )}
        authorHandle={ProfileModeration.handle(PostModeration.author(post))}
        numberOfLines=4.0
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
          style->Option.getOr(Style.Undefined),
        ])}
        interactiveStyle={Style.Object(theme.atoms.text_link)}
      />
    | _ =>
      let embed = PostView.embed(post)
      if Media.getPostThumbnails(embed)->Array.isEmpty {
        switch getTextlessEmbed(embed) {
        | Some(Record(record)) => <NotificationPost.RecordCardView embed=record />
        | Some(Link(domain)) =>
          <NotificationText.Secondary
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.textSm,
              style->Option.getOr(Style.Undefined),
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.string(linkLabel(translate, domain))}
          </NotificationText.Secondary>
        | None => React.null
        }
      } else {
        React.null
      }
    }
  }
}

let \"PostPreview" = PostPreviewView.make

module RenderAllLink = {
  type props = {
    to: string,
    label: string,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module AllLink = {
  @react.component
  let make = (~href, ~label) => {
    let theme = RescriptUi.useTheme()
    <RenderAllLink to=href label style={Style.Array([RescriptUi.selfStart, RescriptUi.gapXs])}>
      {({hovered}) => <>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            RescriptUi.fontMedium,
            Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_500)}),
            hovered ? RescriptUi.underline : Style.False,
          ])}
        >
          {Lingui.trans(Lingui.msgTag`View all`)}
        </RescriptUi.Text>
        {React.jsx(
          SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("xs"),
            "fill": JsValue.toUnknown(theme.palette.primary_500),
          },
        )}
      </>}
    </RenderAllLink>
  }
}

let \"ViewAllLink" = AllLink.make
