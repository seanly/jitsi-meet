import { Reducer } from 'redux';

import { AnyAction } from '../base/redux/types';
import { IJitsiConference } from '../base/conference/reducer';

import {
    CLOSE_BUILTIN_PASSWORD_PROMPT,
    OPEN_BUILTIN_PASSWORD_PROMPT,
    SET_BUILTIN_PASSWORD_ERROR
} from './actionTypes';

/**
 * The type of the state which describes the built-in password feature.
 */
export interface IBuiltinPasswordState {

    /**
     * The conference that requires a password.
     */
    conference?: IJitsiConference;

    /**
     * The error message to display.
     */
    error?: string;

    /**
     * Whether the built-in password prompt is open.
     */
    isOpen: boolean;
}

/**
 * The default state of the built-in password feature.
 */
const DEFAULT_STATE: IBuiltinPasswordState = {
    isOpen: false
};

/**
 * Reduces the Redux actions of the built-in password feature.
 *
 * @param {IBuiltinPasswordState} state - The current state of the built-in password feature.
 * @param {AnyAction} action - The Redux action to reduce.
 * @returns {IBuiltinPasswordState} The next state of the built-in password feature.
 */
const builtinPasswordReducer: Reducer<IBuiltinPasswordState, AnyAction> = (
        state = DEFAULT_STATE,
        action: AnyAction) => {
    switch (action.type) {
    case CLOSE_BUILTIN_PASSWORD_PROMPT:
        return {
            ...state,
            conference: undefined,
            error: undefined,
            isOpen: false
        };

    case OPEN_BUILTIN_PASSWORD_PROMPT:
        return {
            ...state,
            conference: action.conference,
            error: undefined,
            isOpen: true
        };

    case SET_BUILTIN_PASSWORD_ERROR:
        return {
            ...state,
            error: action.error
        };

    default:
        return state;
    }
};

export default builtinPasswordReducer;
