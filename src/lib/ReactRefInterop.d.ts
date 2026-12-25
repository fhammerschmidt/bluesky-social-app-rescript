import {type Ref, type RefCallback} from 'react'

export function mergeRefs<T>(refs: (Ref<T> | undefined)[]): RefCallback<T>
