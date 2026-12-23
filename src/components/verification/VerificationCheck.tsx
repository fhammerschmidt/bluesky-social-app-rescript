import {type Props} from '#/components/icons/common'
import {VerifiedCheck} from '#/components/icons/SvgIconVerifiedCheck'
import {VerifierCheck} from '#/components/icons/SvgIconVerifierCheck'

export function VerificationCheck({
  verifier,
  ...rest
}: Props & {
  verifier?: boolean
}) {
  return verifier ? <VerifierCheck {...rest} /> : <VerifiedCheck {...rest} />
}
