import {type tools} from '#/lexicons'
export function ChatSubjectPreview(props: {
  report: Pick<
    tools.ozone.inbox.getReport.$OutputBody['report'],
    'subject' | 'record'
  >
}): React.ReactElement
export const make: typeof ChatSubjectPreview
