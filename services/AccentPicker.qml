pragma Singleton

import QtQuick
import Quickshell
import "AccentCharacters.js" as Chars
import "AccentPickerModel.js" as Model

// Status pemilih Quick Accent. Hyprland memanggil lewat IPC, overlay cuma
// membaca state di sini; pengetikan akhirnya lewat wtype.
Singleton {
    id: root

    property bool active: false
    property string baseKey: ""
    property bool shift: false
    property var candidates: []
    property int index: -1
    // Karakter yang sudah "dipilih" saat pindah ke huruf lain; ikut diketik
    // saat Alt dilepas (wtype tidak bisa mengetik selama Alt masih ditahan).
    property string pending: ""

    readonly property string selected: Model.textFor(candidates, index, baseKey, shift)

    function displayText(value) {
        return Model.display(value)
    }

    function begin(key, shiftFlag) {
        // Huruf lain ditekan saat pemilih masih terbuka: simpan karakter yang
        // sedang disorot supaya tidak hilang, lalu buka daftar untuk huruf baru.
        if (active)
            pending += selected
        const list = Chars.characters[key] ?? []
        if (list.length === 0) {
            cancel()
            return
        }
        baseKey = key
        shift = shiftFlag
        candidates = Model.charsFor(list, shiftFlag)
        index = Model.firstIndex(candidates.length)
        active = true
    }

    function prev() {
        if (active)
            index = Model.move(index, -1, candidates.length)
    }

    function next() {
        if (active)
            index = Model.move(index, 1, candidates.length)
    }

    function commit() {
        const text = pending + (active && baseKey !== "" ? selected : "")
        if (text !== "")
            Quickshell.execDetached(["wtype", "--", text])
        cancel()
    }

    function cancel() {
        pending = ""
        active = false
        baseKey = ""
        shift = false
        candidates = []
        index = -1
    }
}
