module Lingui = Bindings.Lingui

type props = {
  i18n: Lingui.i18n,
  profileName: string,
  isMe: bool,
  joinedViaStarterPack: bool,
  createdAt: string,
  now: float,
}

let joinedNow = (i18n, profileName, isMe, joinedViaStarterPack) =>
  if isMe {
    joinedViaStarterPack
      ? i18n->Lingui.translate(Lingui.msgTag`You joined Bluesky using a Starter Pack just now`)
      : i18n->Lingui.translate(Lingui.msgTag`You joined Bluesky just now`)
  } else {
    joinedViaStarterPack
      ? i18n->Lingui.translate(
          Lingui.msgTag`${Lingui.Text(profileName)} joined Bluesky using a Starter Pack just now`,
        )
      : i18n->Lingui.translate(Lingui.msgTag`${Lingui.Text(profileName)} joined Bluesky just now`)
  }

let joinedAgo = (i18n, profileName, timeAgoString, isMe, joinedViaStarterPack) =>
  if isMe {
    joinedViaStarterPack
      ? i18n->Lingui.translate(
          Lingui.msgTag`You joined Bluesky using a Starter Pack ${Lingui.Text(timeAgoString)} ago`,
        )
      : i18n->Lingui.translate(Lingui.msgTag`You joined Bluesky ${Lingui.Text(timeAgoString)} ago`)
  } else {
    joinedViaStarterPack
      ? i18n->Lingui.translate(
          Lingui.msgTag`${Lingui.Text(
            profileName,
          )} joined Bluesky using a Starter Pack ${Lingui.Text(timeAgoString)} ago`,
        )
      : i18n->Lingui.translate(
          Lingui.msgTag`${Lingui.Text(profileName)} joined Bluesky ${Lingui.Text(
            timeAgoString,
          )} ago`,
        )
  }

let getJoinMessage = ({i18n, profileName, isMe, joinedViaStarterPack, createdAt, now}: props) => {
  let diff = UseTimeAgo.dateDiff(Text(createdAt), Number(now), None)
  if diff.unit == #now {
    joinedNow(i18n, profileName, isMe, joinedViaStarterPack)
  } else {
    let timeAgoString = UseTimeAgo.formatDateDiff({diff, i18n, format: #long})
    joinedAgo(i18n, profileName, timeAgoString, isMe, joinedViaStarterPack)
  }
}
