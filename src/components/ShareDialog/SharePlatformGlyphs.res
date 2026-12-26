@get external width: TEMPLATE.iconProps => Nullable.t<NativeSvg.length> = "width"
@get external style: TEMPLATE.iconProps => Nullable.t<NativeStyle.t> = "style"

let \"MessagesBubble" = TEMPLATE.createSinglePathSVG({
  path: "M2 12C2 6.477 6.477 2 12 2s10 4.477 10 10-4.477 10-10 10a10 10 0 0 1-4.136-.893l-4.68.876a1 1 0 0 1-1.164-1.184l.931-4.537A10 10 0 0 1 2 12Z",
})

let \"InstagramGlyph" = TEMPLATE.createSinglePathSVG({
  path: "M8 2h8a6 6 0 0 1 6 6v8a6 6 0 0 1-6 6H8a6 6 0 0 1-6-6V8a6 6 0 0 1 6-6Zm0 2a4 4 0 0 0-4 4v8a4 4 0 0 0 4 4h8a4 4 0 0 0 4-4V8a4 4 0 0 0-4-4ZM12 7a5 5 0 1 1 0 10a5 5 0 1 1 0-10Zm0 2a3 3 0 1 0 0 6a3 3 0 1 0 0-6ZM17.5 5.25a1.25 1.25 0 1 1 0 2.5a1.25 1.25 0 1 1 0-2.5Z",
})

let snapchatPath = JsArray.getNumberIndex(
  TEMPLATE.svgPaths(SvgIconCommunitySnapchat.\"Snapchat"),
  0.0,
)

let \"SnapchatGhost" = React.component(@directive("'use memo'") (props: TEMPLATE.iconProps) => {
  let width = width(props)
  let style = style(props)

  <NativeSvg.GlyphRoot viewBox="-0.75 -0.75 25.5 25.5" width height=width style>
    <NativeSvg.NumericPath
      d=snapchatPath fill="#000000" stroke="#000000" strokeWidth=1.5 strokeLinejoin="round"
    />
    <NativeSvg.NumericPath d=snapchatPath fill="#FFFFFF" />
  </NativeSvg.GlyphRoot>
})

let \"GmailColor" = React.component(@directive("'use memo'") (props: TEMPLATE.iconProps) => {
  let width = width(props)
  let style = style(props)
  <NativeSvg.GlyphRoot viewBox="0 -81.82 800 800" width height=width style>
    <NativeSvg.Defs>
      <NativeSvg.LinearGradient
        id="gmail-right"
        x1="713.64"
        y1="81.82"
        x2="713.64"
        y2="636.36"
        gradientUnits=#userSpaceOnUse
      >
        <NativeSvg.Stop offset={NativeSvg.Text("0")} stopColor="#60D673" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.17")} stopColor="#42C868" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.39")} stopColor="#0EBC5F" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.62")} stopColor="#00A9BB" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.86")} stopColor="#3C90FF" />
        <NativeSvg.Stop offset={NativeSvg.Text("1")} stopColor="#3186FF" />
      </NativeSvg.LinearGradient>
      <NativeSvg.LinearGradient
        id="gmail-top" x1="0" y1="91.5" x2="800" y2="91.5" gradientUnits=#userSpaceOnUse
      >
        <NativeSvg.Stop offset={NativeSvg.Text("0.08")} stopColor="#FF63A0" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.3")} stopColor="#FC413D" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.65")} stopColor="#FC413D" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.72")} stopColor="#FC5C30" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.86")} stopColor="#FEB10C" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.91")} stopColor="#FEC700" />
        <NativeSvg.Stop offset={NativeSvg.Text("0.96")} stopColor="#FFDB0F" />
      </NativeSvg.LinearGradient>
    </NativeSvg.Defs>
    <NativeSvg.NumericPath
      fill="url(#gmail-right)"
      d="M627.27 81.82H800V581.82c0 30.12-24.42 54.55-54.55 54.55h-90.91a27.27 27.27 0 0 1-27.27-27.27z"
    />
    <NativeSvg.NumericPath
      fill="#FC413D"
      d="M172.73 81.82H0V581.82c0 30.12 24.42 54.55 54.55 54.55h90.91a27.27 27.27 0 0 0 27.27-27.27z"
    />
    <NativeSvg.NumericPath
      fill="url(#gmail-top)"
      d="M141.94 20.26C105.42-10.44 50.95-5.72 20.26 30.8-10.44 67.31-5.72 121.78 30.8 152.48l345.81 290.68a36.36 36.36 0 0 0 46.8 0L769.21 152.47c36.51-30.69 41.23-85.16 10.54-121.68C749.05-5.72 694.58-10.44 658.07 20.26L400 237.18z"
    />
  </NativeSvg.GlyphRoot>
})

let \"MailEnvelope" = React.component(@directive("'use memo'") (props: TEMPLATE.iconProps) => {
  let width = width(props)
  let style = style(props)
  <NativeSvg.GlyphRoot viewBox="0 0 24 24" width height=width style>
    <NativeSvg.Rect x=2.0 y=5.0 width=20.0 height=14.0 rx=1.6 fill="#FFFFFF" />
    <NativeSvg.NumericPath
      d="M2.6 5.6 12 13l9.4-7.4M2.6 18.4l7.1-6.3M21.4 18.4l-7.1-6.3"
      fill="none"
      stroke="#2D8CF7"
      strokeWidth=1.0
      strokeLinecap="round"
      strokeLinejoin="round"
    />
  </NativeSvg.GlyphRoot>
})
