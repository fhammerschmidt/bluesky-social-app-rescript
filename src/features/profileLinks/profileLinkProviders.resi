type logoName = [
  | #BackerKit
  | #BigCartel
  | #Boosty
  | #Booth
  | #BuyMeACoffee
  | #CashApp
  | #Chuffed
  | #Crowdfundr
  | #Donorbox
  | #Etsy
  | #Fourthwall
  | #Givebutter
  | #GiveSendGo
  | #GoFundMe
  | #Github
  | #Gumroad
  | #Indiegogo
  | #Inprint
  | #ItchIo
  | #JustGiving
  | #Kickstarter
  | #KoFi
  | #Liberapay
  | #OpenCollective
  | #Patreon
  | #PayPal
  | #PixivFanbox
  | #Redbubble
  | #Skeb
  | #Stripe
  | #Substack
  | #Throne
  | #Venmo
  | #Vgen
  | #Zeffy
]

type supportProvider = {name: string, logo: logoName, domain: string, pathPrefix?: string}

type validation = {
  url: Null.t<string>,
  provider: option<supportProvider>,
  isEmpty: bool,
  isShortener: bool,
  isInsecure: bool,
}

let supportProviders: array<supportProvider>
let shortenerDomains: array<string>
let normalizeProfileLinkUrl: string => Null.t<string>
let getSupportProvider: string => option<supportProvider>
let isInsecureLink: string => bool
let isShortenerLink: string => bool
let formatLinkUrl: string => string
let getLinkHost: string => string
let validateLinkInput: string => validation
