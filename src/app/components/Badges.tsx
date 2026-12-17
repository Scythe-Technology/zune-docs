import React from 'react'

export type BadgeVariant =
  | 'builtin'
  | 'standard'
  | 'green'
  | 'blue'
  | 'amber'
  | 'red'
  | 'neutral'

export interface BadgeProps {
  variant?: BadgeVariant
  children: React.ReactNode
}

export interface BadgesProps {
  inline?: boolean
  children: React.ReactNode
}

export function Badge({ variant = 'neutral', children }: BadgeProps) {
  return <span className={`zune-badge zune-badge-${variant}`}>{children}</span>
}

export function BadgesRoot({ inline = false, children }: BadgesProps) {
  return (
    <span className={inline ? 'zune-badges zune-badges-inline' : 'zune-badges'}>
      {children}
    </span>
  )
}

export const Badges = Object.assign(BadgesRoot, {
  Badge,
})

export default Badges
