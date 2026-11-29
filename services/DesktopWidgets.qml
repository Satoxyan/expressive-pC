pragma Singleton

import QtQuick
import Quickshell
import qs.modules.common

Singleton {
    id: root

    readonly property var catalog: [
        { key: "clock",       icon: "schedule",          name: Translation.tr("Clock") },
        { key: "weather",     icon: "partly_cloudy_day", name: Translation.tr("Weather") },
        { key: "calendar",    icon: "calendar_month",    name: Translation.tr("Calendar") },
        { key: "worldClock",  icon: "public",            name: Translation.tr("World Clock") },
        { key: "media",       icon: "music_note",        name: Translation.tr("Media") },
        { key: "visualizer",  icon: "graphic_eq",        name: Translation.tr("Visualizer") },
        { key: "resources",   icon: "monitor_heart",     name: Translation.tr("Resources") },
        { key: "userCard",    icon: "person",            name: Translation.tr("User Card") },
        { key: "todo",        icon: "add_task",          name: Translation.tr("To-Do") },
        { key: "notes",       icon: "note_stack_add",    name: Translation.tr("Notes") },
        { key: "timers",      icon: "timer",             name: Translation.tr("Timers") },
        { key: "images",      icon: "photo_library",     name: Translation.tr("Image Converter") },
        { key: "customImage", icon: "image",             name: Translation.tr("Custom Image") },
        { key: "imageCard",   icon: "photo_size_select_large", name: Translation.tr("Image Card") },
        { key: "sticker",     icon: "sticker",           name: Translation.tr("Sticker") }
    ]

    readonly property var hidden: Array.from(Config.options.background.widgets.menuHidden)
    readonly property var menuItems: catalog.filter(w => !hidden.includes(w.key))
    readonly property int enabledCount: catalog.filter(w => isEnabled(w.key)).length

    // Widgets backed by a list of instances: the settings tile adds the first
    // instance when turned on and clears the whole list when turned off.
    function instanceCount(key) {
        if (key === "customImage") return Config.customImages?.length ?? 0;
        if (key === "imageCard") return Config.imageCards?.length ?? 0;
        if (key === "sticker") return Config.stickers?.length ?? 0;
        return 0;
    }

    function isEnabled(key) {
        if (key === "sticker") return instanceCount(key) > 0;
        if (key === "customImage") return instanceCount(key) > 0 || Config.options.background.widgets.customImage.enable;
        if (key === "imageCard") return instanceCount(key) > 0 || Config.options.background.widgets.imageCard.enable;
        return Config.options.background.widgets[key].enable;
    }

    function setEnabled(key, value) {
        const cfg = Config.options.background.widgets[key];
        if (key === "sticker") {
            if (value) { if (instanceCount(key) === 0) Config.addSticker(); }
            else Config.clearStickers();
            cfg.enable = value;
            return;
        }
        if (key === "customImage") {
            if (value) { if (instanceCount(key) === 0) Config.addCustomImage(); }
            else { Config.clearCustomImages(); cfg.enable = false; }
            return;
        }
        if (key === "imageCard") {
            if (value) { if (instanceCount(key) === 0) Config.addImageCard(); }
            else { Config.clearImageCards(); cfg.enable = false; }
            return;
        }
        cfg.enable = value;
    }

    function isStarred(key) {
        return !hidden.includes(key);
    }

    function setStarred(key, starred) {
        const next = hidden.filter(k => k !== key);
        if (!starred) next.push(key);
        Config.options.background.widgets.menuHidden = next;
    }

    function toggleStar(key) {
        setStarred(key, !isStarred(key));
    }
}
