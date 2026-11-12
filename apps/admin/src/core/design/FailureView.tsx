import { ar } from '../i18n/ar';
import { Button } from './Button';
import styles from './design.module.css';

/** A page that could not load: why, and a retry (the app's feedback rule). */
export function FailureView({ message, onRetry }: { message: string; onRetry: () => void }) {
  return (
    <div className={styles.failure}>
      <p role="alert">{message}</p>
      <Button tone="outline" onClick={onRetry}>
        {ar.feedback.retry}
      </Button>
    </div>
  );
}
