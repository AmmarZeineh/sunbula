import type { ButtonHTMLAttributes } from 'react';
import styles from './design.module.css';

export type ButtonTone = 'night' | 'outline' | 'whatsapp' | 'danger';

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  tone: ButtonTone;
  /** A request is running: the button is disabled and says so to assistive technology. */
  busy?: boolean;
  wide?: boolean;
}

export function Button({
  tone,
  busy = false,
  wide = false,
  disabled,
  className,
  ...rest
}: ButtonProps) {
  return (
    <button
      type="button"
      {...rest}
      disabled={disabled || busy}
      aria-busy={busy}
      className={[styles.button, styles[tone], wide ? styles.wide : '', className ?? '']
        .filter(Boolean)
        .join(' ')}
    />
  );
}
