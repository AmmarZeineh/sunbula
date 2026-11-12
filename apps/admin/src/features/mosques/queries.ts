import { useQuery, useQueryClient } from '@tanstack/react-query';
import type { MosqueResponse } from 'contracts';
import { useCallback } from 'react';
import { listMosques } from './api';

const mosquesKey = ['mosques'] as const;

/** Every mosque (pilot scale: no pagination, spec §9). The mosque page reads from it too. */
export function useMosques() {
  return useQuery({ queryKey: mosquesKey, queryFn: listMosques });
}

/** Puts the API's answer into the list, so every page shows it without a refetch. */
export function useStoreMosque(): (mosque: MosqueResponse) => void {
  const client = useQueryClient();
  return useCallback(
    (mosque) =>
      client.setQueryData<MosqueResponse[]>(mosquesKey, (list = []) =>
        list.some((m) => m.id === mosque.id)
          ? list.map((m) => (m.id === mosque.id ? mosque : m))
          : [...list, mosque],
      ),
    [client],
  );
}
