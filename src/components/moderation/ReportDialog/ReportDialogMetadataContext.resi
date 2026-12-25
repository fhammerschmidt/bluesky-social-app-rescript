type metadata = {mutable videoTimestampSeconds?: float}
type metadataRef = React.ref<metadata>
type props = {children: option<React.element>}
let \"Provider": React.component<props>
let useReportDialogMetadataContext: unit => Null.t<metadataRef>
