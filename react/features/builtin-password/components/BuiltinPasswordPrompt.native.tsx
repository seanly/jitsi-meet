import React, { Component } from 'react';
import { WithTranslation } from 'react-i18next';
import { connect } from 'react-redux';
import { View } from 'react-native';

import { IStore } from '../../app/types';
import { setPassword } from '../../base/conference/actions';
import { IJitsiConference } from '../../base/conference/reducer';
import { translate } from '../../base/i18n/functions';
import Dialog from '../../base/ui/components/native/Dialog';
import Input from '../../base/ui/components/native/Input';
import Text from '../../base/react/components/native/Text';
import BaseTheme from '../../base/ui/components/BaseTheme.native';
import { validateBuiltinPassword } from '../functions';

/**
 * The type of the React {@code Component} props of
 * {@link BuiltinPasswordPrompt}.
 */
interface IProps extends WithTranslation {

    /**
     * The JitsiConference which requires a password.
     */
    conference: IJitsiConference;

    /**
     * The redux store's {@code dispatch} function.
     */
    dispatch: IStore['dispatch'];

    /**
     * Callback to close the dialog.
     */
    onClose: () => void;
}

/**
 * The type of the React {@code Component} state of
 * {@link BuiltinPasswordPrompt}.
 */
interface IState {

    /**
     * The password entered by the local participant.
     */
    password: string;

    /**
     * Error message to display.
     */
    error?: string;

    /**
     * Whether the form is being submitted.
     */
    submitting: boolean;
}

/**
 * Implements a React Component which prompts the user for a built-in password
 * to join a conference on mobile.
 */
class BuiltinPasswordPrompt extends Component<IProps, IState> {
    override state: IState = {
        password: '',
        submitting: false
    };

    /**
     * Initializes a new BuiltinPasswordPrompt instance.
     *
     * @param {Object} props - The read-only properties with which the new
     * instance is to be initialized.
     */
    constructor(props: IProps) {
        super(props);

        // Bind event handlers so they are only bound once per instance.
        this._onPasswordChanged = this._onPasswordChanged.bind(this);
        this._onCancel = this._onCancel.bind(this);
        this._onSubmit = this._onSubmit.bind(this);
    }

    /**
     * Implements React's {@code Component#render()}.
     *
     * @inheritdoc
     * @returns {ReactElement}
     */
    override render() {
        const { t } = this.props;
        const { password, error, submitting } = this.state;

        return (
            <Dialog.Container
                coverScreen = { false }
                visible = { true }>
                <Dialog.Title>
                    { t('builtinPassword.title') }
                </Dialog.Title>
                <Dialog.Description>
                    { t('builtinPassword.info') }
                </Dialog.Description>
                <Dialog.Input
                    autoCapitalize = { 'none' }
                    autoCorrect = { false }
                    onChangeText = { this._onPasswordChanged }
                    placeholder = { t('builtinPassword.passwordPlaceholder') }
                    secureTextEntry = { true }
                    value = { password } />
                { error && (
                    <Dialog.Description>
                        { error }
                    </Dialog.Description>
                )}
                <Dialog.Description>
                    { t('builtinPassword.hint') }
                </Dialog.Description>
                <Dialog.Button
                    label = { t('dialog.Cancel') }
                    onPress = { this._onCancel } />
                <Dialog.Button
                    disabled = { submitting || !password.trim() }
                    label = { t('dialog.Ok') }
                    onPress = { this._onSubmit } />
            </Dialog.Container>
        );
    }

    /**
     * Notifies this dialog that password has changed.
     *
     * @param {string} value - The details of the notification/event.
     * @private
     * @returns {void}
     */
    _onPasswordChanged(value: string) {
        this.setState({
            password: value,
            error: undefined // Clear error when user types
        });
    }

    /**
     * Dispatches action to cancel and dismiss this dialog.
     *
     * @private
     * @returns {void}
     */
    _onCancel() {
        this.props.onClose();
    }

    /**
     * Dispatches action to submit value from this dialog.
     *
     * @private
     * @returns {void}
     */
    async _onSubmit() {
        const { conference, dispatch } = this.props;
        const { password } = this.state;

        if (!password.trim()) {
            this.setState({
                error: this.props.t('builtinPassword.errorEmpty')
            });
            return;
        }

        this.setState({ submitting: true });

        try {
            // Validate password securely via POST request
            const isValid = await validateBuiltinPassword(password, conference?.room?.name);
            
            if (isValid) {
                // Submit the password
                dispatch(setPassword(conference, conference.join, password));
                
                // Close the dialog
                this.props.onClose();
            } else {
                this.setState({
                    error: this.props.t('builtinPassword.errorInvalid'),
                    submitting: false
                });
            }
        } catch (error) {
            console.error('Password validation error:', error);
            this.setState({
                error: this.props.t('builtinPassword.errorInvalid'),
                submitting: false
            });
        }
    }
}

export default translate(connect()(BuiltinPasswordPrompt));
