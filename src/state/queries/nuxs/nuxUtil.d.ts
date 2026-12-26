import {type AppNux} from '#/state/queries/nuxs/definitions'
import {type app} from '#/lexicons'
export function parseAppNux(nux: app.bsky.actor.defs.Nux): AppNux | undefined
export function serializeAppNux(nux: AppNux): app.bsky.actor.defs.Nux
