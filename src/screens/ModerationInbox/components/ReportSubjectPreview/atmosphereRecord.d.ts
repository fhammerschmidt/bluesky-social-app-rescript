import {type com} from '#/lexicons'
export function getAtmosphereRecord(
  collection: string,
  record: unknown,
):
  | {
      title: string
      description: string | undefined
      labels: com.atproto.label.defs.SelfLabels['values'] | undefined
    }
  | undefined
