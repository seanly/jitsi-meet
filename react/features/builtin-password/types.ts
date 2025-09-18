import { IJitsiConference } from '../base/conference/reducer';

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
