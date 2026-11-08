/** Where a student was placed at some instant. */
export interface PastPlacement {
  circleId: string;
  mosqueId: string;
}

/** Read model over the students module's enrollments: where a student was, when. */
export interface PlacementHistory {
  /**
   * The circle and mosque of the student's enrollment covering the instant (started at or
   * before it, not ended by it); null when there is none or the student is unknown.
   */
  placementAt(studentId: string, at: Date): Promise<PastPlacement | null>;
}

export const PLACEMENT_HISTORY = Symbol('PLACEMENT_HISTORY');
