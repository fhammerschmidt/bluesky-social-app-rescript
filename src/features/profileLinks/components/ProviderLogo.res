let supportProviderLogos: dict<TEMPLATE.icon> = dict{
  "BackerKit": SvgIconCommunityBackerKit.\"BackerKit",
  "BigCartel": SvgIconCommunityBigCartel.\"BigCartel",
  "Boosty": SvgIconCommunityBoosty.\"Boosty",
  "Booth": SvgIconCommunityBooth.\"Booth",
  "BuyMeACoffee": SvgIconCommunityBuyMeACoffee.\"BuyMeACoffee",
  "CashApp": SvgIconCommunityCashApp.\"CashApp",
  "Chuffed": SvgIconCommunityChuffed.\"Chuffed",
  "Crowdfundr": SvgIconCommunityCrowdfundr.\"Crowdfundr",
  "Donorbox": SvgIconCommunityDonorbox.\"Donorbox",
  "Etsy": SvgIconCommunityEtsy.\"Etsy",
  "Fourthwall": SvgIconCommunityFourthwall.\"Fourthwall",
  "Github": SvgIconCommunityGithub.\"Github",
  "Givebutter": SvgIconCommunityGivebutter.\"Givebutter",
  "GiveSendGo": SvgIconCommunityGiveSendGo.\"GiveSendGo",
  "GoFundMe": SvgIconCommunityGoFundMe.\"GoFundMe",
  "Gumroad": SvgIconCommunityGumroad.\"Gumroad",
  "Indiegogo": SvgIconCommunityIndiegogo.\"Indiegogo",
  "Inprint": SvgIconCommunityInprint.\"Inprint",
  "ItchIo": SvgIconCommunityItchIo.\"ItchIo",
  "JustGiving": SvgIconCommunityJustGiving.\"JustGiving",
  "Kickstarter": SvgIconCommunityKickstarter.\"Kickstarter",
  "KoFi": SvgIconCommunityKoFi.\"KoFi",
  "Liberapay": SvgIconCommunityLiberapay.\"Liberapay",
  "OpenCollective": SvgIconCommunityOpenCollective.\"OpenCollective",
  "Patreon": SvgIconCommunityPatreon.\"Patreon",
  "PayPal": SvgIconCommunityPayPal.\"PayPal",
  "PixivFanbox": SvgIconCommunityPixivFanbox.\"PixivFanbox",
  "Redbubble": SvgIconCommunityRedbubble.\"Redbubble",
  "Skeb": SvgIconCommunitySkeb.\"Skeb",
  "Stripe": SvgIconCommunityStripe.\"Stripe",
  "Substack": SvgIconCommunitySubstack.\"Substack",
  "Throne": SvgIconCommunityThrone.\"Throne",
  "Venmo": SvgIconCommunityVenmo.\"Venmo",
  "Vgen": SvgIconCommunityVgen.\"Vgen",
  "Zeffy": SvgIconCommunityZeffy.\"Zeffy",
}

@get_index external logoAt: (dict<TEMPLATE.icon>, string) => TEMPLATE.icon = ""

let linkIcon = provider =>
  switch provider {
  | Nullable.Value(provider) if Bindings.JsValue.isTruthy(provider) =>
    logoAt(supportProviderLogos, provider.ProfileLinkProviders.logo :> string)
  | _ => SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded"
  }

@get
external provider: dict<unknown> => Nullable.t<ProfileLinkProviders.supportProvider> = "provider"

// Preserve the open icon props and actual React.createElement call for this
// dynamic component lookup, rather than rebuilding the props for each icon.
let make = React.component((props: dict<unknown>) => {
  let provider = provider(props)
  let rest = dict{...props}
  rest->Dict.delete("provider")
  Bindings.ReactElements.createElement(linkIcon(provider), rest)
})

let \"ProviderLogo" = make
