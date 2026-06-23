/**
 * Tailwind 設定 —— 顏色/字體/圓角全部對應到 CSS 變數（見 src/theme/tokens.css）。
 * 元件只用語意化色名（bg-surface、text-content…），不寫死色碼。
 * 設計師定稿後：只改 src/theme/tokens.css 的變數即可換皮，這個檔通常不用動。
 */
function withOpacity(variable) {
  return ({ opacityValue }) =>
    opacityValue === undefined
      ? `rgb(var(${variable}))`
      : `rgb(var(${variable}) / ${opacityValue})`
}

/** @type {import('tailwindcss').Config} */
export default {
  darkMode: 'class', // 日夜模式：在 <html> 切換 .dark
  content: ['./index.html', './src/**/*.{vue,js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        page: withOpacity('--c-page'),
        surface: withOpacity('--c-surface'),
        'surface-2': withOpacity('--c-surface-2'),
        border: withOpacity('--c-border'),
        content: withOpacity('--c-content'),
        muted: withOpacity('--c-muted'),
        primary: withOpacity('--c-primary'),
        'primary-content': withOpacity('--c-primary-content'),
        action: withOpacity('--c-action'),
        'action-content': withOpacity('--c-action-content'),
        secondary: withOpacity('--c-secondary'),
        'secondary-content': withOpacity('--c-secondary-content'),
        success: withOpacity('--c-success'),
        warning: withOpacity('--c-warning'),
        danger: withOpacity('--c-danger'),
        info: withOpacity('--c-info'),
        'sidebar-bg': withOpacity('--c-sidebar-bg'),
        'sidebar-content': withOpacity('--c-sidebar-content'),
        'sidebar-active': withOpacity('--c-sidebar-active'),
      },
      fontFamily: {
        sans: 'var(--font-sans)',
        mono: 'var(--font-mono)',
      },
      borderRadius: {
        DEFAULT: 'var(--radius)',
        lg: 'var(--radius-lg)',
        xl: 'var(--radius-xl)',
      },
      boxShadow: {
        card: 'var(--shadow-card)',
      },
    },
  },
  // 確保設計稿元件 class（即使尚未在頁面使用）也會被產生，供日後套用
  safelist: ['ui-checkbox', 'ui-radio', 'ui-toggle', 'ui-select'],
  plugins: [],
}
