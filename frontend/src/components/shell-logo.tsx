interface ShellLogoProps {
  size?: number
  className?: string
}

/**
 * Vértice geometric apex emblem — twin faceted planes converging into a sharp
 * vertex with an elevated peak accent. Uses `currentColor` so it adapts cleanly
 * across light, dark, and watermark contexts.
 */
export function ShellLogo({ size = 24, className }: ShellLogoProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 64 64"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      className={className}
    >
      {/* Left ascending plane */}
      <path
        d="M8 14L27.5 52C28.4 53.7 30.2 54.5 32 54.5V39.2L19.6 14H8Z"
        fill="currentColor"
      />
      {/* Right ascending plane (faceted highlight) */}
      <path
        d="M56 14L36.5 52C35.6 53.7 33.8 54.5 32 54.5V39.2L44.4 14H56Z"
        fill="currentColor"
        fillOpacity="0.68"
      />
      {/* Elevated precision vertex diamond */}
      <path
        d="M32 9L40 21.5L32 32.5L24 21.5L32 9Z"
        fill="currentColor"
        fillOpacity="0.92"
      />
    </svg>
  )
}
