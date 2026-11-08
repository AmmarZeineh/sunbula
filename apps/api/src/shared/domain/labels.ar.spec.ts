import { GRADE_LABEL_AR } from './labels.ar';

describe('labels.ar', () => {
  it('labels every grade in Arabic', () => {
    expect(GRADE_LABEL_AR).toEqual({
      EXCELLENT: 'ممتاز',
      VERY_GOOD: 'جيد جداً',
      GOOD: 'جيد',
      REPEAT: 'يُعاد',
    });
  });
});
