// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package dev.denver.dressroomadvanced;

import android.content.Context;
import android.view.View;
import android.widget.Toast;
import java.lang.ref.WeakReference;
import java.lang.reflect.Array;
import java.lang.reflect.Constructor;

/**
 * Restores Samsung's "Live effect" item in the wallpaper effect row (Weather / Motion photo),
 * as One UI 9.5 shows it, backed by the Dressroom depth engine instead of Spatial Core.
 * DressRoom 3.0.10.38 still ships the strings, icons and the "liveEffect" menu state; only the
 * item construction was removed. Wired from wrappers around e7.h0.V1() and e7.w0.U1().
 */
final class LiveEffectMenu {
    static final String NAME = "liveEffect";
    private static WeakReference<Object> controller = new WeakReference<>(null);

    private LiveEffectMenu() {}

    /** e7.h0.V1(): reserve one extra slot when the original menu exists and an image is shown. */
    static int count(Object owner, int original) {
        try {
            return original > 0 && DressroomModule.get().liveEffectMenuAvailable() ? original + 1 : original;
        } catch (RuntimeException | LinkageError failure) {
            DressroomModule.note("Live effect menu count", failure);
            return original;
        }
    }

    /** e7.w0.U1(): place the item in the reserved (still null) slot and re-register the row. */
    static void fill(Object owner, Object[] items) {
        if (items == null) return;
        try {
            int slot = -1;
            for (int i = 0; i < items.length; i++) if (items[i] == null) { slot = i; break; }
            if (slot < 0 || !DressroomModule.get().liveEffectMenuAvailable()) return;
            Context context = (Context) Reflect.field(owner, "L");
            String pkg = context.getPackageName();
            int title = context.getResources().getIdentifier("menu_live_effect", "string", pkg);
            int icon = context.getResources().getIdentifier("preview_selector_icon_live_effect", "drawable", pkg);
            if (title == 0 || icon == 0) return;
            Class<?> itemType = items.getClass().getComponentType();
            Constructor<?> make = itemType.getConstructor(int.class, int.class, Runnable.class, String.class);
            Runnable click = () -> DressroomModule.get().liveEffectMenuClicked(context);
            Array.set(items, slot, make.newInstance(title, icon, click, NAME));
            controller = new WeakReference<>(owner);
            Object mediator = Reflect.field(owner, "T0");
            if (mediator != null) {
                Class<?> section = Class.forName("k6.b", false, owner.getClass().getClassLoader());
                @SuppressWarnings({"unchecked", "rawtypes"})
                Object wallpaper = Enum.valueOf((Class) section, "WALLPAPER");
                Reflect.call(mediator, "k", wallpaper, items);
                Reflect.call(mediator, "g", NAME, EditorLiveDepth.active());
            }
            DressroomModule.get().restoreSavedLiveEffect();
        } catch (ReflectiveOperationException | RuntimeException | LinkageError failure) {
            DressroomModule.note("Live effect menu item", failure);
        }
    }

    /** Updates the activated icon after the effect is turned on or off. */
    static void activated(boolean on) {
        Object owner = controller.get();
        if (owner == null) return;
        try {
            Object mediator = Reflect.field(owner, "T0");
            if (mediator != null) Reflect.call(mediator, "g", NAME, on);
        } catch (ReflectiveOperationException | RuntimeException failure) {
            DressroomModule.note("Live effect menu state", failure);
        }
    }

    static void toast(Context context, String message) {
        if (context == null || message == null) return;
        View anchor = null;
        if (context instanceof android.app.Activity activity) anchor = activity.getWindow().getDecorView();
        Runnable show = () -> Toast.makeText(context, message, Toast.LENGTH_SHORT).show();
        if (anchor != null) anchor.post(show); else show.run();
    }
}
