import React, { Component } from 'react';
import { WithTranslation } from 'react-i18next';
import { connect } from 'react-redux';

import { IStore } from '../../app/types';
import { setPassword } from '../../base/conference/actions';
import { IJitsiConference } from '../../base/conference/reducer';
import { translate } from '../../base/i18n/functions';
import Dialog from '../../base/ui/components/web/Dialog';
import Input from '../../base/ui/components/web/Input';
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
 * to join a conference.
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
            <Dialog
                disableBackdropClose = { true }
                onCancel = { this._onCancel }
                onSubmit = { this._onSubmit }
                titleKey = 'builtinPassword.title'>
                { this._renderBody() }
            </Dialog>
        );
    }

    /**
     * Display component in dialog body.
     *
     * @returns {ReactElement}
     * @protected
     */
    _renderBody() {
        const { t } = this.props;
        const { password, error, submitting } = this.state;

        return (
            <div>
                <div className = 'builtin-password-info'>
                    { t('builtinPassword.info') }
                </div>
                <Input
                    autoFocus = { true }
                    className = 'dialog-bottom-margin'
                    id = 'builtin-password-input'
                    label = { t('builtinPassword.passwordLabel') }
                    name = 'password'
                    onChange = { this._onPasswordChanged }
                    placeholder = { t('builtinPassword.passwordPlaceholder') }
                    type = 'password'
                    value = { password } />
                { error && (
                    <div className = 'builtin-password-error'>
                        { error }
                    </div>
                )}
                <div className = 'builtin-password-hint'>
                    { t('builtinPassword.hint') }
                </div>
            </div>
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
     * @returns {boolean}
     */
    _onCancel() {
        this.props.onClose();
        return true;
    }

    /**
     * Dispatches action to submit value from this dialog.
     *
     * @private
     * @returns {boolean}
     */
    async _onSubmit() {
        const { conference, dispatch } = this.props;
        const { password } = this.state;

        if (!password.trim()) {
            this.setState({
                error: this.props.t('builtinPassword.errorEmpty')
            });
            return false;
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
                return true;
            } else {
                this.setState({
                    error: this.props.t('builtinPassword.errorInvalid'),
                    submitting: false
                });
                return false;
            }
        } catch (error) {
            console.error('Password validation error:', error);
            this.setState({
                error: this.props.t('builtinPassword.errorInvalid'),
                submitting: false
            });
            return false;
        }
    }
}

export default translate(connect()(BuiltinPasswordPrompt));
