import React, { Component } from 'react';
import { WithTranslation } from 'react-i18next';
import { connect } from 'react-redux';

import { IStore } from '../../app/types';
import { translate } from '../../base/i18n/functions';
import Dialog from '../../base/ui/components/web/Dialog';
import Input from '../../base/ui/components/web/Input';
import Button from '../../base/ui/components/web/Button';
import { BUTTON_TYPES } from '../../base/ui/constants.web';

import { 
    loginAdmin, 
    logoutAdmin, 
    fetchPasswords, 
    addPassword, 
    updatePassword, 
    deletePassword,
    fetchAdminLogs 
} from '../actions';

/**
 * Password admin panel component
 */
interface IProps extends WithTranslation {
    dispatch: IStore['dispatch'];
    isAuthenticated: boolean;
    passwords: Array<{
        id: number;
        password: string;
        description: string;
        is_active: boolean;
        created_at: string;
        updated_at: string;
    }>;
    adminLogs: Array<{
        action: string;
        details: string;
        admin_ip: string;
        created_at: string;
    }>;
    loading: boolean;
    error?: string;
}

interface IState {
    adminPassword: string;
    newPassword: string;
    newDescription: string;
    editingPassword: any;
    showAddForm: boolean;
    activeTab: 'passwords' | 'logs';
}

class PasswordAdminPanel extends Component<IProps, IState> {
    override state: IState = {
        adminPassword: '',
        newPassword: '',
        newDescription: '',
        editingPassword: null,
        showAddForm: false,
        activeTab: 'passwords'
    };

    constructor(props: IProps) {
        super(props);
        
        this._onAdminPasswordChange = this._onAdminPasswordChange.bind(this);
        this._onLogin = this._onLogin.bind(this);
        this._onLogout = this._onLogout.bind(this);
        this._onNewPasswordChange = this._onNewPasswordChange.bind(this);
        this._onNewDescriptionChange = this._onNewDescriptionChange.bind(this);
        this._onAddPassword = this._onAddPassword.bind(this);
        this._onEditPassword = this._onEditPassword.bind(this);
        this._onUpdatePassword = this._onUpdatePassword.bind(this);
        this._onDeletePassword = this._onDeletePassword.bind(this);
        this._onTogglePassword = this._onTogglePassword.bind(this);
        this._onTabChange = this._onTabChange.bind(this);
    }

    override componentDidMount() {
        if (this.props.isAuthenticated) {
            this.props.dispatch(fetchPasswords());
        }
    }

    _onAdminPasswordChange(value: string) {
        this.setState({ adminPassword: value });
    }

    _onLogin() {
        const { dispatch } = this.props;
        const { adminPassword } = this.state;
        
        if (adminPassword.trim()) {
            dispatch(loginAdmin(adminPassword));
        }
    }

    _onLogout() {
        this.props.dispatch(logoutAdmin());
    }

    _onNewPasswordChange(value: string) {
        this.setState({ newPassword: value });
    }

    _onNewDescriptionChange(value: string) {
        this.setState({ newDescription: value });
    }

    _onAddPassword() {
        const { dispatch } = this.props;
        const { newPassword, newDescription } = this.state;
        
        if (newPassword.trim()) {
            dispatch(addPassword(newPassword, newDescription));
            this.setState({ 
                newPassword: '', 
                newDescription: '',
                showAddForm: false 
            });
        }
    }

    _onEditPassword(password: any) {
        this.setState({ 
            editingPassword: { ...password },
            showAddForm: false 
        });
    }

    _onUpdatePassword() {
        const { dispatch } = this.props;
        const { editingPassword } = this.state;
        
        if (editingPassword) {
            dispatch(updatePassword(editingPassword.id, editingPassword.password, editingPassword.description, editingPassword.is_active));
            this.setState({ editingPassword: null });
        }
    }

    _onDeletePassword(id: number) {
        if (window.confirm(this.props.t('passwordAdmin.confirmDelete'))) {
            this.props.dispatch(deletePassword(id));
        }
    }

    _onTogglePassword(id: number, isActive: boolean) {
        const password = this.props.passwords.find(p => p.id === id);
        if (password) {
            this.props.dispatch(updatePassword(id, password.password, password.description, !isActive));
        }
    }

    _onTabChange(tab: 'passwords' | 'logs') {
        this.setState({ activeTab: tab });
        
        if (tab === 'logs') {
            this.props.dispatch(fetchAdminLogs());
        }
    }

