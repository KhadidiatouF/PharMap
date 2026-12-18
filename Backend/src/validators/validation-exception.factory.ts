import { BadRequestException, ValidationError } from '@nestjs/common';
import { ErrorCode } from '../enums/error-code.enum.js';

/** Regroupe les erreurs de validation par champ : { "commune_id": ["..."] }. */
function collect(
  errors: ValidationError[],
  parent = '',
  out: Record<string, string[]> = {},
) {
  for (const error of errors) {
    const path = parent ? `${parent}.${error.property}` : error.property;
    if (error.constraints) out[path] = Object.values(error.constraints);
    if (error.children?.length) collect(error.children, path, out);
  }
  return out;
}

export function validationExceptionFactory(errors: ValidationError[]) {
  return new BadRequestException({
    code: ErrorCode.ValidationFailed,
    message: 'Certaines données envoyées sont invalides.',
    fields: collect(errors),
  });
}
