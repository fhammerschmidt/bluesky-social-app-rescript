let followingSnapshotVersion: int
let followingSnapshotMaxPages: int
let followingSnapshotMaxBytes: int
let followingSnapshotQueryKey: (string, string, dict<unknown>)
type queryHash = {queryHash: string}
type postRecord = {createdAt: unknown}
type post = {indexedAt: string, record: postRecord}
type reason = {indexedAt: unknown}
type feedItem = {post: post, reason: Nullable.t<reason>}

type page<'a> = {
  cursor: option<string>,
  startCursor: option<string>,
  since: option<string>,
  source: option<string>,
  feed: array<'a>,
  fetchedAt: float,
}

type pageParam = {cursor: string, source?: string}
type data = {pages: array<page<feedItem>>, pageParams: array<Nullable.t<pageParam>>}
type snapshot = {version: int, pages: array<page<JSON.t>>, pageParams: array<Nullable.t<pageParam>>}
type persistedClient
type restoreOptions = {restore: option<bool>}
let isFollowingSnapshotQuery: queryHash => bool
let saveFollowingSnapshot: Nullable.t<persistedClient> => Nullable.t<persistedClient>

let loadFollowingSnapshot: (
  Nullable.t<persistedClient>,
  option<restoreOptions>,
) => Nullable.t<persistedClient>

let selectFollowingSnapshot: data => Nullable.t<snapshot>
let readFollowingSnapshot: unknown => Nullable.t<data>
