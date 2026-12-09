import { useTranslation } from 'react-i18next'
import { ShellLogo } from '@/components/shell-logo'

// Left-hand brand panel for the auth/onboarding screens. Deep graphite field
// with subtle emerald and warm amber ambient glows behind a geometric Vértice
// watermark. Decorative only — hidden below `lg`.
export function AuthBrandPanel() {
  const { t } = useTranslation()

  return (
    <div
      className="relative hidden overflow-hidden p-12 text-white lg:flex lg:flex-col lg:justify-between border-e border-white/[0.06]"
      style={{
        background:
          'linear-gradient(150deg, #070A0F 0%, #0B1519 48%, #0C221D 100%)',
      }}
    >
      {/* Soft animated emerald & amber aurora */}
      <div aria-hidden className="pointer-events-none absolute inset-0">
        <div className="vertice-aurora vertice-aurora-1" />
        <div className="vertice-aurora vertice-aurora-2" />
        <div className="vertice-aurora vertice-aurora-3" />
      </div>

      {/* Oversized translucent Vértice emblem, bleeding off the lower-right edge */}
      <div
        aria-hidden
        className="pointer-events-none absolute -end-28 -bottom-24 text-emerald-400/[0.07]"
        style={{ transform: 'rotate(-6deg)' }}
      >
        <ShellLogo size={620} />
      </div>

      {/* Depth: gentle vignette toward the edges */}
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0"
        style={{
          background:
            'radial-gradient(115% 90% at 78% 8%, transparent 42%, rgba(5, 8, 12, 0.55) 100%)',
        }}
      />

      {/* Wordmark */}
      <div className="relative flex items-center gap-3">
        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-emerald-500/15 ring-1 ring-emerald-400/25 backdrop-blur-md">
          <ShellLogo size={22} className="text-emerald-400" />
        </div>
        <span className="text-xl font-bold tracking-tight text-white">Vértice</span>
      </div>

      {/* Tagline */}
      <div className="relative max-w-md space-y-5">
        <h2 className="text-[2.6rem] font-semibold leading-[1.08] tracking-tight">
          {t('setup.brandTagline')}
        </h2>
        <p className="max-w-sm text-base leading-relaxed text-white/70">
          {t('setup.brandSubtitle')}
        </p>
        <div className="flex items-center gap-2.5 pt-1 text-xs font-medium text-emerald-300/75">
          <span>{t('setup.brandOpen')}</span>
          <span className="h-1 w-1 rounded-full bg-amber-400/70" />
          <span>{t('setup.brandSelfHosted')}</span>
          <span className="h-1 w-1 rounded-full bg-amber-400/70" />
          <span>{t('setup.brandPrivate')}</span>
        </div>
      </div>
    </div>
  )
}