    override render() {
        const { t, isAuthenticated, passwords, adminLogs, loading, error } = this.props;
        const { adminPassword, newPassword, newDescription, editingPassword, showAddForm, activeTab } = this.state;

        if (!isAuthenticated) {
            return (
                <Dialog
                    titleKey = 'passwordAdmin.loginTitle'
                    onCancel = { () => {} }>
                    <div className = 'password-admin-login'>
                        <div className = 'password-admin-info'>
                            { t('passwordAdmin.loginInfo') }
                        </div>
                        <Input
                            autoFocus = { true }
                            label = { t('passwordAdmin.adminPassword') }
                            name = 'adminPassword'
                            onChange = { this._onAdminPasswordChange }
                            placeholder = { t('passwordAdmin.adminPasswordPlaceholder') }
                            type = 'password'
                            value = { adminPassword } />
                        { error && (
                            <div className = 'password-admin-error'>
                                { error }
                            </div>
                        )}
                        <div className = 'password-admin-actions'>
                            <Button
                                label = { t('passwordAdmin.login') }
                                onClick = { this._onLogin }
                                type = { BUTTON_TYPES.PRIMARY } />
                        </div>
                    </div>
                </Dialog>
            );
        }

        return (
            <Dialog
                titleKey = 'passwordAdmin.title'
                onCancel = { this._onLogout }>
                <div className = 'password-admin-panel'>
                    <div className = 'password-admin-tabs'>
                        <button
                            className = { `tab ${activeTab === 'passwords' ? 'active' : ''}` }
                            onClick = { () => this._onTabChange('passwords') }>
                            { t('passwordAdmin.passwordsTab') }
                        </button>
                        <button
                            className = { `tab ${activeTab === 'logs' ? 'active' : ''}` }
                            onClick = { () => this._onTabChange('logs') }>
                            { t('passwordAdmin.logsTab') }
                        </button>
                        <button
                            className = 'logout-button'
                            onClick = { this._onLogout }>
                            { t('passwordAdmin.logout') }
                        </button>
                    </div>

                    { activeTab === 'passwords' && (
                        <div className = 'password-admin-content'>
                            <div className = 'password-admin-header'>
                                <h3>{ t('passwordAdmin.managePasswords') }</h3>
                                <Button
                                    label = { showAddForm ? t('passwordAdmin.cancel') : t('passwordAdmin.addPassword') }
                                    onClick = { () => this.setState({ showAddForm: !showAddForm, editingPassword: null }) }
                                    type = { BUTTON_TYPES.SECONDARY } />
                            </div>

                            { showAddForm && (
                                <div className = 'password-admin-form'>
                                    <h4>{ t('passwordAdmin.addNewPassword') }</h4>
                                    <Input
                                        label = { t('passwordAdmin.password') }
                                        name = 'newPassword'
                                        onChange = { this._onNewPasswordChange }
                                        placeholder = { t('passwordAdmin.passwordPlaceholder') }
                                        value = { newPassword } />
                                    <Input
                                        label = { t('passwordAdmin.description') }
                                        name = 'newDescription'
                                        onChange = { this._onNewDescriptionChange }
                                        placeholder = { t('passwordAdmin.descriptionPlaceholder') }
                                        value = { newDescription } />
                                    <div className = 'password-admin-form-actions'>
                                        <Button
                                            label = { t('passwordAdmin.add') }
                                            onClick = { this._onAddPassword }
                                            type = { BUTTON_TYPES.PRIMARY } />
                                        <Button
                                            label = { t('passwordAdmin.cancel') }
                                            onClick = { () => this.setState({ showAddForm: false }) }
                                            type = { BUTTON_TYPES.SECONDARY } />
                                    </div>
                                </div>
                            ) }

                            { editingPassword && (
                                <div className = 'password-admin-form'>
                                    <h4>{ t('passwordAdmin.editPassword') }</h4>
                                    <Input
                                        label = { t('passwordAdmin.password') }
                                        name = 'editPassword'
                                        onChange = { (value: string) => this.setState({ 
                                            editingPassword: { ...editingPassword, password: value }
                                        }) }
                                        value = { editingPassword.password } />
                                    <Input
                                        label = { t('passwordAdmin.description') }
                                        name = 'editDescription'
                                        onChange = { (value: string) => this.setState({ 
                                            editingPassword: { ...editingPassword, description: value }
                                        }) }
                                        value = { editingPassword.description } />
                                    <div className = 'password-admin-form-actions'>
                                        <Button
                                            label = { t('passwordAdmin.update') }
                                            onClick = { this._onUpdatePassword }
                                            type = { BUTTON_TYPES.PRIMARY } />
                                        <Button
                                            label = { t('passwordAdmin.cancel') }
                                            onClick = { () => this.setState({ editingPassword: null }) }
                                            type = { BUTTON_TYPES.SECONDARY } />
                                    </div>
                                </div>
                            ) }

                            <div className = 'password-admin-list'>
                                { loading ? (
                                    <div className = 'password-admin-loading'>
                                        { t('passwordAdmin.loading') }
                                    </div>
                                ) : (
                                    <table className = 'password-table'>
                                        <thead>
                                            <tr>
                                                <th>{ t('passwordAdmin.password') }</th>
                                                <th>{ t('passwordAdmin.description') }</th>
                                                <th>{ t('passwordAdmin.status') }</th>
                                                <th>{ t('passwordAdmin.created') }</th>
                                                <th>{ t('passwordAdmin.actions') }</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            { passwords.map(password => (
                                                <tr key = { password.id } className = { password.is_active ? '' : 'inactive' }>
                                                    <td>{ password.password }</td>
                                                    <td>{ password.description }</td>
                                                    <td>
                                                        <span className = { `status ${password.is_active ? 'active' : 'inactive'}` }>
                                                            { password.is_active ? t('passwordAdmin.active') : t('passwordAdmin.inactive') }
                                                        </span>
                                                    </td>
                                                    <td>{ new Date(password.created_at).toLocaleDateString() }</td>
                                                    <td>
                                                        <button
                                                            className = 'action-button'
                                                            onClick = { () => this._onEditPassword(password) }>
                                                            { t('passwordAdmin.edit') }
                                                        </button>
                                                        <button
                                                            className = 'action-button'
                                                            onClick = { () => this._onTogglePassword(password.id, password.is_active) }>
                                                            { password.is_active ? t('passwordAdmin.deactivate') : t('passwordAdmin.activate') }
                                                        </button>
                                                        <button
                                                            className = 'action-button delete'
                                                            onClick = { () => this._onDeletePassword(password.id) }>
                                                            { t('passwordAdmin.delete') }
                                                        </button>
                                                    </td>
                                                </tr>
                                            ))}
                                        </tbody>
                                    </table>
                                )}
                            </div>
                        </div>
                    ) }

                    { activeTab === 'logs' && (
                        <div className = 'password-admin-content'>
                            <div className = 'password-admin-header'>
                                <h3>{ t('passwordAdmin.adminLogs') }</h3>
                                <Button
                                    label = { t('passwordAdmin.refresh') }
                                    onClick = { () => this.props.dispatch(fetchAdminLogs()) }
                                    type = { BUTTON_TYPES.SECONDARY } />
                            </div>

                            <div className = 'password-admin-logs'>
                                { loading ? (
                                    <div className = 'password-admin-loading'>
                                        { t('passwordAdmin.loading') }
                                    </div>
                                ) : (
                                    <table className = 'logs-table'>
                                        <thead>
                                            <tr>
                                                <th>{ t('passwordAdmin.action') }</th>
                                                <th>{ t('passwordAdmin.details') }</th>
                                                <th>{ t('passwordAdmin.ip') }</th>
                                                <th>{ t('passwordAdmin.timestamp') }</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            { adminLogs.map((log, index) => (
                                                <tr key = { index }>
                                                    <td>{ log.action }</td>
                                                    <td>{ log.details }</td>
                                                    <td>{ log.admin_ip }</td>
                                                    <td>{ new Date(log.created_at).toLocaleString() }</td>
                                                </tr>
                                            ))}
                                        </tbody>
                                    </table>
                                )}
                            </div>
                        </div>
                    ) }
                </div>
            </Dialog>
        );
    }
}

/**
 * Maps (parts of) the Redux state to the associated props for the
 * {@link PasswordAdminPanel} component.
 */
function _mapStateToProps(state: any) {
    return {
        isAuthenticated: state['features/password-admin'].isAuthenticated,
        passwords: state['features/password-admin'].passwords,
        adminLogs: state['features/password-admin'].adminLogs,
        loading: state['features/password-admin'].loading,
        error: state['features/password-admin'].error
    };
}

export default translate(connect(_mapStateToProps)(PasswordAdminPanel));
