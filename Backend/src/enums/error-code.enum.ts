/**
 * Codes d'erreur métier renvoyés dans { error: { code, message } }.
 * Le front s'appuie sur ces valeurs : ne jamais en renommer une existante.
 */
export enum ErrorCode {
  ValidationFailed = 'VALIDATION_FAILED',
  InternalError = 'INTERNAL_ERROR',
  CommuneNotFound = 'COMMUNE_NOT_FOUND',
}
