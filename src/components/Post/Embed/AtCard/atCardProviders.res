type provider = {
  name: string,
  matches: option<string> => bool,
  @as("Icon") icon: TEMPLATE.icon,
  @as("CtaIcon") ctaIcon: TEMPLATE.icon,
  backgroundColor: string,
  hoverColor: string,
}

let providers = [
  {
    name: "Attie",
    matches: Attie.isAttieUrl,
    icon: SvgIconBrandsAttie.\"Attie_Filled_Corner0_Rounded",
    ctaIcon: SvgIconBrandsAttie.\"Attie_Filled_Corner0_Rounded",
    backgroundColor: "#6338ff",
    hoverColor: "#552fe0",
  },
]

let getAtCardProvider = uri => providers->Array.find(provider => provider.matches(Some(uri)))
