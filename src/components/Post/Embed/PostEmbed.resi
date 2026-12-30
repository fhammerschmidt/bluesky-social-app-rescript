type viewContext = PostEmbedTypes.viewContext
type embedProps = PostEmbedTypes.embedProps
type quoteProps = {embed: PostEmbedUi.quote, ...PostEmbedTypes.commonProps, linkDisabled?: bool}

type detachedEmbed = {view: Post.postDetached}
type detachedProps = {embed: detachedEmbed}

type viewContexts = PostEmbedTypes.viewContexts

let \"Embed": React.component<embedProps>
let make: React.component<embedProps>
let \"QuoteEmbed": React.component<quoteProps>
let \"PostDetachedEmbed": React.component<detachedProps>
let \"PostEmbedViewContext": viewContexts
