import { IStore } from '../app/types';
import { IJitsiConference } from '../base/conference/reducer';

import {
    CLOSE_BUILTIN_PASSWORD_PROMPT,
    OPEN_BUILTIN_PASSWORD_PROMPT,
    SET_BUILTIN_PASSWORD_ERROR
} from './actionTypes';

/**
 * Action to open the built-in password prompt.
 *
 * @param {IJitsiConference} conference - The conference that requires a password.
 * @returns {{
 *     type: OPEN_BUILTIN_PASSWORD_PROMPT,
 *     conference: IJitsiConference
 * }}
 */
export function openBuiltinPasswordPrompt(conference: IJitsiConference) {
    return {
        type: OPEN_BUILTIN_PASSWORD_PROMPT,
        conference
    };
}

/**
 * Action to close the built-in password prompt.
 *
 * @returns {{
 *     type: CLOSE_BUILTIN_PASSWORD_PROMPT
 * }}
 */
export function closeBuiltinPasswordPrompt() {
    return {
        type: CLOSE_BUILTIN_PASSWORD_PROMPT
    };
}

/**
 * Action to set an error message for the built-in password prompt.
 *
 * @param {string} error - The error message.
 * @returns {{
 *     type: SET_BUILTIN_PASSWORD_ERROR,
 *     error: string
 * }}
 */
export function setBuiltinPasswordError(error: string) {
    return {
        type: SET_BUILTIN_PASSWORD_ERROR,
        error
    };
}
