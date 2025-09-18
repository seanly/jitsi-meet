import { Reducer } from 'redux';

import { AnyAction } from '../base/redux/types';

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
 * The type of the state which describes the password admin feature.
 */
export interface IPasswordAdminState {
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

/**
 * The default state of the password admin feature.
 */
const DEFAULT_STATE: IPasswordAdminState = {
    isAuthenticated: false,
    passwords: [],
    adminLogs: [],
    loading: false
};

/**
 * Reduces the Redux actions of the password admin feature.
 */
const passwordAdminReducer: Reducer<IPasswordAdminState, AnyAction> = (
        state = DEFAULT_STATE,
        action: AnyAction) => {
    switch (action.type) {
    case ADMIN_LOGIN_SUCCESS:
        return {
            ...state,
            isAuthenticated: true,
            error: undefined
        };

    case ADMIN_LOGIN_FAILED:
        return {
            ...state,
            isAuthenticated: false,
            error: action.error
        };

    case ADMIN_LOGOUT:
        return {
            ...state,
            isAuthenticated: false,
            passwords: [],
            adminLogs: [],
            error: undefined
        };

    case FETCH_PASSWORDS_SUCCESS:
        return {
            ...state,
            passwords: action.passwords,
            error: undefined
        };

    case FETCH_PASSWORDS_FAILED:
        return {
            ...state,
            passwords: [],
            error: action.error
        };

    case ADD_PASSWORD_SUCCESS:
        return {
            ...state,
            error: undefined
        };

    case ADD_PASSWORD_FAILED:
        return {
            ...state,
            error: action.error
        };

    case UPDATE_PASSWORD_SUCCESS:
        return {
            ...state,
            error: undefined
        };

    case UPDATE_PASSWORD_FAILED:
        return {
            ...state,
            error: action.error
        };

    case DELETE_PASSWORD_SUCCESS:
        return {
            ...state,
            error: undefined
        };

    case DELETE_PASSWORD_FAILED:
        return {
            ...state,
            error: action.error
        };

    case FETCH_LOGS_SUCCESS:
        return {
            ...state,
            adminLogs: action.logs,
            error: undefined
        };

    case FETCH_LOGS_FAILED:
        return {
            ...state,
            adminLogs: [],
            error: action.error
        };

    case SET_LOADING:
        return {
            ...state,
            loading: action.loading
        };

    case CLEAR_ERROR:
        return {
            ...state,
            error: undefined
        };

    default:
        return state;
    }
};

export default passwordAdminReducer;
