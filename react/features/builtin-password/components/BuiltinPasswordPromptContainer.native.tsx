import React from 'react';
import { connect } from 'react-redux';

import { IReduxState } from '../../app/types';
import { closeBuiltinPasswordPrompt } from '../actions';
import BuiltinPasswordPrompt from './BuiltinPasswordPrompt.native';

/**
 * The type of the React {@code Component} props of
 * {@link BuiltinPasswordPromptContainer}.
 */
interface IProps {

    /**
     * The conference that requires a password.
     */
    conference?: any;

    /**
     * Whether the built-in password prompt is open.
     */
    isOpen: boolean;

    /**
     * The redux store's {@code dispatch} function.
     */
    dispatch: Function;
}

/**
 * Container component for the built-in password prompt on mobile.
 *
 * @param {IProps} props - The props of the component.
 * @returns {ReactElement}
 */
function BuiltinPasswordPromptContainer({ conference, isOpen, dispatch }: IProps) {
    if (!isOpen || !conference) {
        return null;
    }

    return (
        <BuiltinPasswordPrompt
            conference = { conference }
            dispatch = { dispatch }
            onClose = { () => dispatch(closeBuiltinPasswordPrompt()) } />
    );
}

/**
 * Maps (parts of) the Redux state to the associated props for the
 * {@link BuiltinPasswordPromptContainer} component.
 *
 * @param {Object} state - The Redux state.
 * @private
 * @returns {IProps}
 */
function _mapStateToProps(state: IReduxState) {
    const { conference, isOpen } = state['features/builtin-password'];

    return {
        conference,
        isOpen
    };
}

export default connect(_mapStateToProps)(BuiltinPasswordPromptContainer);
