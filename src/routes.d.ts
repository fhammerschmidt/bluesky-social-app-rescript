import {type Route, type RouteParams} from '#/lib/routes/types'
export const router: {
  matchName(name: string): Route | undefined
  matchPath(path: string): [string, RouteParams]
}
