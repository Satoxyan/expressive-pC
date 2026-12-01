import QtQuick
import QtTest
import "../../services/AccentCharacters.js" as Chars

// Spot checks against PowerToys' CharacterMappings.cs with selected_lang = ALL.
TestCase {
    name: "AccentCharacters"

    function test_firstEntriesMatchPowerToys() {
        compare(Chars.characters["a"].slice(0, 6), ["à", "á", "â", "ä", "å", "æ"])
        compare(Chars.characters["0"], ["₀", "⁰", "°", "↉", "₎", "⁾"])
        compare(Chars.characters["1"].length, 14)
        compare(Chars.characters["e"].slice(0, 4), ["ё", "€", "è", "é"])
    }

    function test_sizesAndKeys() {
        compare(Chars.characters["a"].length, 65)
        compare(Chars.characters["e"].length, 51)
        compare(Object.keys(Chars.characters).length, 36)
        compare(Chars.characters["a"][0], "à")
        compare(Chars.characters["a"][64], "ₐ")
    }
}
