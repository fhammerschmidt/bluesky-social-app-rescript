let bskyAppHost: string
let bskyHostingEndswith: string
let chatInviteCodeRegex: RegExp.t

let canParseUrl: (Bindings.Url.input, option<Bindings.Url.input>) => bool
let isValidDomain: string => bool
let makeRecordUri: (string, string, string) => RescriptAtproto.AtUri.uriString
let toNiceDomain: string => string
let toShortUrl: string => string
let toShareUrl: string => string
let toBskyAppUrl: string => string
let toNiceHostingUrl: string => string
let isBlueskyHostedUrl: string => bool
let isBskyAppUrl: string => bool
let isRelativeUrl: string => bool
let isBskyRSSUrl: string => bool
let isExternalUrl: string => bool
let isTrustedUrl: string => bool
let isBskyPostUrl: string => bool
let isBskyCustomFeedUrl: string => bool
let isBskyListUrl: string => bool
let isBskyStartUrl: string => bool
let isBskyStarterPackUrl: string => bool
let getChatInviteCodeFromUrl: string => option<string>
let isBskyChatInviteUrl: string => bool
let isBskyDownloadUrl: string => bool
let convertBskyAppUrlIfNeeded: string => string
let listUriToHref: string => string
let feedUriToHref: string => string
let parsePostAtUri: Nullable.t<string> => option<RescriptAtproto.AtUri.uriString>
type postOptions = {handle: Nullable.t<string>}
let postUriToRelativePath: (string, Nullable.t<postOptions>) => option<string>
let linkRequiresWarning: (string, string) => bool
let labelToDomain: string => option<string>
let isPossiblyAUrl: string => bool
let splitApexDomain: (string, Bindings.Tldts.t) => (string, string)
let createBskyAppAbsoluteUrl: string => string
let createProxiedUrl: string => string
let isShortLink: string => bool
let shortLinkToHref: string => string
let getHostnameFromUrl: Bindings.Url.input => Null.t<string>
let getServiceAuthAudFromUrl: Bindings.Url.input => Null.t<string>
let definitelyUrl: string => Null.t<string>
