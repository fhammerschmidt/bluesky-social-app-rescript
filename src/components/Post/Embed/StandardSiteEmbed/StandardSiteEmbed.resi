type props = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  onEmbedInteractionCallback?: unit => unit,
  style?: Bindings.NativeStyle.t,
}

let \"StandardSiteEmbed": React.component<props>
let make: React.component<props>
let \"SubscribeButton": React.component<StandardSiteSubscribeButton.props>
let \"PublicationCard": React.component<StandardSitePublicationCard.cardProps>
let \"PublicationFooter": React.component<StandardSitePublicationCard.footerProps>
