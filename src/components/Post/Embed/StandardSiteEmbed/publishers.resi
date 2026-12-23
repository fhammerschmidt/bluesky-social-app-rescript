type publisher = {host: string, name: string, @as("Icon") icon: TEMPLATE.icon}
let getStandardSitePublisherHost: StandardSiteEmbedView.t => Null.t<string>
let hostMatches: (string, string) => bool
let matchStandardSiteHostByPublication: StandardSiteEmbedView.t => Null.t<publisher>
let matchStandardSiteHostByUrl: Nullable.t<string> => Null.t<publisher>
