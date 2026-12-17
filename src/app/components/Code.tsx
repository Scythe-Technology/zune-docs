'use client'

import { useState } from 'react'
import { CheckIcon, CopyIcon } from 'nextra/icons'

export function CopyCode(params: {
    text: string,
}) {
    const text = params.text

    const [copied, setCopied] = useState(false)

    return <>
        <span className="flex items-center pr-1 text-neutral-600">$ </span>
        <span className="flex items-center pr-2">{text}</span>
        <button
            type="button"
            title={copied ? 'Copied!' : 'Copy code'}
            onClick={async () => {
                try {
                    await navigator.clipboard.writeText(text)
                    setCopied(true)
                    setTimeout(() => setCopied(false), 2000)
                } catch (err) {
                    console.error('failed to copy:', err)
                }
            }}
            className={`
                x:transition x:cursor-pointer x:border 
                x:border-gray-300 x:dark:border-neutral-700 
                x:contrast-more:border-gray-900 x:contrast-more:dark:border-gray-50
                x:p-1.5 x:text-sm
                hover:x:bg-gray-100 dark:hover:x:bg-neutral-800
            `}
        >
            {
                copied ? <CheckIcon
                    viewBox="0 0 20 20"
                    fill="currentColor"
                    height="1em"
                    className="nextra-copy-icon"
                /> : <CopyIcon
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    height="1em"
                    className="nextra-copy-icon"
                />
            }
        </button>
    </>
}