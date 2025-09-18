import { IReduxState } from '../app/types';

/**
 * Validates a password using the built-in password system.
 *
 * @param {string} password - The password to validate.
 * @param {string} roomName - The room name (optional, for logging).
 * @returns {Promise<boolean>} - Promise that resolves to true if password is valid.
 */
export async function validateBuiltinPassword(password: string, roomName?: string): Promise<boolean> {
    try {
        const response = await fetch(`/validate-password/${roomName || 'default'}`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({ password })
        });

        if (!response.ok) {
            console.warn('Password validation request failed:', response.status);
            return false;
        }

        const result = await response.json();
        return result.valid === true;
    } catch (error) {
        console.error('Error validating password:', error);
        return false;
    }
}

/**
 * Gets room password information.
 *
 * @param {string} roomName - The room name.
 * @returns {Promise<Object>} - Promise that resolves to room password info.
 */
export async function getRoomPasswordInfo(roomName: string): Promise<{ requiresPassword: boolean; message: string; passwordCount: number }> {
    try {
        const response = await fetch(`/room-password-info/${roomName}`);

        if (!response.ok) {
            console.warn('Room password info request failed:', response.status);
            return {
                requiresPassword: false,
                message: 'Unable to get room password info',
                passwordCount: 0
            };
        }

        return await response.json();
    } catch (error) {
        console.error('Error getting room password info:', error);
        return {
            requiresPassword: false,
            message: 'Error getting room password info',
            passwordCount: 0
        };
    }
}

/**
 * Built-in passwords list (for reference only, validation is done server-side).
 */
export const BUILTIN_PASSWORDS = [
    "meet123",
    "jitsi456", 
    "video789",
    "room2024",
    "secure001",
    "access002",
    "join003",
    "enter004",
    "start005",
    "open006"
];
