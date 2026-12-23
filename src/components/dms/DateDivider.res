module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView

type props = {date: string}
type timeOptions = {hour: [#numeric], minute: [#numeric]}

type dateOptions = {
  weekday: [#short | #long],
  month?: [#long],
  day?: [#numeric],
  year?: [#numeric],
}

@new external fromString: string => Date.t = "Date"
@new external now: unit => Date.t = "Date"
@module("date-fns") external subDays: (Date.t, int) => Date.t = "subDays"

@module("#/lib/strings/time")
external formatDateTime: (Lingui.i18n, Date.t, timeOptions) => string = "formatDateTime"

@send external formatDate: (Lingui.i18n, Date.t, dateOptions) => string = "date"

let \"DateDivider" = (props: props) => {
  let t = Ui.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let dateStr = props.date
  let time = formatDateTime(i18n, fromString(dateStr), {hour: #numeric, minute: #numeric})
  let timestamp = fromString(dateStr)
  let today = now()
  let yesterday = subDays(today, 1)
  let oneWeekAgo = subDays(today, 7)
  let date = if Util.localDateString(today) == Util.localDateString(timestamp) {
    l(Lingui.msg({message: "Today"}))
  } else if Util.localDateString(yesterday) == Util.localDateString(timestamp) {
    l(Lingui.msg({message: "Yesterday"}))
  } else if timestamp->Date.getTime < oneWeekAgo->Date.getTime {
    if timestamp->Date.getFullYear == today->Date.getFullYear {
      i18n->formatDate(timestamp, {weekday: #short, month: #long, day: #numeric})
    } else {
      i18n->formatDate(timestamp, {weekday: #short, month: #long, day: #numeric, year: #numeric})
    }
  } else {
    i18n->formatDate(timestamp, {weekday: #long})
  }

  <View style={Style.Array([Ui.wFull, Ui.mtMd])}>
    <Ui.Text
      style={Style.Array([
        Ui.textXs,
        Ui.textCenter,
        Style.Object(t.atoms.text_contrast_medium),
        Ui.pxMd,
      ])}
    >
      {Lingui.trans(Lingui.msgTag`${Lingui.Text(date)} at ${Lingui.Text(time)}`)}
    </Ui.Text>
  </View>
}

let \"DateDivider" = React.memo(React.component(\"DateDivider"))
