type copy = {title: string, subtitle: string}

let useGetCopyForSubject = () => {
  let {translate: l} = Lingui.useLingui()
  (subject: ReportSubject.parsed): copy =>
    switch subject {
    | Account(_) => {
        title: l(Lingui.msgTag`Report this user`),
        subtitle: l(Lingui.msgTag`Why should this user be reviewed?`),
      }
    | Status(_) | Livestream(_) => {
        title: l(Lingui.msgTag`Report this livestream`),
        subtitle: l(Lingui.msgTag`Why should this livestream be reviewed?`),
      }
    | Post(_) => {
        title: l(Lingui.msgTag`Report this post`),
        subtitle: l(Lingui.msgTag`Why should this post be reviewed?`),
      }
    | List(_) => {
        title: l(Lingui.msgTag`Report this list`),
        subtitle: l(Lingui.msgTag`Why should this list be reviewed?`),
      }
    | Feed(_) => {
        title: l(Lingui.msgTag`Report this feed`),
        subtitle: l(Lingui.msgTag`Why should this feed be reviewed?`),
      }
    | ProfileLink(_) => {
        title: l(Lingui.msgTag`Report this link`),
        subtitle: l(Lingui.msgTag`Why should this link be reviewed?`),
      }
    | Article(_) => {
        title: l(Lingui.msgTag`Report this article`),
        subtitle: l(Lingui.msgTag`Why should this article be reviewed?`),
      }
    | Photo(_) => {
        title: l(Lingui.msgTag`Report this photo`),
        subtitle: l(Lingui.msgTag`Why should this photo be reviewed?`),
      }
    | Publication(_) => {
        title: l(Lingui.msgTag`Report this publication`),
        subtitle: l(Lingui.msgTag`Why should this publication be reviewed?`),
      }
    | Gallery(_) => {
        title: l(Lingui.msgTag`Report this gallery`),
        subtitle: l(Lingui.msgTag`Why should this gallery be reviewed?`),
      }
    | Record(_) => {
        title: l(Lingui.msgTag`Report this record`),
        subtitle: l(Lingui.msgTag`Why should this record be reviewed?`),
      }
    | StarterPack(_) => {
        title: l(Lingui.msgTag`Report this Starter Pack`),
        subtitle: l(Lingui.msgTag`Why should this Starter Pack be reviewed?`),
      }
    | ConvoMessage({view: #message}) => {
        title: l(Lingui.msgTag`Report this message`),
        subtitle: l(Lingui.msgTag`Why should this message be reviewed?`),
      }
    | ConvoMessage({view: #convo}) | Convo(_) => {
        title: l(Lingui.msgTag`Report this conversation`),
        subtitle: l(Lingui.msgTag`Why should this conversation be reviewed?`),
      }
    }
}

let useCopyForSubject = subject => useGetCopyForSubject()(subject)
