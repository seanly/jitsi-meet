import { AnyAction } from 'redux';

import { IStore } from '../app/types';
import { CONFERENCE_FAILED, CONFERENCE_JOINED, CONFERENCE_LEFT } from '../base/conference/actionTypes';
import { openBuiltinPasswordPrompt, closeBuiltinPasswordPrompt, setBuiltinPasswordError } from './actions';
import { CLOSE_BUILTIN_PASSWORD_PROMPT } from './actionTypes';
import logger from './logger';

import './middleware.native';

/**
 * Middleware to handle built-in password functionality.
 *
 * @param {Store} store - The redux store.
 * @returns {Function}
 */
export default function(store: IStore) {
    return (next: Function) => (action: AnyAction) => {
        const result = next(action);

        switch (action.type) {
        case CONFERENCE_FAILED: {
            const { error } = action;

            // Check if the error is related to password requirement
            if (error && (
                error.message?.includes('password') ||
                error.message?.includes('not-authorized') ||
                error.message?.includes('authentication')
            )) {
                const { conference } = store.getState()['features/base/conference'];

                if (conference) {
                    logger.info('Conference failed due to password requirement, opening password prompt');
                    store.dispatch(openBuiltinPasswordPrompt(conference));
                }
            }
            break;
        }

        case CONFERENCE_JOINED: {
            // Close password prompt when successfully joined
            const { isOpen } = store.getState()['features/builtin-password'];

            if (isOpen) {
                logger.info('Conference joined successfully, closing password prompt');
                store.dispatch(closeBuiltinPasswordPrompt());
            }
            break;
        }

        case CONFERENCE_LEFT: {
            // Close password prompt when leaving conference
            const { isOpen } = store.getState()['features/builtin-password'];

            if (isOpen) {
                logger.info('Conference left, closing password prompt');
                store.dispatch(closeBuiltinPasswordPrompt());
            }
            break;
        }

        case CLOSE_BUILTIN_PASSWORD_PROMPT: {
            // Clear any error when closing the prompt
            store.dispatch(setBuiltinPasswordError(''));
            break;
        }
        }

        return result;
    };
}
