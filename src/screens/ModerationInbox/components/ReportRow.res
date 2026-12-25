module Style = NativeStyle

type props = {
  subject: string,
  action?: string,
  date: Date.t,
  dateEnd?: Date.t,
  dateLabel?: string,
  to: PreviewContent.linkTarget,
  unread?: bool,
}

module Link = {
  type props = {
    label: string,
    to: PreviewContent.linkTarget,
    hoverStyle: Style.t,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

let \"ReportRow" = React.component((
  {subject, ?action, date, ?dateEnd, ?dateLabel, to, ?unread}: props,
) => {
  let t = RescriptUi.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let unread = unread->Option.getOr(false)
  let shouldShowYear = DateFns.isBefore(date, DateFns.subYears(Date.make(), 1))
  let formatDate = date =>
    Lingui.dateWithParts(
      i18n,
      date,
      {month: #short, day: #numeric, year: shouldShowYear ? Some(#numeric) : None},
    )
  <Link
    label={l(Lingui.msgTag`View report details: ${Lingui.Text(subject)}`)}
    to
    hoverStyle={unread
      ? Style.Object(dict{"backgroundColor": JsValue.toUnknown(t.palette.primary_50)})
      : Style.Object(t.atoms.bg_contrast_25)}
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.wFull,
      RescriptUi.alignCenter,
      RescriptUi.justifyBetween,
      RescriptUi.gapSm,
      RescriptUi.pLg,
      Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(
            unread ? Some(RescriptUi.primary25(t.palette)) : None,
          ),
        },
      ),
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.gap2xs,
        Style.Object(dict{"minWidth": JsValue.toUnknown(0)}),
      ])}
    >
      <RescriptUi.Text
        emoji=true
        style={Style.Array([
          RescriptUi.textMd,
          unread ? RescriptUi.fontSemiBold : RescriptUi.fontMedium,
        ])}
      >
        {React.string(subject)}
      </RescriptUi.Text>
      {switch action {
      | Some(action) if JsValue.isTruthy(action) =>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
        >
          {React.string(action)}
        </RescriptUi.Text>
      | _ => ReactElements.undefined
      }}
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
      >
        {switch dateLabel {
        | Some(label) if JsValue.isTruthy(label) => React.string(`${label} `)
        | _ => ReactElements.undefined
        }}
        {React.string(
          switch dateEnd {
          | Some(dateEnd) if JsValue.isTruthy(dateEnd) =>
            `${formatDate(date)} – ${formatDate(dateEnd)}`
          | _ => formatDate(date)
          },
        )}
      </RescriptUi.Text>
    </NativeView>
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.flexShrink0,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.gapSm,
      ])}
    >
      {unread
        ? <NativeView
            style={Style.Array([
              RescriptUi.roundedFull,
              Style.Object(
                dict{
                  "height": JsValue.toUnknown(8),
                  "width": JsValue.toUnknown(8),
                  "backgroundColor": JsValue.toUnknown(t.palette.primary_500),
                },
              ),
            ])}
          />
        : ReactElements.undefined}
      {React.jsx(
        SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("md"),
          "style": JsValue.toUnknown(Style.Array([Style.Object(t.atoms.text_contrast_medium)])),
        },
      )}
    </NativeView>
  </Link>
})

let make = \"ReportRow"
