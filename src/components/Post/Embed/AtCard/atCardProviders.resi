type provider = {
  name: string,
  matches: option<string> => bool,
  @as("Icon") icon: TEMPLATE.icon,
  @as("CtaIcon") ctaIcon: TEMPLATE.icon,
  backgroundColor: string,
  hoverColor: string,
}

let getAtCardProvider: string => option<provider>
