import { DomainError } from './domain-error';

/** Shared by the mosques module and AccessPolicy, so every module answers alike. */
export function mosqueNotFound(): DomainError {
  return new DomainError('MOSQUE_NOT_FOUND', 'Mosque not found', 'not_found');
}

/** Any write scoped to a deactivated mosque; reads stay allowed. */
export function mosqueDeactivated(): DomainError {
  return new DomainError('MOSQUE_DEACTIVATED', 'The mosque is deactivated', 'conflict');
}
