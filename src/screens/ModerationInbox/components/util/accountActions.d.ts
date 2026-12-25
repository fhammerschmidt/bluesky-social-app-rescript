import {type tools} from '#/lexicons'
type Detail = tools.ozone.inbox.getActionedSubject.$OutputBody
type Action = tools.ozone.inbox.defs.ActionView
export function isAppealDecision(action: Action): boolean
export function currentAccountAction(
  data: Detail,
  actions: Action[],
): Action | undefined
export function appealAction(
  data: Detail,
  actions: Action[],
): Action | undefined
export function appealReference(
  data: Detail,
  action?: Action,
):
  | {$type: 'tools.ozone.inbox.appealActionedSubject#actionRef'; id: number}
  | {$type: 'tools.ozone.inbox.appealActionedSubject#takedownRef'}
  | undefined
