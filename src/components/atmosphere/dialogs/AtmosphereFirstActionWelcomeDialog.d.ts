import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
export type AtmosphereFirstActionSubject =
  | {kind: 'recommend'; view: app.bsky.embed.external.ViewArticle}
  | {kind: 'favorite'; view: app.bsky.embed.external.ViewGallery}
  | {kind: 'subscribe'; view: app.bsky.embed.external.ViewArticlePublication}
export function useAtmosphereFirstActionWelcome(): {
  onCreate(subject: AtmosphereFirstActionSubject): void
}
export function AtmosphereFirstActionWelcomeDialog(props: {
  control: DialogControlProps
  subject: AtmosphereFirstActionSubject | undefined
}): React.ReactNode
export function GlobalAtmosphereFirstActionWelcomeDialog(): React.ReactNode
