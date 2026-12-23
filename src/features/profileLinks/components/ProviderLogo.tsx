import {createElement} from 'react'

import {type Props as SVGIconProps} from '#/components/icons/common'
import {BackerKit} from '#/components/icons/community/SvgIconCommunityBackerKit'
import {BigCartel} from '#/components/icons/community/SvgIconCommunityBigCartel'
import {Boosty} from '#/components/icons/community/SvgIconCommunityBoosty'
import {Booth} from '#/components/icons/community/SvgIconCommunityBooth'
import {BuyMeACoffee} from '#/components/icons/community/SvgIconCommunityBuyMeACoffee'
import {CashApp} from '#/components/icons/community/SvgIconCommunityCashApp'
import {Chuffed} from '#/components/icons/community/SvgIconCommunityChuffed'
import {Crowdfundr} from '#/components/icons/community/SvgIconCommunityCrowdfundr'
import {Donorbox} from '#/components/icons/community/SvgIconCommunityDonorbox'
import {Etsy} from '#/components/icons/community/SvgIconCommunityEtsy'
import {Fourthwall} from '#/components/icons/community/SvgIconCommunityFourthwall'
import {Github} from '#/components/icons/community/SvgIconCommunityGithub'
import {Givebutter} from '#/components/icons/community/SvgIconCommunityGivebutter'
import {GiveSendGo} from '#/components/icons/community/SvgIconCommunityGiveSendGo'
import {GoFundMe} from '#/components/icons/community/SvgIconCommunityGoFundMe'
import {Gumroad} from '#/components/icons/community/SvgIconCommunityGumroad'
import {Indiegogo} from '#/components/icons/community/SvgIconCommunityIndiegogo'
import {Inprint} from '#/components/icons/community/SvgIconCommunityInprint'
import {ItchIo} from '#/components/icons/community/SvgIconCommunityItchIo'
import {JustGiving} from '#/components/icons/community/SvgIconCommunityJustGiving'
import {Kickstarter} from '#/components/icons/community/SvgIconCommunityKickstarter'
import {KoFi} from '#/components/icons/community/SvgIconCommunityKoFi'
import {Liberapay} from '#/components/icons/community/SvgIconCommunityLiberapay'
import {OpenCollective} from '#/components/icons/community/SvgIconCommunityOpenCollective'
import {Patreon} from '#/components/icons/community/SvgIconCommunityPatreon'
import {PayPal} from '#/components/icons/community/SvgIconCommunityPayPal'
import {PixivFanbox} from '#/components/icons/community/SvgIconCommunityPixivFanbox'
import {Redbubble} from '#/components/icons/community/SvgIconCommunityRedbubble'
import {Skeb} from '#/components/icons/community/SvgIconCommunitySkeb'
import {Stripe} from '#/components/icons/community/SvgIconCommunityStripe'
import {Substack} from '#/components/icons/community/SvgIconCommunitySubstack'
import {Throne} from '#/components/icons/community/SvgIconCommunityThrone'
import {Venmo} from '#/components/icons/community/SvgIconCommunityVenmo'
import {Vgen} from '#/components/icons/community/SvgIconCommunityVgen'
import {Zeffy} from '#/components/icons/community/SvgIconCommunityZeffy'
import {Globe_Stroke2_Corner0_Rounded as GlobeIcon} from '#/components/icons/SvgIconGlobe'
import {
  type SupportProvider,
  type SupportProviderLogoName,
} from '../profileLinkProviders'

const SUPPORT_PROVIDER_LOGOS: Record<SupportProviderLogoName, typeof KoFi> = {
  BackerKit,
  BigCartel,
  Boosty,
  Booth,
  BuyMeACoffee,
  CashApp,
  Chuffed,
  Crowdfundr,
  Donorbox,
  Etsy,
  Fourthwall,
  Github,
  Givebutter,
  GiveSendGo,
  GoFundMe,
  Gumroad,
  Indiegogo,
  Inprint,
  ItchIo,
  JustGiving,
  Kickstarter,
  KoFi,
  Liberapay,
  OpenCollective,
  Patreon,
  PayPal,
  PixivFanbox,
  Redbubble,
  Skeb,
  Stripe,
  Substack,
  Throne,
  Venmo,
  Vgen,
  Zeffy,
}

/**
 * The icon component for a link: the provider's logo for a support link, or
 * a globe for any other site. For slots that take a component, like
 * `ButtonIcon`.
 */
export function linkIcon(provider: SupportProvider | undefined) {
  return provider ? SUPPORT_PROVIDER_LOGOS[provider.logo] : GlobeIcon
}

export function ProviderLogo({
  provider,
  ...props
}: SVGIconProps & {provider: SupportProvider | undefined}) {
  // createElement so the lookup isn't read as defining a component in render
  return createElement(linkIcon(provider), props)
}
