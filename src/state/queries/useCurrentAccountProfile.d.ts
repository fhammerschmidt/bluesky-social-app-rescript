import {type Shadow} from '#/state/cache/profileShadow'
import {type app} from '#/lexicons'

export function useCurrentAccountProfile():
  Shadow<app.bsky.actor.defs.ProfileViewDetailed> | undefined
