import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useState } from 'react';
import { Button } from './Button';
import { Sheet } from './Sheet';

function GuardedSheet() {
  const [open, setOpen] = useState(true);
  return (
    <Sheet open={open} onClose={() => setOpen(false)} title="الرمز" guardClose>
      <p>K7M-42Q</p>
    </Sheet>
  );
}

describe('design', () => {
  it('Sheet with guardClose asks before closing', async () => {
    const user = userEvent.setup();
    render(<GuardedSheet />);
    await user.keyboard('{Escape}');
    expect(screen.getByText('K7M-42Q')).toBeInTheDocument();
    expect(screen.getByText('أغلقت الرمز؟ لن يظهر مرة أخرى')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: 'رجوع' }));
    expect(screen.getByText('K7M-42Q')).toBeInTheDocument();
    await user.keyboard('{Escape}');
    await user.click(screen.getByRole('button', { name: 'إغلاق' }));
    expect(screen.queryByText('K7M-42Q')).not.toBeInTheDocument();
  });

  it('Sheet without guardClose closes on Escape', async () => {
    const user = userEvent.setup();
    const closed: string[] = [];
    render(
      <Sheet open onClose={() => closed.push('x')} title="عنوان">
        <p>محتوى</p>
      </Sheet>,
    );
    expect(screen.getByRole('dialog', { name: 'عنوان' })).toBeInTheDocument();
    await user.keyboard('{Escape}');
    expect(closed).toEqual(['x']);
  });

  it('Button busy is disabled and announces it', async () => {
    const user = userEvent.setup();
    const clicks: number[] = [];
    render(
      <Button tone="night" busy onClick={() => clicks.push(1)}>
        إضافة
      </Button>,
    );
    const button = screen.getByRole('button', { name: 'إضافة' });
    expect(button).toBeDisabled();
    expect(button).toHaveAttribute('aria-busy', 'true');
    await user.click(button);
    expect(clicks).toEqual([]);
  });
});
