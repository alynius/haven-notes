/** @type {import('tailwindcss').Config} */
export default {
  content: ['./src/**/*.{astro,html,js,jsx,ts,tsx,md,mdx,vue,svelte}'],
  theme: {
    extend: {
      colors: {
        // Palette "Paper and espresso" (design/brand/brand.md, owner's pick 30 Nov 2026).
        // Values live in src/styles/global.css as RGB triplets: cream by day, espresso at night.
        bg: 'rgb(var(--c-bg) / <alpha-value>)',
        surface: 'rgb(var(--c-surface) / <alpha-value>)',
        elevated: 'rgb(var(--c-elevated) / <alpha-value>)',
        text: {
          primary: 'rgb(var(--c-text-primary) / <alpha-value>)',
          secondary: 'rgb(var(--c-text-secondary) / <alpha-value>)',
        },
        accent: {
          DEFAULT: 'rgb(var(--c-accent) / <alpha-value>)',
          hover: 'rgb(var(--c-accent-hover) / <alpha-value>)',
        },
        border: {
          DEFAULT: 'rgb(var(--c-border) / <alpha-value>)',
          strong: 'rgb(var(--c-border-strong) / <alpha-value>)',
        },
      },
      fontFamily: {
        serif: ['Georgia', '"Times New Roman"', 'Times', 'serif'],
        sans: ['-apple-system', 'BlinkMacSystemFont', '"Segoe UI"', 'Roboto', 'system-ui', 'sans-serif'],
      },
      fontSize: {
        micro: ['12px', { lineHeight: '1.4' }],
        hero: ['clamp(36px, 5vw, 64px)', { lineHeight: '1.1', letterSpacing: '-0.025em' }],
        display: ['clamp(32px, 4vw, 56px)', { lineHeight: '1.12', letterSpacing: '-0.02em' }],
      },
      backgroundImage: {
        'glow-top': 'radial-gradient(ellipse 80% 60% at 50% 0%, rgba(160,133,94,0.18), transparent 70%)',
        'glow-center': 'radial-gradient(ellipse 60% 50% at center, rgba(160,133,94,0.12), transparent 70%)',
        'glow-right': 'radial-gradient(ellipse 60% 60% at 70% 40%, rgba(160,133,94,0.15), transparent 70%)',
        'glow-bottom': 'radial-gradient(ellipse 60% 50% at 50% 100%, rgba(160,133,94,0.15), transparent 70%)',
      },
      boxShadow: {
        'warm-sm': '0 4px 12px hsl(30, 30%, 4%, 0.4)',
        'warm-md': '0 12px 32px hsl(30, 30%, 4%, 0.45), 0 4px 16px hsl(30, 30%, 4%, 0.3)',
        'warm-lg': '0 24px 64px hsl(30, 30%, 4%, 0.5), 0 8px 24px hsl(30, 30%, 4%, 0.35)',
        'accent-glow': '0 0 40px rgba(160, 133, 94, 0.25)',
      },
      maxWidth: {
        prose: '640px',
      },
      transitionTimingFunction: {
        'ease-premium': 'cubic-bezier(0.16, 1, 0.3, 1)',
      },
    },
  },
  plugins: [],
};
