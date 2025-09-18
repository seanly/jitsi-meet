import { IStore } from '../app/types';

import {
    ADMIN_LOGIN_SUCCESS,
    ADMIN_LOGIN_FAILED,
    ADMIN_LOGOUT,
    FETCH_PASSWORDS_SUCCESS,
    FETCH_PASSWORDS_FAILED,
    ADD_PASSWORD_SUCCESS,
    ADD_PASSWORD_FAILED,
    UPDATE_PASSWORD_SUCCESS,
    UPDATE_PASSWORD_FAILED,
    DELETE_PASSWORD_SUCCESS,
    DELETE_PASSWORD_FAILED,
    FETCH_LOGS_SUCCESS,
    FETCH_LOGS_FAILED,
    SET_LOADING,
    CLEAR_ERROR
} from './actionTypes';

/**
 * Action to login admin user
 */
export function loginAdmin(password: string) {
    return async (dispatch: IStore['dispatch']) => {
        dispatch({ type: SET_LOADING, loading: true });
        dispatch({ type: CLEAR_ERROR });

        try {
            const response = await fetch('/admin/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ password })
            });

            const result = await response.json();

            if (response.ok && result.success) {
                dispatch({ type: ADMIN_LOGIN_SUCCESS });
                // Store auth token for future requests
                localStorage.setItem('admin_token', password);
                // Fetch passwords after successful login
                dispatch(fetchPasswords());
            } else {
                dispatch({ 
                    type: ADMIN_LOGIN_FAILED, 
                    error: result.message || 'Login failed' 
                });
            }
        } catch (error) {
            dispatch({ 
                type: ADMIN_LOGIN_FAILED, 
                error: 'Network error during login' 
            });
        } finally {
            dispatch({ type: SET_LOADING, loading: false });
        }
    };
}

/**
 * Action to logout admin user
 */
export function logoutAdmin() {
    localStorage.removeItem('admin_token');
    return {
        type: ADMIN_LOGOUT
    };
}

/**
 * Action to fetch all passwords
 */
export function fetchPasswords() {
    return async (dispatch: IStore['dispatch']) => {
        dispatch({ type: SET_LOADING, loading: true });
        dispatch({ type: CLEAR_ERROR });

        try {
            const token = localStorage.getItem('admin_token');
            const response = await fetch('/admin/passwords', {
                method: 'GET',
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json',
                }
            });

            const result = await response.json();

            if (response.ok) {
                dispatch({ 
                    type: FETCH_PASSWORDS_SUCCESS, 
                    passwords: result.passwords 
                });
            } else {
                dispatch({ 
                    type: FETCH_PASSWORDS_FAILED, 
                    error: result.message || 'Failed to fetch passwords' 
                });
            }
        } catch (error) {
            dispatch({ 
                type: FETCH_PASSWORDS_FAILED, 
                error: 'Network error while fetching passwords' 
            });
        } finally {
            dispatch({ type: SET_LOADING, loading: false });
        }
    };
}

/**
 * Action to add a new password
 */
export function addPassword(password: string, description: string) {
    return async (dispatch: IStore['dispatch']) => {
        dispatch({ type: SET_LOADING, loading: true });
        dispatch({ type: CLEAR_ERROR });

        try {
            const token = localStorage.getItem('admin_token');
            const response = await fetch('/admin/passwords', {
                method: 'POST',
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ password, description })
            });

            const result = await response.json();

            if (response.ok && result.success) {
                dispatch({ type: ADD_PASSWORD_SUCCESS });
                // Refresh passwords list
                dispatch(fetchPasswords());
            } else {
                dispatch({ 
                    type: ADD_PASSWORD_FAILED, 
                    error: result.message || 'Failed to add password' 
                });
            }
        } catch (error) {
            dispatch({ 
                type: ADD_PASSWORD_FAILED, 
                error: 'Network error while adding password' 
            });
        } finally {
            dispatch({ type: SET_LOADING, loading: false });
        }
    };
}

/**
 * Action to update an existing password
 */
export function updatePassword(id: number, password: string, description: string, isActive: boolean) {
    return async (dispatch: IStore['dispatch']) => {
        dispatch({ type: SET_LOADING, loading: true });
        dispatch({ type: CLEAR_ERROR });

        try {
            const token = localStorage.getItem('admin_token');
            const response = await fetch('/admin/passwords', {
                method: 'PUT',
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ id, password, description, is_active: isActive })
            });

            const result = await response.json();

            if (response.ok && result.success) {
                dispatch({ type: UPDATE_PASSWORD_SUCCESS });
                // Refresh passwords list
                dispatch(fetchPasswords());
            } else {
                dispatch({ 
                    type: UPDATE_PASSWORD_FAILED, 
                    error: result.message || 'Failed to update password' 
                });
            }
        } catch (error) {
            dispatch({ 
                type: UPDATE_PASSWORD_FAILED, 
                error: 'Network error while updating password' 
            });
        } finally {
            dispatch({ type: SET_LOADING, loading: false });
        }
    };
}

/**
 * Action to delete a password
 */
export function deletePassword(id: number) {
    return async (dispatch: IStore['dispatch']) => {
        dispatch({ type: SET_LOADING, loading: true });
        dispatch({ type: CLEAR_ERROR });

        try {
            const token = localStorage.getItem('admin_token');
            const response = await fetch(`/admin/passwords?id=${id}`, {
                method: 'DELETE',
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json',
                }
            });

            const result = await response.json();

            if (response.ok && result.success) {
                dispatch({ type: DELETE_PASSWORD_SUCCESS });
                // Refresh passwords list
                dispatch(fetchPasswords());
            } else {
                dispatch({ 
                    type: DELETE_PASSWORD_FAILED, 
                    error: result.message || 'Failed to delete password' 
                });
            }
        } catch (error) {
            dispatch({ 
                type: DELETE_PASSWORD_FAILED, 
                error: 'Network error while deleting password' 
            });
        } finally {
            dispatch({ type: SET_LOADING, loading: false });
        }
    };
}

/**
 * Action to fetch admin logs
 */
export function fetchAdminLogs() {
    return async (dispatch: IStore['dispatch']) => {
        dispatch({ type: SET_LOADING, loading: true });
        dispatch({ type: CLEAR_ERROR });

        try {
            const token = localStorage.getItem('admin_token');
            const response = await fetch('/admin/logs', {
                method: 'GET',
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json',
                }
            });

            const result = await response.json();

            if (response.ok) {
                dispatch({ 
                    type: FETCH_LOGS_SUCCESS, 
                    logs: result.logs 
                });
            } else {
                dispatch({ 
                    type: FETCH_LOGS_FAILED, 
                    error: result.message || 'Failed to fetch logs' 
                });
            }
        } catch (error) {
            dispatch({ 
                type: FETCH_LOGS_FAILED, 
                error: 'Network error while fetching logs' 
            });
        } finally {
            dispatch({ type: SET_LOADING, loading: false });
        }
    };
}
