import type { HTMLAttributes } from 'react';
import styles from './design.module.css';

export function Card({ className, ...rest }: HTMLAttributes<HTMLDivElement>) {
  return <div {...rest} className={className ? `${styles.card} ${className}` : styles.card} />;
}
