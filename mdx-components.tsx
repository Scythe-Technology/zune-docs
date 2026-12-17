import { useMDXComponents as getThemeComponents } from 'nextra-theme-docs' // nextra-theme-blog or your custom theme
import { Badges, Badge } from './src/app/components/Badges'

// Get the default MDX components
const themeComponents = getThemeComponents()

export const useMDXComponents = components => ({
    ...themeComponents,
    Badges,
    Badge,
    ...components
})