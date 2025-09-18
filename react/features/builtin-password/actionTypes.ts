/**
 * The type of the action which closes the built-in password prompt.
 *
 * @type {
 *     type: CLOSE_BUILTIN_PASSWORD_PROMPT
 * }
 */
export const CLOSE_BUILTIN_PASSWORD_PROMPT = 'CLOSE_BUILTIN_PASSWORD_PROMPT';

/**
 * The type of the action which opens the built-in password prompt.
 *
 * @type {
 *     type: OPEN_BUILTIN_PASSWORD_PROMPT,
 *     conference: Object
 * }
 */
export const OPEN_BUILTIN_PASSWORD_PROMPT = 'OPEN_BUILTIN_PASSWORD_PROMPT';

/**
 * The type of the action which sets an error message for the built-in password prompt.
 *
 * @type {
 *     type: SET_BUILTIN_PASSWORD_ERROR,
 *     error: string
 * }
 */
export const SET_BUILTIN_PASSWORD_ERROR = 'SET_BUILTIN_PASSWORD_ERROR';
