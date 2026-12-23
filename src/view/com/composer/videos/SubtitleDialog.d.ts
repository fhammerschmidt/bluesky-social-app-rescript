// Temporary TypeScript boundary until remaining callers move to ReScript.
type CaptionsTrack = {lang: string; file: File}
interface Props {
  defaultAltText: string
  captions: CaptionsTrack[]
  saveAltText: (altText: string) => void
  setCaptions: (updater: (prev: CaptionsTrack[]) => CaptionsTrack[]) => void
}
export function SubtitleDialogBtn(props: Props): React.JSX.Element
