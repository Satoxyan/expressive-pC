// Aturan pemilihan Quick Accent, dipisah dari UI supaya bisa dites.
//
// PowerToys membuka daftar tanpa seleksi; panah pertama baru memilih yang
// tengah, lalu bergerak satu per satu sampai ujung (tidak memutar).

function charsFor(list, shift) {
    const source = list || []
    if (!shift)
        return source.slice()
    const out = []
    for (const value of source) {
        const upper = value.toUpperCase()
        if (out.indexOf(upper) === -1)
            out.push(upper)
    }
    return out
}

function firstIndex(length, delta) {
    if (length <= 0)
        return -1
    const middle = delta < 0 ? Math.floor(length / 2) - 1 : Math.floor(length / 2)
    return Math.min(length - 1, Math.max(0, middle))
}

function move(index, delta, length) {
    if (length <= 0)
        return -1
    if (index < 0)
        return firstIndex(length, delta)
    return Math.min(length - 1, Math.max(0, index + delta))
}

// Karakter gabung (mis. U+0304 dari Pinyin, niqqud Ibrani) tidak punya lebar
// sendiri, jadi tampil kosong di pita. Beri alas titik-titik untuk tampilan
// saja; yang diketik tetap karakter aslinya seperti di PowerToys.
function display(value) {
    if (typeof value !== "string" || value.length !== 1)
        return value
    const code = value.charCodeAt(0)
    const combining = (code >= 0x0300 && code <= 0x036f) || (code >= 0x0591 && code <= 0x05c7)
    return combining ? "\u25cc" + value : value
}

function textFor(candidates, index, baseKey, shift) {
    if (index >= 0 && index < (candidates || []).length)
        return candidates[index]
    return shift ? baseKey.toUpperCase() : baseKey
}
