module Lingui = Bindings.Lingui
module Info = UseLabelInfo

type sourceList = {name: string}
type source = {@as("type") kind: string, did: string, list: sourceList}

type cause = {
  @as("type") kind: string,
  source: source,
  label: Info.label,
  labelDef: Nullable.t<Info.definition>,
}

type description = {
  icon: TEMPLATE.icon,
  name: string,
  description: string,
  source?: string,
  sourceDisplayName?: string,
  sourceType?: string,
  sourceAvi?: string,
  sourceDid?: string,
  isSubjectAccount?: bool,
}

@set external setDisplayName: (description, option<string>) => unit = "sourceDisplayName"
@set external setSourceType: (description, string) => unit = "sourceType"
@set external setSourceDid: (description, string) => unit = "sourceDid"
@set external setSubjectAccount: (description, bool) => unit = "isSubjectAccount"
@set external setAvatar: (description, option<string>) => unit = "sourceAvi"

@module("@bsky/sdk") @scope(("api", "moderation"))
external moderationDid: string = "did"

let useModerationCauseDescription = (cause: Nullable.t<cause>) => {
  let {?currentAccount} = BadgeUi.useSession()
  let {i18n, translate: l} = Lingui.useLingui()
  let {labelDefs, labelers} = Info.useLabelDefinitions()
  let globals = UseGlobalLabelStrings.useGlobalLabelStrings()
  let locale = i18n->Info.locale
  let did = currentAccount->Option.map(account => account.did)
  React.useMemo7(() => {
    switch cause {
    | Nullable.Null | Nullable.Undefined => {
        icon: SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
        name: l(Lingui.msg({message: "Content Warning"})),
        description: l(
          Lingui.msg({message: "Moderator has chosen to set a general warning on the content."}),
        ),
      }
    | Nullable.Value(cause) =>
      switch cause.kind {
      | "blocking" => {
          icon: SvgIconCircleBanSign.\"CircleBanSign_Stroke2_Corner0_Rounded",
          name: cause.source.kind == "list"
            ? l(Lingui.msg({message: `User Blocked by "${cause.source.list.name}"`}))
            : l(Lingui.msg({message: "User Blocked"})),
          description: l(
            Lingui.msg({message: "You have blocked this user. You cannot view their content."}),
          ),
        }
      | "blocked-by" => {
          icon: SvgIconCircleBanSign.\"CircleBanSign_Stroke2_Corner0_Rounded",
          name: l(Lingui.msg({message: "User Blocking You"})),
          description: l(
            Lingui.msg({message: "This user has blocked you. You cannot view their content."}),
          ),
        }
      | "block-other" => {
          icon: SvgIconCircleBanSign.\"CircleBanSign_Stroke2_Corner0_Rounded",
          name: l(Lingui.msg({message: "Content Not Available"})),
          description: l(
            Lingui.msg({
              message: "This content is not available because one of the users involved has blocked the other.",
            }),
          ),
        }
      | "muted" =>
        cause.source.kind == "list"
          ? {
              icon: SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
              name: l(Lingui.msg({message: `Muted by "${cause.source.list.name}"`})),
              description: l(Lingui.msg({message: "You have muted this user"})),
            }
          : {
              icon: SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
              name: l(Lingui.msg({message: "Account Muted"})),
              description: l(Lingui.msg({message: "You have muted this account."})),
            }
      | "mute-word" => {
          icon: SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
          name: l(Lingui.msg({message: "Post Hidden by Muted Word"})),
          description: l(
            Lingui.msg({message: "You've chosen to hide a word or tag within this post."}),
          ),
        }
      | "hidden" => {
          icon: SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
          name: l(Lingui.msg({message: "Post Hidden by You"})),
          description: l(Lingui.msg({message: "You have hidden this post"})),
        }
      | "reply-hidden" =>
        let isMe = did === Some(cause.source.did)
        {
          icon: SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
          name: isMe
            ? l(Lingui.msg({message: "Reply Hidden by You"}))
            : l(Lingui.msg({message: "Reply Hidden by Thread Author"})),
          description: isMe
            ? l(Lingui.msg({message: "You hid this reply."}))
            : l(Lingui.msg({message: "The author of this thread has hidden this reply."})),
        }
      | "label" =>
        let def = switch cause.labelDef {
        | Nullable.Value(def) => def
        | _ => Info.getDefinition(labelDefs, cause.label)
        }
        let strings = Info.getLabelStrings(locale, globals, def)
        let labeler = labelers->Array.find(l => l.creator.did == cause.label.src)
        let source =
          labeler->Option.map(l => Handles.sanitizeHandle(l.creator.handle, Some("@"), None))
        let sourceDisplayName = labeler->Option.flatMap(l => l.creator.displayName)
        let (source, sourceDisplayName) = switch source {
        | Some(source) if Bindings.JsValue.isTruthy(source) => (source, sourceDisplayName)
        | _ =>
          cause.label.src == moderationDid
            ? ("moderation.bsky.app", Some("Bluesky Moderation Service"))
            : (l(Lingui.msg({message: "an unknown labeler"})), sourceDisplayName)
        }
        if def.identifier == "porn" || def.identifier == "sexual" {
          strings.name = l(Lingui.msg({message: "Adult Content"}))
        }
        let result = {
          icon: def.identifier == "!no-unauthenticated"
            ? SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded"
            : def.severity == "alert"
            ? SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
            : SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
          name: strings.name,
          description: strings.description,
          source,
        }
        // The original label branch includes these keys even when undefined.
        result->setDisplayName(sourceDisplayName)
        result->setSourceType(cause.source.kind)
        result->setAvatar(labeler->Option.flatMap(l => l.creator.avatar))
        result->setSourceDid(cause.label.src)
        result->setSubjectAccount(cause.label.uri->String.startsWith("did:"))
        result
      | _ => {
          icon: SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
          name: "",
          description: "",
        }
      }
    }
  }, (labelDefs, labelers, globals, cause, l, locale, did))
}
