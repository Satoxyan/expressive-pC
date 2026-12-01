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

function textFor(candidates, index, baseKey, shift) {
    if (index >= 0 && index < (candidates || []).length)
        return candidates[index]
    return shift ? baseKey.toUpperCase() : baseKey
}
