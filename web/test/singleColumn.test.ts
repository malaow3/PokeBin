import assert from 'node:assert/strict';
import test from 'node:test';
import { initSettings, updateSetting } from '../src/settings.ts';

function installMockLocalStorage() {
    const store = new Map<string, string>();
    Object.defineProperty(globalThis, 'localStorage', {
        configurable: true,
        value: {
            getItem: (key: string) => store.get(key) ?? null,
            setItem: (key: string, value: string) => {
                store.set(key, value);
            },
            clear: () => store.clear(),
        },
    });
    return store;
}

test('singleColumn setting defaults to false and persists updates', () => {
    const store = installMockLocalStorage();
    const { sett, setSett } = initSettings();
    assert.equal(sett().singleColumn, false);

    updateSetting('singleColumn', true, sett, setSett);
    assert.equal(sett().singleColumn, true);
    assert.equal(store.get('singleColumn'), 'true');

    const reloaded = initSettings();
    assert.equal(reloaded.sett().singleColumn, true);

    updateSetting('singleColumn', false, reloaded.sett, reloaded.setSett);
    assert.equal(reloaded.sett().singleColumn, false);
    assert.equal(store.get('singleColumn'), 'false');
});
