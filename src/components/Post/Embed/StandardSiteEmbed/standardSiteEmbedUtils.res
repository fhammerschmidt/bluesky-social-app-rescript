module View = StandardSiteEmbedView
module AtUri = RescriptAtproto.AtUri

let isStandardSiteDocumentUri = (ref: View.strongRef) =>
  AtUri.make(ref.uri)->AtUri.collection->String.startsWith("site.standard.document")

let isStandardSitePublicationUri = (ref: View.strongRef) =>
  AtUri.make(ref.uri)->AtUri.collection->String.startsWith("site.standard.publication")

let isStandardSiteUri = (ref: View.strongRef) =>
  AtUri.make(ref.uri)->AtUri.collection->String.startsWith("site.standard.")

let isStandardSiteEmbed = (view: View.t) =>
  view.associatedRefs->Nullable.toOption->Option.map(refs => refs->Array.some(isStandardSiteUri))

let isStandardSitePublicationEmbed = (view: View.t) =>
  view.associatedRefs
  ->Nullable.toOption
  ->Option.map(refs =>
    refs->Array.some(ref => AtUri.make(ref.uri)->AtUri.collection == "site.standard.publication") &&
      refs->Array.every(ref => AtUri.make(ref.uri)->AtUri.collection != "site.standard.document")
  )
