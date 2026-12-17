'use client'

import { Search } from 'nextra/components'
import { usePathname } from 'next/navigation'

export default function () {
    const pathname = usePathname()

    const segments = pathname.split('/')

    const kind = segments[1]
    const version = segments[2]

    return (
        <Search
            searchOptions={(kind !== undefined && version !== undefined && version.match(/v\d*.\d*.\d*/g)) ? {
                filters: {
                    section: `${kind}-${version}`
                }
            } : (kind) ? {
                filters: {
                    section: `${kind}`
                }
            } : {}}
        />
    )
}
