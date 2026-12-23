module Lingui = Bindings.Lingui

type strings = {lang?: string, mutable name: string, description: string}
type globalLabelStrings = dict<strings>

let useGlobalLabelStrings = () => {
  let l = Lingui.useLingui().translate
  React.useMemo1(() =>
    dict{
      "!hide": {
        name: l(Lingui.msg({message: "Content Blocked"})),
        description: l(Lingui.msg({message: "This content has been hidden by the moderators."})),
      },
      "!warn": {
        name: l(Lingui.msg({message: "Content Warning"})),
        description: l(
          Lingui.msg({message: "This content has received a general warning from moderators."}),
        ),
      },
      "!no-unauthenticated": {
        name: l(Lingui.msg({message: "Sign-in Required"})),
        description: l(
          Lingui.msg({
            message: "This user has requested that their content only be shown to signed-in users.",
          }),
        ),
      },
      "porn": {
        name: l(Lingui.msg({message: "Adult Content"})),
        description: l(Lingui.msg({message: "Explicit sexual images."})),
      },
      "sexual": {
        name: l(Lingui.msg({message: "Sexually Suggestive"})),
        description: l(Lingui.msg({message: "Does not include nudity."})),
      },
      "nudity": {
        name: l(Lingui.msg({message: "Non-sexual Nudity"})),
        description: l(Lingui.msg({message: "E.g. artistic nudes."})),
      },
      "graphic-media": {
        name: l(Lingui.msg({message: "Graphic Media"})),
        description: l(Lingui.msg({message: "Explicit or potentially disturbing media."})),
      },
      "gore": {
        name: l(Lingui.msg({message: "Graphic Media"})),
        description: l(Lingui.msg({message: "Explicit or potentially disturbing media."})),
      },
    }
  , [l])
}
