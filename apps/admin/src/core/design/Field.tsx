import { useId, type InputHTMLAttributes } from 'react';
import styles from './design.module.css';

export interface FieldProps extends InputHTMLAttributes<HTMLInputElement> {
  label: string;
  /** Shown under the field, which turns rose (the app's form rule). */
  error?: string | null;
}

export function Field({ label, error, id, ...input }: FieldProps) {
  const fallback = useId();
  const inputId = id ?? fallback;
  const errorId = `${inputId}-error`;
  return (
    <div className={styles.field}>
      <label htmlFor={inputId}>{label}</label>
      <input
        id={inputId}
        {...input}
        aria-invalid={error ? true : undefined}
        aria-describedby={error ? errorId : undefined}
        className={error ? `${styles.input} ${styles.inputError}` : styles.input}
      />
      {error && (
        <p id={errorId} className={styles.fieldError}>
          {error}
        </p>
      )}
    </div>
  );
}
