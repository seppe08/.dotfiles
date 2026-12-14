import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';

export default class CenterWindowsExtension extends Extension {
    enable() {
        this._timers = new Set();
        this._windowCreatedId = global.display.connect(
            'window-created',
            (_display, win) => this._onWindowCreated(win)
        );
    }

    disable() {
        if (this._windowCreatedId) {
            global.display.disconnect(this._windowCreatedId);
            this._windowCreatedId = null;
        }
        for (const id of this._timers) {
            GLib.source_remove(id);
        }
        this._timers.clear();
    }

    _centerWindow(win) {
        if (!win || win.get_window_type() !== Meta.WindowType.NORMAL)
            return;
        if (win.maximized_horizontally || win.maximized_vertically || win.fullscreen)
            return;

        const rect = win.get_frame_rect();
        const workArea = win.get_work_area_current_monitor();
        if (rect.width <= 0 || rect.height <= 0)
            return;

        const x = workArea.x + Math.round((workArea.width - rect.width) / 2);
        const y = workArea.y + Math.round((workArea.height - rect.height) / 2);
        win.move_frame(true, x, y);
    }

    _onWindowCreated(win) {
        if (!win || win.get_window_type() !== Meta.WindowType.NORMAL)
            return;

        // Re-center on initial size-changed events (e.g. Ghostty applying window-width/height),
        // then stop listening so manual resizes later are left untouched.
        const sizeChangedId = win.connect('size-changed', () => {
            this._centerWindow(win);
        });

        const idleId = GLib.idle_add(GLib.PRIORITY_DEFAULT_IDLE, () => {
            this._timers.delete(idleId);
            this._centerWindow(win);
            return GLib.SOURCE_REMOVE;
        });
        this._timers.add(idleId);

        const timeoutId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 300, () => {
            this._timers.delete(timeoutId);
            if (sizeChangedId)
                win.disconnect(sizeChangedId);
            return GLib.SOURCE_REMOVE;
        });
        this._timers.add(timeoutId);
    }
}
