import type { AnchorHTMLAttributes, ButtonHTMLAttributes } from 'react';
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

/** A link that looks like a button (WhatsApp opens in a new tab, as the app's share does). */
export function ButtonLink({
  tone,
  wide = false,
  className,
  ...rest
}: AnchorHTMLAttributes<HTMLAnchorElement> & { tone: ButtonTone; wide?: boolean }) {
  return (
    <a
      {...rest}
      className={[
        styles.button,
        styles[tone],
        styles.link,
        wide ? styles.wide : '',
        className ?? '',
      ]
        .filter(Boolean)
        .join(' ')}
    />
  );
}
