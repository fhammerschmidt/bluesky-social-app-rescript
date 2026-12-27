import {type ProfileShadow} from '#/state/cache/profileShadow'
import {type GroupConvoMember} from '#/components/dms/util'
import {type chat} from '#/lexicons'
import {type Convo} from './agent'
export declare function setConvo(
  service: Convo,
  view: chat.bsky.convo.defs.ConvoView,
): void
export declare function markConvoAccepted(service: Convo): void
export declare function updateMuted(service: Convo, muted: boolean): void
export declare function updateGroupName(service: Convo, name: string): void
export declare function updateGroupMembers(
  service: Convo,
  members: GroupConvoMember[],
  memberCount: number,
): void
export declare function updateJoinLink(
  service: Convo,
  joinLink: chat.bsky.group.defs.JoinLinkView | undefined,
): void
export declare function updateLockStatus(
  service: Convo,
  lockStatus: chat.bsky.convo.defs.ConvoLockStatus,
  lockStatusModerationOverride: boolean,
): void
export declare function mergeProfileShadow(
  service: Convo,
  did: string,
  shadow: Partial<ProfileShadow>,
): void
export declare function applyProfileShadows(service: Convo): void
